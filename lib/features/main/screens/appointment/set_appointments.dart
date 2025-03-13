import 'package:curesage_doctor/features/main/screens/dashboard/DashboardScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../common/widgets/appbar/appbar.dart';

class SetAppointmentScreen extends StatefulWidget {
  @override
  _SetAppointmentScreenState createState() => _SetAppointmentScreenState();
}

class _SetAppointmentScreenState extends State<SetAppointmentScreen> {
  List<Map<String, dynamic>> appointmentSlots = [];
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int selectedHours = 1;

  void _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTime = null;
      });
    }
  }

  void _pickTime() async {
    if (selectedDate == null) {
      Get.snackbar("Error", "Please select a date first", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void _addAppointmentSlot() async {
    if (selectedDate == null || selectedTime == null) {
      Get.snackbar("Error", "Please select both date and time", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    DateTime startDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    DateTime endDateTime = startDateTime.add(Duration(hours: selectedHours));
    List<Map<String, dynamic>> timeSlots = [];
    DateTime slotTime = startDateTime;

    while (slotTime.isBefore(endDateTime)) {
      timeSlots.add({
        "date": Timestamp.fromDate(selectedDate!),
        "time": Timestamp.fromDate(slotTime),
        "isBooked": false,
      });
      slotTime = slotTime.add(Duration(minutes: 10));
    }

    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();
      CollectionReference appointmentsRef = FirebaseFirestore.instance.collection("AvailableAppointments");

      for (var slot in timeSlots) {
        DocumentReference docRef = appointmentsRef.doc();
        batch.set(docRef, slot);
      }

      await batch.commit();

      setState(() {
        appointmentSlots.add({
          "date": DateFormat('dd-MM-yyyy').format(selectedDate!),
          "start_time": selectedTime!.format(context),
          "end_time": TimeOfDay.fromDateTime(endDateTime).format(context),
          "hours": selectedHours,
        });
        appointmentSlots.sort((a, b) {
          DateTime dateA = DateFormat('dd-MM-yyyy').parse(a["date"]);
          DateTime dateB = DateFormat('dd-MM-yyyy').parse(b["date"]);
          return dateB.compareTo(dateA); // Ensures latest date appears first
        });
        selectedTime = null;
      });

      Get.snackbar("Success", "Time slots added successfully!", snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar("Error", "Failed to add time slots: $e", snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _finishAppointmentSetup() {
    if (appointmentSlots.isEmpty) {
      Get.snackbar("Error", "Please add at least one appointment slot", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.snackbar("Success", "Appointments edited successfully!", snackPosition: SnackPosition.BOTTOM);
    Get.offAll(DashboardScreen());
  }


  void _loadExistingSlots() async {
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection("AvailableAppointments")
        .orderBy("date", descending: true) // Sort dates in descending order
        .orderBy("time", descending: true) // Sort time in descending order
        .get();

    if (snapshot.docs.isEmpty) {
      print("No slots found in Firestore.");
      return;
    }

    Map<String, List<DateTime>> groupedSlots = {};

    for (var doc in snapshot.docs) {
      DateTime date = (doc["date"] as Timestamp).toDate();
      DateTime time = (doc["time"] as Timestamp).toDate();
      String dateKey = DateFormat('yyyy-MM-dd').format(date);

      if (!groupedSlots.containsKey(dateKey)) {
        groupedSlots[dateKey] = [];
      }
      groupedSlots[dateKey]!.add(time);
    }

    print("Grouped slots before processing: $groupedSlots");

    List<Map<String, dynamic>> formattedSlots = [];

    // Ensure the list of dates is sorted in descending order
    List<String> sortedDates = groupedSlots.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // Sort keys in descending order

    for (var date in sortedDates) {
      List<DateTime> times = groupedSlots[date]!;
      times.sort((a, b) => a.compareTo(b)); // Sort times in ascending order within the same date

      List<List<DateTime>> slotGroups = [];
      List<DateTime> currentGroup = [];

      for (var time in times) {
        if (currentGroup.isEmpty) {
          currentGroup.add(time);
        } else {
          DateTime lastTime = currentGroup.last;
          if (time.difference(lastTime).inMinutes == 10) {
            currentGroup.add(time);
          } else {
            slotGroups.add(List.from(currentGroup));
            currentGroup = [time];
          }
        }
      }
      if (currentGroup.isNotEmpty) {
        slotGroups.add(currentGroup);
      }

      for (var group in slotGroups) {
        formattedSlots.add({
          "date": DateFormat('dd-MM-yyyy').format(DateTime.parse(date)),
          "start_time": DateFormat('hh:mm a').format(group.first),
          "end_time": DateFormat('hh:mm a').format(group.last.add(Duration(minutes: 10))),
        });
      }
    }

    print("Final formatted slots: $formattedSlots");

    setState(() {
      appointmentSlots = formattedSlots;
    });
  }

  void _removeAppointmentSlot(Map<String, dynamic> slot) async {
    try {
      // Convert displayed date and time to Firestore timestamp format
      DateTime selectedDate = DateFormat('dd-MM-yyyy').parse(slot['date']);
      DateTime startTime = DateFormat('hh:mm a').parse(slot['start_time']);
      DateTime endTime = DateFormat('hh:mm a').parse(slot['end_time']);

      DateTime startDateTime = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day,
        startTime.hour, startTime.minute,
      );

      DateTime endDateTime = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day,
        endTime.hour, endTime.minute,
      );

      // Reference Firestore collection
      CollectionReference appointmentsRef = FirebaseFirestore.instance.collection("AvailableAppointments");

      // Query Firestore for matching slots
      QuerySnapshot query = await appointmentsRef
          .where("date", isEqualTo: Timestamp.fromDate(selectedDate))
          .get();

      WriteBatch batch = FirebaseFirestore.instance.batch();
      bool found = false;

      for (var doc in query.docs) {
        DateTime slotTime = (doc["time"] as Timestamp).toDate();

        // Delete slots that fall within the selected range
        if (slotTime.isAfter(startDateTime.subtract(Duration(minutes: 1))) &&
            slotTime.isBefore(endDateTime.add(Duration(minutes: 1)))) {
          batch.delete(doc.reference);
          found = true;
        }
      }

      if (found) {
        await batch.commit();
        setState(() {
          appointmentSlots.remove(slot);
        });
        Get.snackbar("Success", "Appointment slot deleted successfully!", snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar("Error", "No matching slots found in Firestore.", snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to delete appointment slot: $e", snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadExistingSlots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text("Set Appointment Time"),showBackArrow: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.calendar_today, color: Colors.blue),
                        title: Text(selectedDate == null
                            ? "Select Date"
                            : "Date: ${DateFormat('dd-MM-yyyy').format(selectedDate!)}"),
                        onTap: _pickDate,
                      ),
                      Divider(),
                      ListTile(
                        leading: Icon(Icons.access_time, color: Colors.blue),
                        title: Text(selectedTime == null ? "Select Start Time" : "Start Time: ${selectedTime!.format(context)}"),
                        onTap: _pickTime,
                      ),
                      Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Duration:", style: TextStyle(fontWeight: FontWeight.bold)),
                          DropdownButton<int>(
                            value: selectedHours,
                            onChanged: (value) {
                              setState(() {
                                selectedHours = value!;
                              });
                            },
                            items: List.generate(8, (index) => index + 1)
                                .map((hour) => DropdownMenuItem<int>(
                              value: hour,
                              child: Text("$hour hour${hour > 1 ? 's' : ''}"),
                            ))
                                .toList(),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _addAppointmentSlot,
                          icon: Icon(Icons.add),
                          label: Text("Add Time Slot"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text("Selected Slots:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: appointmentSlots.length,
                  itemBuilder: (context, index) {
                    final slot = appointmentSlots[index];
                    return Card(
                      elevation: 3,
                      margin: EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text("Date: ${slot['date']}"),
                        subtitle: Text("Time: ${slot['start_time']} - ${slot['end_time']}"),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: (){
                            _removeAppointmentSlot(slot);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10),
              Center(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _finishAppointmentSetup,
                    child: Text("Done"),

                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}