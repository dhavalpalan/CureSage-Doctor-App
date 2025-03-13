import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../utils/validators/validation.dart';

class OfflineAppointments extends StatelessWidget {
  const OfflineAppointments({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(
        title: const Text('Set Offline Appointment'),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: OfflineAptForm(),
        ),
      ),
    );
  }
}



class OfflineAptForm extends StatelessWidget {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fname = TextEditingController();
  final TextEditingController lname = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController dateController = TextEditingController(text: DateTime.now().toLocal().toString().split(' ')[0]);
  final RxnString gender = RxnString();

  OfflineAptForm({super.key});

  Future<void> saveOfflineAppointment() async {
    try {
      // Convert input values to lowercase for case-insensitive search
      String normalizedFName = fname.text.trim().toLowerCase();
      String normalizedLName = lname.text.trim().toLowerCase();

      // Step 1: Check if the patient already exists
      QuerySnapshot query = await FirebaseFirestore.instance
          .collection('OfflinePatients')
          .where('normalizedFirstName', isEqualTo: normalizedFName)
          .where('normalizedLastName', isEqualTo: normalizedLName)
          .where('age', isEqualTo: age.text.trim()) // Age remains case-sensitive
          .where('gender', isEqualTo: gender.value)
          .limit(1)
          .get();

      String patientId;

      if (query.docs.isNotEmpty) {
        // Patient exists, reuse their ID
        patientId = query.docs.first.id;
      } else {
        // Patient does not exist, create a new record
        DocumentReference patientRef = await FirebaseFirestore.instance
            .collection('OfflinePatients')
            .add({
          'firstName': fname.text.trim(), // Store actual input
          'lastName': lname.text.trim(),
          'normalizedFirstName': normalizedFName, // Store in lowercase
          'normalizedLastName': normalizedLName,
          'age': age.text.trim(),
          'gender': gender.value,
          'createdAt': Timestamp.now(),
        });

        patientId = patientRef.id;
      }

      // Step 2: Create an appointment linked to the patient
      await FirebaseFirestore.instance.collection('OfflineAppointments').add({
        'PatientId': patientId,
        'patientName': '${fname.text.trim()} ${lname.text.trim()}',
        'patientAge': age.text.trim(),
        'patientGender': gender.value,
        'appointmentDate': Timestamp.fromDate(DateTime.now()),
        'status': 'Scheduled',
        'illness': '',
        'medicines': [],
        'totalCost': 0,
        'createdAt': Timestamp.now(),
      });

      // Show success message
      Get.snackbar("Success", "Offline appointment saved successfully!",
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white);

      // Clear form fields
      fname.clear();
      lname.clear();
      age.clear();
      gender.value = null;
    } catch (e) {
      Get.snackbar("Error", "Failed to save appointment.",
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          // First Name & Last Name Fields
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  validator: (value) => CValidators.validateEmptyText("First Name", value),
                  controller: fname,
                  decoration: const InputDecoration(
                      label: Text('First Name'), prefixIcon: Icon(Iconsax.user)),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: TextFormField(
                  validator: (value) => CValidators.validateEmptyText("Last Name", value),
                  controller: lname,
                  decoration: const InputDecoration(
                      label: Text('Last Name'), prefixIcon: Icon(Iconsax.user)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16.0),

          // Age & Gender Dropdown
          TextFormField(
            validator: (value) => CValidators.validateAge(value),
            controller: age,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(label: Text('Age')),
          ),
          const SizedBox(height: 16.0),
          DropDownMenu(selectedValue: gender),
          const SizedBox(height: 16.0),

          // Date Field
          TextFormField(
            controller: dateController,
            decoration: const InputDecoration(
              label: Text('Appointment Date'),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            readOnly: true,
          ),


          const SizedBox(height: 32.0),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) {
                    return; // Stop if validation fails
                  }
                  saveOfflineAppointment();
                },
                child: const Text('Save Appointment')),
          ),
        ],
      ),
    );
  }
}

class DropDownMenu extends StatelessWidget {
  final RxnString selectedValue;

  const DropDownMenu({super.key, required this.selectedValue});

  @override
  Widget build(BuildContext context) {
    return Obx(() => DropdownButtonFormField<String>(
      value: selectedValue.value, // Use RxnString value
      hint: const Text('Select Gender'),
      items: const [
        DropdownMenuItem(value: 'male', child: Text('Male')),
        DropdownMenuItem(value: 'female', child: Text('Female')),
        DropdownMenuItem(value: 'other', child: Text('Other')),
      ],
      onChanged: (newValue) {
        selectedValue.value = newValue; // Update RxnString value
      },
      validator: (value) {
        if (value == null) {
          return 'Please select an option';
        }
        return null;
      },
    ));
  }
}