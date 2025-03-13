import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/appbar/appbar.dart';
import 'offline_payment_screen.dart';

class WriteOfflinePrescription extends StatefulWidget {
  final String patientName;
  final String age;
  final String gender;
  final String appointmentId;

  WriteOfflinePrescription({
    Key? key,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.appointmentId,
  }) : super(key: key);

  @override
  _WriteOfflinePrescriptionState createState() => _WriteOfflinePrescriptionState();
}

class _WriteOfflinePrescriptionState extends State<WriteOfflinePrescription> {
  final TextEditingController illnessController = TextEditingController();
  final TextEditingController medicineController = TextEditingController();

  final Map<String, double> medicinePrices = {
    "Paracetamol": 5.0,
    "Ibuprofen": 8.0,
    "Amoxicillin": 12.0,
    "Cetirizine": 6.0,
    "Metformin": 10.0,
    "Atorvastatin": 15.0,
  };

  Map<String, TextEditingController> quantityControllers = {};
  Map<String, int> selectedMedicines = {};
  Map<String, Set<String>> medicineTimes = {};
  Map<String, String> eatingTimes = {};

  Widget buildMedicineCard(String medicine, double pricePerUnit, double totalPrice) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 5),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "$medicine - ₹${pricePerUnit.toStringAsFixed(2)}/unit",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red[400]),
                  onPressed: () => removeMedicine(medicine),
                ),
              ],
            ),
            SizedBox(height: 8),

            // Quantity Controls
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.remove_circle_outline, color: Colors.red),
                  onPressed: () {
                    int currentValue = selectedMedicines[medicine] ?? 1;
                    updateQuantity(medicine, currentValue - 1);
                    quantityControllers[medicine]?.text = (currentValue - 1).toString();
                  },
                ),

                SizedBox(
                  width: 40,
                  child: TextField(
                    controller: quantityControllers[medicine],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    onChanged: (value) {
                      int? newValue = int.tryParse(value);
                      if (newValue != null) {
                        updateQuantity(medicine, newValue);
                      }
                    },
                  ),
                ),

                IconButton(
                  icon: Icon(Icons.add_circle_outline, color: Colors.green),
                  onPressed: () {
                    int currentValue = selectedMedicines[medicine] ?? 1;
                    updateQuantity(medicine, currentValue + 1);
                    quantityControllers[medicine]?.text = (currentValue + 1).toString();
                  },
                ),

                SizedBox(width: 10),
                Text("Total: ₹${totalPrice.toStringAsFixed(2)}",
                    style: TextStyle(fontWeight: FontWeight.bold)
                ),
              ],
            ),
            SizedBox(height: 8),

            // Morning / Afternoon / Night Buttons
            Wrap(
              spacing: 10,
              children: ["Morning", "Afternoon", "Night"].map((time) {
                bool isSelected = medicineTimes[medicine]?.contains(time) ?? false;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  selectedColor: Colors.blue,
                  onSelected: (selected) {
                    toggleTimeSelection(medicine, time);
                  },
                );
              }).toList(),
            ),

            SizedBox(height: 10),

            // Before Eating / After Eating Buttons
            Wrap(
              spacing: 10,
              children: ["Before Eating", "After Eating"].map((time) {
                bool isSelected = eatingTimes[medicine] == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  selectedColor: Colors.orange,
                  onSelected: (selected) {
                    selectEatingTime(medicine, time);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void savePrescription() {
    if (illnessController.text.isEmpty || selectedMedicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter illness and select at least one medicine")),
      );
      return;
    }

    List<Map<String, dynamic>> medicineList = selectedMedicines.entries.map((entry) {
      return {
        "name": entry.key,
        "quantity": entry.value,
        "timings": medicineTimes[entry.key]?.toList() ?? [],
        "eatingTime": eatingTimes[entry.key] ?? "",
      };
    }).toList();

    double totalCost = calculateTotalPrice();

    // Navigate to OfflinePaymentScreen with illness & medicines data
    Get.to(() => OfflinePaymentScreen(
      patientName: widget.patientName,
      age: widget.age,
      gender: widget.gender,
      illness: illnessController.text,
      medicines: medicineList,
      totalCost: totalCost + 50,  // Including consultation fee
      appointmentId: widget.appointmentId,
    ));
  }

  double calculateTotalPrice() {
    double total = 0.0;
    selectedMedicines.forEach((medicine, quantity) {
      total += (medicinePrices[medicine] ?? 0) * quantity;
    });
    return total;
  }

  void updateQuantity(String medicine, int value) {
    if (value <= 0) {
      removeMedicine(medicine);
    } else {
      setState(() {
        selectedMedicines[medicine] = value;
      });
    }
  }

  void removeMedicine(String medicine) {
    setState(() {
      selectedMedicines.remove(medicine);
      quantityControllers.remove(medicine);
      medicineTimes.remove(medicine);
      eatingTimes.remove(medicine);
    });
  }

  void toggleTimeSelection(String medicine, String time) {
    setState(() {
      if (!medicineTimes.containsKey(medicine)) {
        medicineTimes[medicine] = {};
      }
      if (medicineTimes[medicine]!.contains(time)) {
        medicineTimes[medicine]!.remove(time);
      } else {
        medicineTimes[medicine]!.add(time);
      }
    });
  }

  void selectEatingTime(String medicine, String time) {
    setState(() {
      eatingTimes[medicine] = time;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text("Write Prescription"),showBackArrow: true,),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Patient: ${widget.patientName}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("Age: ${widget.age}", style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text("Gender: ${widget.gender}", style: TextStyle(fontSize: 16)),
              SizedBox(height: 24),

              Text("Write Prescription", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),

              Text("Illness:"),
              TextField(
                controller: illnessController,
                decoration: InputDecoration(border: OutlineInputBorder(), hintText: "Enter illness"),
              ),
              SizedBox(height: 10),

              Text("Medicines:"),
              TypeAheadField<String>(
                suggestionsCallback: (pattern) async {
                  return medicinePrices.keys.where((medicine) =>
                      medicine.toLowerCase().contains(pattern.toLowerCase())
                  ).toList();
                },
                itemBuilder: (context, suggestion) {
                  return ListTile(title: Text(suggestion));
                },
                onSelected: (suggestion) {
                  setState(() {
                    if (!selectedMedicines.containsKey(suggestion)) {
                      selectedMedicines[suggestion] = 1;
                      quantityControllers[suggestion] = TextEditingController(text: "1");
                      medicineTimes[suggestion] = {};
                      eatingTimes[suggestion] = "";
                    }
                    medicineController.clear();
                  });
                },
                builder: (context, textEditingController, focusNode) {
                  return TextField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Type to search medicine",
                    ),
                  );
                },
              ),

              SizedBox(height: 10),

              Column(
                children: selectedMedicines.entries.map((entry) {
                  String medicine = entry.key;
                  double pricePerUnit = medicinePrices[medicine] ?? 0.0;
                  double totalPrice = pricePerUnit * selectedMedicines[medicine]!;

                  return buildMedicineCard(medicine, pricePerUnit, totalPrice);
                }).toList(),
              ),

              SizedBox(height: 10),

              Text("Grand Total: ₹${calculateTotalPrice().toStringAsFixed(2)}",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
              ),

              SizedBox(height: 20),

              Center(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: savePrescription,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: Text("Mark as Completed"),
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