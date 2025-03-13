import 'package:curesage_doctor/features/main/screens/appointment/write_prescription.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../common/widgets/appbar/appbar.dart';

class ViewAppointmentsScreen extends StatefulWidget {
  const ViewAppointmentsScreen({Key? key}) : super(key: key);

  @override
  _ViewAppointmentsScreenState createState() => _ViewAppointmentsScreenState();
}

class _ViewAppointmentsScreenState extends State<ViewAppointmentsScreen> {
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
      appBar: CAppBar(title: Text("Appointments"), showBackArrow: true),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Appointments')
            .orderBy('appointmentDate', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No Appointments Found"));
          }

          var appointments = snapshot.data!.docs;
          Map<String, List<QueryDocumentSnapshot>> groupedAppointments = {};

          List<QueryDocumentSnapshot> pendingAppointments = [];
          List<QueryDocumentSnapshot> completedAppointments = [];

          for (var doc in appointments) {
            var appointment = doc.data() as Map<String, dynamic>;
            DateTime date = (appointment['appointmentDate'] as Timestamp).toDate();
            String formattedDate = DateFormat('dd MMMM yyyy').format(date);

            if (!groupedAppointments.containsKey(formattedDate)) {
              groupedAppointments[formattedDate] = [];
            }

            if (appointment['Status'] == 'Completed') {
              completedAppointments.add(doc);
            } else {
              pendingAppointments.add(doc);
            }
          }

          // Merge: pending appointments first, then completed at the bottom
          var sortedAppointments = pendingAppointments + completedAppointments;

          return ListView(
            children: groupedAppointments.entries.map((entry) {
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
                    String status = appointment['Status'] ?? '';
                    bool showButton = (status != 'Completed' && userRole != 'Staff');

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text("Patient: ${appointment['patientName'] ?? 'Unknown'}"),
                        subtitle: Text("Time: ${appointment['Time']} | Status: $status"),
                        trailing: showButton
                            ? ElevatedButton(
                          onPressed: () {
                            Get.to(() => WritePrescription(
                              appointmentId: doc.id,
                              patientName: appointment['patientName'] ?? 'Unknown',
                              age: appointment['patientAge'] ?? 'Unknown',
                              gender: appointment['patientGender'] ?? 'Unknown',
                            ));
                          },
                          child: Text("Start Apt.", style: TextStyle(fontSize: 12)),
                        )
                            : null,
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