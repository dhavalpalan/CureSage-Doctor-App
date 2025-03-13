import 'package:curesage_doctor/common/widgets/appbar/appbar.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/patient_details.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/search_box.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class PatientsList extends StatefulWidget {
  const PatientsList({super.key});

  @override
  State<PatientsList> createState() => _PatientsListState();
}

class _PatientsListState extends State<PatientsList> {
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

    setState(() {
      isLoading = true; // Start loading
    });


    Set<String> uniquePatientIds = {};
    List<Map<String, dynamic>> patientList = [];

    // Fetch online patients from Appointments
    await fetchPatientsFromCollection('Appointments', uniquePatientIds, patientList, isOffline: false);

    // Fetch offline patients from OfflineAppointments
    await fetchPatientsFromCollection('OfflineAppointments', uniquePatientIds, patientList, isOffline: true);

    setState(() {
      allPatients = patientList;
      filteredPatients = patientList;
      isLoading = false;
    });
  }

  Future<void> fetchPatientsFromCollection(
      String collectionName, Set<String> uniquePatientIds, List<Map<String, dynamic>> patientList,
      {required bool isOffline}) async {
    QuerySnapshot appointmentsSnapshot =
    await FirebaseFirestore.instance.collection(collectionName).get();

    for (var appointment in appointmentsSnapshot.docs) {
      String patientId = appointment['PatientId'] ?? appointment.id;

      // Convert patientId to lowercase for case-insensitive comparison
      String normalizedPatientId = patientId.toLowerCase();

      if (uniquePatientIds.contains(normalizedPatientId)) {
        continue;
      }

      uniquePatientIds.add(normalizedPatientId);

      // Try fetching patient details from Users (Online Patients)
      if (!isOffline) {
        var userDoc = await FirebaseFirestore.instance.collection('Users').doc(patientId).get();

        if (userDoc.exists) {
          var userData = userDoc.data();
          patientList.add({
            'id': patientId,
            'name': "${userData?['FirstName'] ?? userData?['Firstname'] ?? 'Unknown'} "
                "${userData?['LastName'] ?? userData?['Lastname'] ?? ''}",
            'age': "${userData?['Age'] ?? userData?['age'] ?? 'N/A'}",
            'gender': "${userData?['Gender'] ?? userData?['gender'] ?? 'N/A'}",
            'phone': userData?['PhoneNumber'] ?? 'N/A',
          });
          continue;
        }
      }

      // Try fetching patient details from Patients (Online Patients)
      var patientDoc = await FirebaseFirestore.instance.collection('Patients').doc(patientId).get();
      if (patientDoc.exists) {
        var patientData = patientDoc.data();
        patientList.add({
          'id': patientId,
          'name': "${patientData?['FirstName'] ?? patientData?['Firstname'] ?? patientData?['firstName'] ?? 'Unknown'} "
              "${patientData?['LastName'] ?? patientData?['Lastname'] ?? patientData?['lastName'] ?? ''}",
          'age': "${patientData?['Age'] ?? patientData?['age'] ?? 'N/A'}",
          'gender': "${patientData?['Gender'] ?? patientData?['gender'] ?? 'N/A'}",
        });
        continue;
      }

      // Try fetching patient details from OfflinePatients (Offline Patients)
      var offlineDoc = await FirebaseFirestore.instance.collection('OfflinePatients').doc(patientId).get();
      if (offlineDoc.exists) {
        var offlineData = offlineDoc.data();
        patientList.add({
          'id': patientId,
          'name': "${offlineData?['FirstName'] ?? offlineData?['firstName'] ?? 'Unknown'} "
              "${offlineData?['LastName'] ?? offlineData?['lastName'] ?? ''}",
          'age': "${offlineData?['Age'] ?? offlineData?['age'] ?? 'N/A'}",
          'gender': "${offlineData?['Gender'] ?? offlineData?['gender'] ?? 'N/A'}",
          'phone': offlineData?['PhoneNumber'] ?? offlineData?['phone'] ?? 'N/A',
        });
      }
    }
  }

  void filterPatients(String query) {
    setState(() {
      filteredPatients = allPatients
          .where((patient) => patient['name'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: const Text("All Patients"), showBackArrow: true),
      body: Column(
        children: [
          SearchBox(controller: searchController, onChanged: filterPatients),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator()) // Show loader when fetching data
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
                      patientName: patient['name'],
                    ));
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