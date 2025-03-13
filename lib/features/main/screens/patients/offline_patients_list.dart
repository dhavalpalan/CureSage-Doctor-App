import 'package:curesage_doctor/common/widgets/appbar/appbar.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/patient_details.dart';
import 'package:curesage_doctor/features/main/screens/patients/widgets/search_box.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class OfflinePatientsScreen extends StatefulWidget {
  const OfflinePatientsScreen({super.key});

  @override
  State<OfflinePatientsScreen> createState() => _OfflinePatientsScreenState();
}

class _OfflinePatientsScreenState extends State<OfflinePatientsScreen> {
  final TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> allPatients = [];
  List<Map<String, dynamic>> filteredPatients = [];
  bool isLoading = true; // Track loading state

  @override
  void initState() {
    super.initState();
    fetchUniquePatients();
  }

  Future<void> fetchUniquePatients() async {
    Set<String> uniquePatientIds = {};
    List<Map<String, dynamic>> patientList = [];

    // Fetch offline patients only
    await fetchPatientsFromCollection('OfflineAppointments', uniquePatientIds, patientList);

    setState(() {
      allPatients = patientList;
      filteredPatients = patientList;
      isLoading = false; // Mark loading as complete
    });
  }

  Future<void> fetchPatientsFromCollection(
      String collectionName, Set<String> uniquePatientIds, List<Map<String, dynamic>> patientList) async {
    QuerySnapshot appointmentsSnapshot =
    await FirebaseFirestore.instance.collection(collectionName).get();

    for (var appointment in appointmentsSnapshot.docs) {
      String patientId = appointment['PatientId'] ?? appointment.id;

      if (uniquePatientIds.contains(patientId)) continue;
      uniquePatientIds.add(patientId);

      // Fetch from OfflinePatients only
      var offlineDoc =
      await FirebaseFirestore.instance.collection('OfflinePatients').doc(patientId).get();
      if (offlineDoc.exists) {
        var offlineData = offlineDoc.data();
        patientList.add({
          'id': patientId,
          'name': "${offlineData?['firstName'] ?? 'Unknown'} ${offlineData?['lastName'] ?? ''}",
          'age': "${offlineData?['age'] ?? 'N/A'}",
          'gender': "${offlineData?['gender'] ?? 'N/A'}",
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
      appBar: CAppBar(title: const Text("Offline Patients"), showBackArrow: true),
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
                        patientId: patient['id'], patientName: patient['name']));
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
