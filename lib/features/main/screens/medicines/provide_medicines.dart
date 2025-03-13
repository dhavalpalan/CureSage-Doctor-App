import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage_doctor/common/widgets/appbar/appbar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProvideMedicinesScreen extends StatelessWidget {
  const ProvideMedicinesScreen({super.key});

  Stream<List<Map<String, dynamic>>> fetchTodaysCompletedAppointments() async* {
    final firestore = FirebaseFirestore.instance;

    // Get today's date (ignoring time)
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    await for (var onlineSnapshot in firestore
        .collection('Appointments')
        .where('Status', isEqualTo: 'Completed')
        .snapshots()) {

      await for (var offlineSnapshot in firestore
          .collection('OfflineAppointments')
          .where('status', isEqualTo: 'Completed')
          .snapshots()) {

        var onlineAppointments = onlineSnapshot.docs.where((doc) {
          Timestamp? appointmentTimestamp = doc['appointmentDate'];
          if (appointmentTimestamp != null) {
            DateTime appointmentDate = appointmentTimestamp.toDate();
            return appointmentDate.year == today.year &&
                appointmentDate.month == today.month &&
                appointmentDate.day == today.day;
          }
          return false;
        }).map((doc) {
          var data = doc.data();
          data['id'] = doc.id;
          data['type'] = 'Online';
          return data;
        }).toList();

        var offlineAppointments = offlineSnapshot.docs.where((doc) {
          Timestamp? appointmentTimestamp = doc['appointmentDate'];
          if (appointmentTimestamp != null) {
            DateTime appointmentDate = appointmentTimestamp.toDate();
            return appointmentDate.year == today.year &&
                appointmentDate.month == today.month &&
                appointmentDate.day == today.day;
          }
          return false;
        }).map((doc) {
          var data = doc.data();
          data['id'] = doc.id;
          data['type'] = 'Offline';
          return data;
        }).toList();

        yield [...onlineAppointments, ...offlineAppointments];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var textTheme = theme.textTheme;
    var cardColor = theme.cardColor;
    var scaffoldBackgroundColor = theme.scaffoldBackgroundColor;
    var primaryTextColor = theme.textTheme.bodyMedium?.color ?? Colors.white;

    return Scaffold(
      appBar: CAppBar(title: Text("Provide Medicines"), showBackArrow: true),
      backgroundColor: scaffoldBackgroundColor,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchTodaysCompletedAppointments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No completed appointments for today",
                style: textTheme.bodyLarge?.copyWith(color: primaryTextColor),
              ),
            );
          }

          var appointments = snapshot.data!;
          appointments.sort((a, b) {
            Timestamp? timeA = a['completedAt'];
            Timestamp? timeB = b['completedAt'];
            return (timeA?.seconds ?? 0).compareTo(timeB?.seconds ?? 0);
          });

          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              var appointment = appointments[index];
              Timestamp? completedAt = appointment['completedAt'];
              String formattedDate = completedAt != null
                  ? DateFormat('dd MMM yyyy, hh:mm a').format(completedAt.toDate())
                  : 'N/A';

              List<dynamic> medicines = appointment['medicines'] ?? [];

              return Card(
                color: cardColor,
                margin: EdgeInsets.all(10),
                child: ExpansionTile(
                  title: Text(
                    appointment['patientName'] ?? 'Unknown Patient',
                    style: textTheme.titleMedium?.copyWith(color: primaryTextColor),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Type: ${appointment['type']}",
                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor)),
                      Text("Illness: ${appointment['illness'] ?? 'N/A'}",
                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor)),
                      Text("Completed At: $formattedDate",
                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor)),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: Text(
                        "Prescribed Medicines:",
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    medicines.isEmpty
                        ? Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "No medicines prescribed",
                        style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                      ),
                    )
                        : Padding(
                      padding: EdgeInsets.only(left: 15, right: 15, bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: medicines.map((medicine) {
                          String medicineName = medicine['name'] ?? 'Unknown Medicine';
                          int quantity = medicine['quantity'] ?? 0;
                          String eatingTime = medicine['eatingTime'] ?? 'N/A';
                          List<dynamic> timings = medicine['timings'] ?? [];

                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 5),
                            child: RichText(
                              text: TextSpan(
                                style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                children: [
                                  TextSpan(
                                    text: "• $medicineName",
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: primaryTextColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: " - $quantity tablets",
                                    style: textTheme.bodyMedium,
                                  ),
                                  TextSpan(
                                    text: " ($eatingTime)",
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: primaryTextColor,
                                    ),
                                  ),
                                  TextSpan(
                                    text: timings.isNotEmpty
                                        ? "\n  Timings: ${timings.join(', ')}"
                                        : "",
                                    style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}