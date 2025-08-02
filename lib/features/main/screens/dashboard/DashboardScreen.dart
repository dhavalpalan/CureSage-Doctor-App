import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage_doctor/features/main/controller/dashboard_controller.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/widgets/chart_widgets.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/widgets/line_chart.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/widgets/pie_bar_chart.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/widgets/sidebar.dart';
import 'package:curesage_doctor/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../common/widgets/appbar/shimmer.dart';
import '../../../personalization/controller/user_controller.dart';

class DashboardScreen extends StatelessWidget {
  final int selectedEntries;
  DashboardScreen({this.selectedEntries = 10});
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());
    final AppointmentStatsController aptController = Get.put(AppointmentStatsController());
    final darkMode = CHelperfunctions.isDarkMode(context);
    final chartWidgets = Get.put(ChartWidgets());

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Obx(() {
          String role = controller.user.value.role;

          if (controller.profileLoading.value) {
            return const CShimmerEffect(width: 30, height: 15);
          } else {
            return Text(
              role == "Doctor" ? "Welcome Dr. ${controller.user.value.fullName}" : "Welcome ${controller.user.value.fullName}",
              style: Theme.of(context).textTheme.headlineMedium,
            );
          }
        }),
        leading: Builder(builder: (context) {
          return IconButton(
            icon: Icon(Icons.menu, color: darkMode ? Colors.white : Colors.black),
            onPressed: Scaffold.of(context).openDrawer,
          );
        }),
      ),
      drawer: SidebarDrawer(darkMode: darkMode, controller: controller),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patients per month', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 10),
            LineCharts(darkMode: darkMode, chartWidgets: chartWidgets, aptController: aptController),
            SizedBox(height: 20),
            PieBarChart(chartWidgets: chartWidgets, darkMode: darkMode),
            SizedBox(height: 32),

            LayoutBuilder(builder: (context, constraints) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Appointment List | ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  Divider(),

                  // Show Entries & Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text("Show "),
                                Obx(() => DropdownButton<int>(
                                  value: aptController.selectedEntries.value,
                                  items: [10, 25, 50, 100].map((int value) {
                                    return DropdownMenuItem<int>(
                                      value: value,
                                      child: Text(value.toString()),
                                    );
                                  }).toList(),
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      aptController.selectedEntries.value = newValue;
                                    }
                                  },
                                )),
                                Text(" entries"),
                              ],
                            ),
                            Row(
                              children: [
                                Text("Search: "),
                                SizedBox(
                                  width: constraints.maxWidth * 0.3, // Responsive width
                                  child: TextField(
                                    onChanged: (value) {
                                      aptController.searchQuery.value = value;
                                    },
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      border: OutlineInputBorder(),
                                      hintText: "Search...",
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Obx(() {
                    var filteredAppointments = aptController.offlineAppointments.where((appointment) {
                      String query = aptController.searchQuery.value.toLowerCase();
                      return appointment['patientName']?.toLowerCase().contains(query) == true ||
                          appointment['illness']?.toLowerCase().contains(query) == true ||
                          appointment['status']?.toLowerCase().contains(query) == true;
                    }).toList();

                    var displayedAppointments = filteredAppointments.take(aptController.selectedEntries.value).toList();

                    if (displayedAppointments.isEmpty) {
                      return Center(child: Padding(padding: EdgeInsets.all(10), child: Text('No offline appointments found')));
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          columnSpacing: constraints.maxWidth < 600 ? 10 : 30, // Adjust column spacing
                          columns: [
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Patient')),
                            DataColumn(label: Text('Illness')),
                            DataColumn(label: Text('Status')),
                          ],
                          rows: displayedAppointments.map((appointment) {
                            return DataRow(
                              cells: [
                                DataCell(Text(
                                  appointment['appointmentDate'] != null
                                      ? DateFormat('dd MMM yyyy').format(
                                      (appointment['appointmentDate'] as Timestamp).toDate())
                                      : 'N/A',
                                )),
                                DataCell(Text(appointment['patientName'] ?? 'N/A')),
                                DataCell(Text(appointment['illness'] ?? 'N/A')),
                                DataCell(
                                  Text(
                                    appointment['status'] ?? 'N/A',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: appointment['status'] == 'Completed' ? Colors.blue : Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  }),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
