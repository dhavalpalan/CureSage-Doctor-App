import 'package:curesage_doctor/features/main/screens/appointment/view_appointments.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/DashboardScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../utils/constants/image_strings.dart';
import '../../../../authentication/screens/login/login.dart';
import '../../../../personalization/controller/user_controller.dart';
import '../../../../personalization/screens/profile/profile.dart';
import '../../appointment/set_appointments.dart';
import '../../medicines/provide_medicines.dart';
import '../../offline_appointments/offline_appointments.dart';
import '../../offline_appointments/view_all_offline_appointments.dart';
import '../../offline_appointments/view_today_offline_appointments.dart';
import '../../patients/offline_patients_list.dart';
import '../../patients/online_patients_list.dart';
import '../../patients/patients_list.dart';
import '../../reports/reports.dart';

class SidebarDrawer extends StatelessWidget {
  const SidebarDrawer({
    super.key,
    required this.darkMode,
    required this.controller,
  });

  final bool darkMode;
  final UserController controller;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [

          DrawerHeader(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(image: AssetImage(darkMode?CImages.darkAppLogo: CImages.lightAppLogo),height: 96),
                SizedBox(height: 10),
                Text(
                  'CureSage',
                  style: Theme.of(context).textTheme.headlineSmall ,
                ),
              ],
            ),
          ),

          ListTile(
            leading: Icon(Icons.dashboard),

            title: const Text("Dashboard"),
            onTap: () => Get.to(() => DashboardScreen()),
          ),

          Obx(() {
            String role = controller.user.value.role;
            return ExpansionTile(leading: Icon(Icons.settings),
              title: Text(role == "Doctor" ? "Doctor" : "Staff"),
              children: [
                ListTile(
                  title: Text(role == "Doctor" ? "Doctor Profile" : "Staff Profile"),
                  onTap: () => Get.to(() => ProfileScreen()),
                )
              ],
            );
          }
          ),
          ExpansionTile(leading: Icon(Icons.settings),
            title: Text("Patients"),
            children: [
              ListTile(
                leading: Icon(Icons.groups),
                title: Text("All Patients"),
                onTap: ()=> Get.to(()=> PatientsList()),
              ),ListTile(
                leading: Icon(Icons.people),
                title: Text('Offline Patients'),
                onTap: () {
                  Get.to(() => OfflinePatientsScreen());
                },
              ),
              ListTile(
                leading: Icon(Icons.wifi),
                title: Text('Online Patients'),
                onTap: () {
                  Get.to(() => OnlinePatientsScreen());
                },
              ),
            ],
          ),
          Obx(() {
            String role = controller.user.value.role;
            return ExpansionTile(
              leading: Icon(Icons.calendar_today),
              title: Text("Online Appointments"),
              children: [
                if (role == "Doctor") // Only show for Doctors
                  ListTile(
                    title: Text("Set Appointment Time"),
                    onTap: () => Get.to(() => SetAppointmentScreen()),
                  ),
                ListTile(
                  title: Text("View Appointments"),
                  onTap: ()=>Get.to(()=>ViewAppointmentsScreen()),
                ),
              ],
            );
          }),

          Obx(() {
            String role = controller.user.value.role;
            return Column(
              children: [
                ExpansionTile(
                  leading: Icon(Icons.offline_bolt),
                  title: const Text("Offline Tokens"),
                  children: [
                    ListTile(
                      title: const Text("Set Offline Schedule"),
                      onTap: () => Get.to(() => OfflineAppointments()),
                    ),
                    ListTile(
                      title: const Text("View Today's Offline Schedule"),
                      onTap: () => Get.to(() => ViewTodayOfflineAppointments()),
                    ),
                    // ListTile(
                    //   title: const Text("View All Offline Appointments"),
                    //   onTap: () => Get.to(() => ViewAllOfflineAppointments()),
                    // )
                  ],
                ),
                ListTile(
                  leading: Icon(role == "Doctor" ? Icons.pie_chart : Icons.medical_services),
                  title: Text(role == "Doctor" ? "Reports" : "Provide Medicines"),
                  onTap: () => Get.to(() => role == "Doctor" ? RevenueReports() : ProvideMedicinesScreen()),
                ),
              ],
            );
          }),

        ],

      ),
    );
  }
}
