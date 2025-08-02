import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:curesage_doctor/utils/helpers/helper_functions.dart';

import '../../../../common/widgets/appbar/appbar.dart';

class RevenueReports extends StatefulWidget {
  const RevenueReports({super.key});

  @override
  _RevenueReportsState createState() => _RevenueReportsState();
}

class _RevenueReportsState extends State<RevenueReports> {
  bool darkMode = false;
  List<double> weeklyRevenue = List.filled(7, 0); // 7 days revenue
  List<double> monthlyRevenue = List.filled(12, 0); // 12 months revenue
  double totalRevenue = 0; // New variable for total revenue
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRevenueData();
  }

  Future<void> fetchRevenueData() async {
    try {
      DateTime now = DateTime.now();
      DateTime weekStart = now.subtract(Duration(days: now.weekday - 1)); // Start of the week (Monday)
      DateTime monthStart = DateTime(now.year, now.month, 1); // Start of the month

      QuerySnapshot onlineSnapshot = await FirebaseFirestore.instance.collection('Appointments').get();
      QuerySnapshot offlineSnapshot = await FirebaseFirestore.instance.collection('OfflineAppointments').get();

      // Process Weekly & Monthly Revenue
      List<double> tempWeeklyRevenue = List.filled(7, 0);
      List<double> tempMonthlyRevenue = List.filled(12, 0);
      double tempTotalRevenue = 0; // Temporary variable for total revenue

      for (var doc in onlineSnapshot.docs + offlineSnapshot.docs) {
        DateTime appointmentDate = (doc['appointmentDate'] as Timestamp).toDate();
        double cost = (doc['totalCost'] as num).toDouble();

        // Weekly Revenue Calculation
        if (appointmentDate.isAfter(weekStart) && appointmentDate.isBefore(now.add(Duration(days: 1)))) {
          int dayIndex = appointmentDate.weekday - 1;
          tempWeeklyRevenue[dayIndex] += cost;
        }

        // Monthly Revenue Calculation
        int monthIndex = appointmentDate.month - 1;
        tempMonthlyRevenue[monthIndex] += cost;

        // Total Revenue Calculation (Sum of all months)
        tempTotalRevenue += cost;
      }

      setState(() {
        weeklyRevenue = tempWeeklyRevenue.isEmpty ? List.filled(7, 1) : tempWeeklyRevenue;
        monthlyRevenue = tempMonthlyRevenue.isEmpty ? List.filled(12, 1) : tempMonthlyRevenue;
        totalRevenue = tempTotalRevenue;
        isLoading = false;
      });

    } catch (e) {
      print("Error fetching revenue data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    darkMode = CHelperfunctions.isDarkMode(context);
    double todayRevenue = 0;
    DateTime now = DateTime.now();

    for (var i = 0; i < 7; i++) {
      if (now.weekday - 1 == i) {
        todayRevenue = weeklyRevenue[i];
        break;
      }
    }

    return Scaffold(
      backgroundColor: darkMode ? Colors.black : Colors.grey[200],
      appBar: CAppBar(
        title: Text('Revenue Reports'),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  "Reports",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: darkMode ? Colors.white : Colors.black,
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Revenue Summary Cards
              Wrap(
                spacing: 8, // Horizontal spacing
                runSpacing: 8, // Vertical spacing
                alignment: WrapAlignment.center,
                children: [
                  _buildCard("Total Revenue", "₹${totalRevenue.toStringAsFixed(2)}", Colors.red),
                  _buildCard("Monthly Revenue", "₹${monthlyRevenue[DateTime.now().month - 1].toStringAsFixed(2)}", Colors.blue),
                  _buildCard("Weekly Revenue", "₹${weeklyRevenue.reduce((a, b) => a + b).toStringAsFixed(2)}", Colors.orange),
                  _buildCard("Today's Revenue", "₹${todayRevenue.toStringAsFixed(2)}", Colors.green),
                ],
              ),


              SizedBox(height: 24),

              // Weekly Revenue Chart
              _buildChartContainer(
                title: "Weekly Revenue",
                chart: _buildWeeklyRevenueChart(),
                legendItems: [_buildLegendItem("Weekly Revenue", Colors.orange)],
              ),

              SizedBox(height: 24),

              // Monthly Revenue Chart
              _buildChartContainer(
                title: "Monthly Revenue",
                chart: _buildMonthlyRevenueChart(),
                legendItems: [_buildLegendItem("Monthly Revenue", Colors.blue)],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, String amount, Color color) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 2 - 24, // Ensure 2 cards per row
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: darkMode ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 2),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text(amount, style: TextStyle(color: darkMode ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContainer({required String title, required Widget chart, required List<Widget> legendItems}) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 2)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: darkMode ? Colors.white : Colors.black)),
          SizedBox(height: 16),
          SizedBox(
            height: 250,
            width: double.infinity, // Ensure it takes the full width
            child: isLoading ? Center(child: CircularProgressIndicator()) : chart,
          ),
          SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: legendItems),
        ],
      ),
    );
  }

  Widget _buildWeeklyRevenueChart() {
    return BarChart(
      BarChartData(
        maxY: weeklyRevenue.every((value) => value == 0) ? 10 : weeklyRevenue.reduce((a, b) => a > b ? a : b) + 5,
        barGroups: List.generate(7, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(toY: weeklyRevenue[index], color: Colors.orange, width: 16),
            ],
          );
        }),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  List<String> days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8), // Adds spacing
                    child: Text(days[value.toInt()], style: TextStyle(fontSize: 12)),
                  );
                },
              ),
            ),
          )
      ),
    );
  }

  Widget _buildMonthlyRevenueChart() {
    return BarChart(
      BarChartData(
        maxY: monthlyRevenue.reduce((a, b) => a > b ? a : b) + 50,
        barGroups: List.generate(12, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(toY: monthlyRevenue[index], color: Colors.blue, width: 16),
            ],
          );
        }),
        titlesData: _buildTitles(["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]),
      ),
    );
  }

  FlTitlesData _buildTitles(List<String> labels) {
    return FlTitlesData(
      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Text(labels[value.toInt()]))),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(children: [Container(width: 14, height: 14, color: color), SizedBox(width: 6), Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold))]);
  }
}
