import 'package:curesage_doctor/features/main/screens/offline_appointments/write_offline_prescription.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../common/widgets/appbar/appbar.dart';

class ViewAllOfflineAppointments extends StatefulWidget {
  const ViewAllOfflineAppointments({Key? key}) : super(key: key);

  @override
  _ViewAllOfflineAppointmentsState createState() => _ViewAllOfflineAppointmentsState();
}

class _ViewAllOfflineAppointmentsState extends State<ViewAllOfflineAppointments> {
  String userRole = '';

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isNotEmpty) {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .get();

      setState(() {
        userRole = userDoc['Role'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text("Offline Appointments"), showBackArrow: true),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('OfflineAppointments')
            .orderBy('appointmentDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No Offline Appointments Found"));
          }

          var appointments = snapshot.data!.docs;
          Map<String, List<QueryDocumentSnapshot>> groupedAppointments = {};

          for (var doc in appointments) {
            var appointment = doc.data() as Map<String, dynamic>;
            DateTime date = (appointment['appointmentDate'] as Timestamp).toDate();
            String formattedDate = DateFormat('dd MMMM yyyy').format(date);

            if (!groupedAppointments.containsKey(formattedDate)) {
              groupedAppointments[formattedDate] = [];
            }
            groupedAppointments[formattedDate]!.add(doc);
          }

          return ListView(
            children: groupedAppointments.entries.map((entry) {
              // Separate completed and pending appointments within each date group
              List<QueryDocumentSnapshot> pendingAppointments = [];
              List<QueryDocumentSnapshot> completedAppointments = [];

              for (var doc in entry.value) {
                var appointment = doc.data() as Map<String, dynamic>;
                String status = appointment['status'] ?? '';

                if (status == 'Completed') {
                  completedAppointments.add(doc);
                } else {
                  pendingAppointments.add(doc);
                }
              }

              // Sorting: pending first, completed at bottom
              List<QueryDocumentSnapshot> sortedAppointments =
                  pendingAppointments + completedAppointments;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      entry.key,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...sortedAppointments.map((doc) {
                    var appointment = doc.data() as Map<String, dynamic>;
                    String status = appointment['status'] ?? '';
                    String age = appointment['patientAge'] ?? '';

                    // Fix: Only show the button for "Scheduled" status
                    bool showButton = (status == 'Scheduled' && userRole != 'Staff');

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text("Patient: ${appointment['patientName'] ?? 'Unknown'}"),
                        subtitle: Text(
                            "Age: $age | Gender: ${appointment['patientGender']} | Status: $status"),
                        trailing: showButton
                            ? ElevatedButton(
                          onPressed: () {
                            Get.to(() => WriteOfflinePrescription(
                              appointmentId: doc.id,
                              patientName: appointment['patientName'] ?? 'Unknown',
                              age: appointment['patientAge'] ?? 'Unknown',
                              gender: appointment['patientGender'] ?? 'Unknown',
                            ));
                          },
                          child: Text("Start Apt.", style: TextStyle(fontSize: 12)),
                        )
                            : null, // No button for completed appointments
                      ),
                    );
                  }).toList(),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
