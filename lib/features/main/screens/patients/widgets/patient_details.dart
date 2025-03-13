import 'package:curesage_doctor/common/widgets/appbar/appbar.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PatientAppointmentsScreen extends StatelessWidget {
  final String patientId;
  final String patientName;

  const PatientAppointmentsScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  Future<Map<String, dynamic>?> fetchPatientDetails() async {
    try {
      // Fetch from Users collection
      DocumentSnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .doc(patientId)
          .get();

      if (userSnapshot.exists) {
        var data = userSnapshot.data() as Map<String, dynamic>;
        return {...data, 'type': 'Online'};
      }

      // Fetch from Patients collection
      DocumentSnapshot patientSnapshot = await FirebaseFirestore.instance
          .collection('Patients')
          .doc(patientId)
          .get();

      if (patientSnapshot.exists) {
        var data = patientSnapshot.data() as Map<String, dynamic>;
        return {...data, 'type': 'Online'}; // Assuming Online, change if needed
      }

      // Fetch from OfflinePatients collection
      DocumentSnapshot offlineSnapshot = await FirebaseFirestore.instance
          .collection('OfflinePatients')
          .doc(patientId)
          .get();

      if (offlineSnapshot.exists) {
        var data = offlineSnapshot.data() as Map<String, dynamic>;
        return {...data, 'type': 'Offline'};
      }

      print("Patient details not found for ID: $patientId");
      return null;
    } catch (e) {
      print("Error fetching patient details: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAppointments() async {
    try {
      print("Fetching appointments for Patient ID: $patientId");
      List<Map<String, dynamic>> appointments = [];

      // Fetch Online Appointments
      QuerySnapshot onlineSnapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('PatientId', isEqualTo: patientId)
          .get();

      for (var doc in onlineSnapshot.docs) {
        dynamic dateField = doc['appointmentDate'];
        DateTime? appointmentDate;

        if (dateField is Timestamp) {
          appointmentDate = dateField.toDate();
        } else if (dateField is DateTime) {
          appointmentDate = dateField;
        } else {
          appointmentDate = null;
        }

        // Ensure medicines are properly parsed
        List<Map<String, dynamic>> medicines = [];
        if (doc['medicines'] != null && doc['medicines'] is List) {
          medicines = List<Map<String, dynamic>>.from(doc['medicines'].map((e) => e ?? {}));
        }


        appointments.add({
          'date': appointmentDate ?? DateTime(2000, 1, 1),
          'time': doc['Time'] ?? "Not Specified",
          'doctor': doc['DoctorId'] ?? "Unknown Doctor",
          'illness': doc['illness'] ?? "Not Specified",
          'medicines': medicines, // Now correctly stored as List<Map<String, dynamic>>
          'type': 'Online'
        });
      }

      // Fetch Offline Appointments
      QuerySnapshot offlineSnapshot = await FirebaseFirestore.instance
          .collection('OfflineAppointments')
          .where('PatientId', isEqualTo: patientId)
          .get();

      for (var doc in offlineSnapshot.docs) {
        dynamic dateField = doc['appointmentDate'];
        DateTime? appointmentDate;

        if (dateField is Timestamp) {
          appointmentDate = dateField.toDate();
        } else if (dateField is DateTime) {
          appointmentDate = dateField;
        } else {
          appointmentDate = null;
        }

        // Ensure medicines are properly parsed
        List<Map<String, dynamic>> medicines = [];
        if (doc['medicines'] != null && doc['medicines'] is List) {
          medicines = List<Map<String, dynamic>>.from(doc['medicines']);
        }

        appointments.add({
          'date': appointmentDate ?? DateTime(2000, 1, 1),
          'illness': doc['illness'] ?? "Not Specified",
          'medicines': medicines, // Fixed medicine parsing
          'type': 'Offline'
        });
      }

      // Sort appointments (newest first)
      appointments.sort((a, b) => b['date'].compareTo(a['date']));

      return appointments;
    } catch (e) {
      print("Error fetching appointments: $e");
      return [];
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text("$patientName's Details"), showBackArrow: true),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchPatientDetails(),
        builder: (context, patientSnapshot) {
          if (patientSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!patientSnapshot.hasData || patientSnapshot.data == null) {
            return const Center(
              child: Text(
                "Patient details not found",
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            );
          }

          Map<String, dynamic> patientData = patientSnapshot.data!;
          String gender = patientData['Gender'] ??patientData['gender'] ?? "Not Specified";
          String age = patientData['Age']?.toString() ?? patientData['age'] ?? "Not Specified";
          String phone = patientData['PhoneNumber'] ?? "Not Specified";

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: fetchAppointments(),
            builder: (context, appointmentSnapshot) {
              if (appointmentSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              List<Map<String, dynamic>> appointments = appointmentSnapshot.data ?? [];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Patient Details Section
                  Text("Patient Name: $patientName", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Patient ID: $patientId", style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 8),
                  Text("Gender: $gender", style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 8),
                  Text("Age: $age", style: const TextStyle(fontSize: 16)),
                  SizedBox(height: 8),

                  // Appointments Section
                  if (appointments.isEmpty)
                    const Center(
                      child: Text(
                        "No Appointments Found",
                        style: TextStyle(color: Colors.red, fontSize: 18),
                      ),
                    )
                  else
                    ...appointments.map((appointment) {
                      List<dynamic> medicines = appointment['medicines'] ?? [];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Illness: ${appointment['illness']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text("Date: ${appointment['date'] != null ? DateFormat('dd-MM-yyyy').format(appointment['date']) : 'Unknown'}"),
                              const SizedBox(height: 8),

                              // Medicines Section
                              if (medicines.isNotEmpty) ...[
                                const Text(
                                  "Medicines:",
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                ...medicines.map((medicine) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("• Name: ${medicine['name']}"),
                                      Text("  Quantity: ${medicine['quantity']}"),
                                      Text("  Eating Time: ${medicine['eatingTime']}"),
                                      Text("  Timings: ${(medicine['timings'] is List) ? (medicine['timings'] as List<dynamic>).join(', ') : "Not Specified"}"),
                                      const SizedBox(height: 8),
                                    ],
                                  );
                                }).toList(),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}