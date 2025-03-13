import 'package:curesage_doctor/features/main/screens/appointment/view_appointments.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../dashboard/DashboardScreen.dart';

class PaymentScreen extends StatelessWidget {
  final String patientName;
  final String age;
  final String gender;
  final String illness;
  final List<Map<String, dynamic>> medicines;
  final double totalCost;
  final String appointmentId;

  PaymentScreen({
    required this.patientName,
    required this.age,
    required this.gender,
    required this.illness,
    required this.medicines,
    required this.totalCost,
    required this.appointmentId,
  });

  Future<void> completeAppointment() async {
    try {
      DocumentSnapshot appointmentDoc = await FirebaseFirestore.instance
          .collection('Appointments')
          .doc(appointmentId)
          .get();

      double existingTotalCost = appointmentDoc.exists && appointmentDoc.data() != null
          ? (appointmentDoc['totalCost'] ?? 0.0).toDouble()
          : 0.0;

      double newTotalCost = existingTotalCost + totalCost;

      await FirebaseFirestore.instance.collection('Appointments').doc(appointmentId).update({
        "illness": illness,
        "medicines": FieldValue.arrayUnion(medicines), // Add new medicines to existing list
        "totalCost": newTotalCost,
        "Status": "Completed",
        "completedAt": FieldValue.serverTimestamp(),
      });

      Get.snackbar("Success", "Payment Successful!", snackPosition: SnackPosition.BOTTOM);
      Get.offAll(() => DashboardScreen());  // Clears previous stack
      Get.to(() => ViewAppointmentsScreen());

    } catch (error) {
      Get.snackbar("Error", "Error: $error", snackPosition: SnackPosition.BOTTOM);
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Payment Summary")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Patient: $patientName", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text("Age: $age"),
            SizedBox(height: 8),
            Text("Gender: $gender"),
            SizedBox(height: 10),
            Text("Illness: $illness"),
            SizedBox(height: 10),
            Text("Medicines:", style: TextStyle(fontWeight: FontWeight.bold)),
            ...medicines.map((medicine) {
              String times = (medicine['times'] as List<dynamic>).join(", "); // Convert list to string
              String eatingTime = medicine['eatingTime'] ?? "Not specified";
              return Text("- ${medicine['name']} (x${medicine['quantity']}) | Times: $times | Eating Time: $eatingTime");
            }).toList(),

            SizedBox(height: 20),
            Text("Total Cost: ₹${totalCost.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: completeAppointment,
                  child: Text("Pay the Bill"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}