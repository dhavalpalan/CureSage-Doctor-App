import 'package:curesage_doctor/common/widgets/appbar/appbar.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/patient_details.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/search_box.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class OnlinePatientsScreen extends StatefulWidget {
  const OnlinePatientsScreen({super.key});

  @override
  State<OnlinePatientsScreen> createState() => _OnlinePatientsScreenState();
}

class _OnlinePatientsScreenState extends State<OnlinePatientsScreen> {
  final TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> allPatients = [];
  List<Map<String, dynamic>> filteredPatients = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUniquePatients();
  }

  Future<void> fetchUniquePatients() async {
    Set<String> uniquePatientIds = {};
    List<Map<String, dynamic>> patientList = [];

    QuerySnapshot appointmentsSnapshot =
    await FirebaseFirestore.instance.collection('Appointments').get();

    for (var appointment in appointmentsSnapshot.docs) {
      String patientId = appointment['PatientId'];


      if (uniquePatientIds.contains(patientId)) {
        continue;
      }

      uniquePatientIds.add(patientId);

      print("Patient id is: $patientId");

      var userDoc = await FirebaseFirestore.instance.collection('Users').doc(
          patientId).get();

      print("UserDoc id is: $userDoc");

      if (userDoc.exists) {
        var userData = userDoc.data();
        patientList.add({
          'id': patientId,
          'name': "${userData?['FirstName'] ?? userData?['Firstname'] ??
              'Unknown'} "
              "${userData?['LastName'] ?? userData?['Lastname'] ?? ''}",
          'age': "${userData?['Age'] ?? userData?['age'] ?? 'N/A'}",
          'gender': "${userData?['Gender'] ?? userData?['gender'] ?? 'N/A'}",
          'phone': userDoc['PhoneNumber'],
        });
        print("inside if is: ${userDoc
            .data()
            ?.values}");
        continue;
      }

      var patientDoc = await FirebaseFirestore.instance.collection('Patients')
          .doc(patientId)
          .get();

      if (patientDoc.exists) {
        var patientData = patientDoc.data();
        patientList.add({
          'id': patientId,
          'name': "${patientData?['FirstName'] ?? patientData?['Firstname'] ??
              patientData?['firstName'] ?? 'Unknown'} "
              "${patientData?['LastName'] ?? patientData?['Lastname'] ??
              patientData?['lastName'] ?? ''}",
          'age': "${patientData?['Age'] ?? patientData?['age'] ?? 'N/A'}",
          'gender': "${patientData?['Gender'] ?? patientData?['gender'] ??
              'N/A'}",
          'phone': patientData?['PhoneNumber'] ?? patientData?['phone'] ??
              'N/A',
        });
      }
    }

    setState(() {
      allPatients = patientList;
      filteredPatients = patientList;
      isLoading = false;
    });
  }

  void filterPatients(String query) {
    setState(() {
      filteredPatients = allPatients
          .where((patient) =>
          patient['name'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: const Text("Online Patients"), showBackArrow: true),
      body: Column(
        children: [
          SearchBox(controller: searchController, onChanged: filterPatients),
          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(), // Show loader while fetching data
            )
                : filteredPatients.isEmpty
                ? const Center(
              child: Text(
                "No patients found",
                style: TextStyle(color: Colors.red, fontSize: 18),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredPatients.length,
              itemBuilder: (context, index) {
                final patient = filteredPatients[index];

                return GestureDetector(
                  onTap: () {
                    Get.to(() => PatientAppointmentsScreen(
                        patientId: patient['id'],
                        patientName: patient['name']));
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text("Age: ${patient['age']}"),
                          Text("Gender: ${patient['gender']}"),
                          Text("Phone: ${patient['phone']}"),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}