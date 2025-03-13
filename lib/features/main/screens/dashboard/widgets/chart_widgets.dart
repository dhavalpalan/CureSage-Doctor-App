import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartWidgets{

  Future<Map<String, int>> fetchIllnessData() async {
    try {
      // Fetch online & offline appointment data in parallel
      var onlineSnapshot = FirebaseFirestore.instance.collection('Appointments').get();
      var offlineSnapshot = FirebaseFirestore.instance.collection('OfflineAppointments').get();

      var results = await Future.wait([onlineSnapshot, offlineSnapshot]);

      Map<String, int> illnessCount = {};

      // Function to process and count illnesses
      void processIllnessData(QuerySnapshot snapshot) {
        for (var doc in snapshot.docs) {
          // Explicitly cast doc.data() to Map<String, dynamic>
          var data = doc.data() as Map<String, dynamic>?;

          if (data != null && data.containsKey('illness')) {
            String illness = data['illness']?.toString().trim() ?? "";

            // Exclude null, empty, or placeholder values
            if (illness.isNotEmpty && illness.toLowerCase() != "null") {
              illnessCount[illness] = (illnessCount[illness] ?? 0) + 1;
            }
          }
        }
      }

      // Process online & offline illnesses
      processIllnessData(results[0]); // Online Appointments
      processIllnessData(results[1]); // Offline Patients

      // Sort illnesses by frequency (descending order)
      var sortedEntries = illnessCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Keep only the top 5 illnesses if there are more than 5
      if (sortedEntries.length > 5) {
        sortedEntries = sortedEntries.take(5).toList();
      }

      return Map.fromEntries(sortedEntries);
    } catch (e) {
      print("Error fetching illness data: $e");
      return {};
    }
  }

  Widget buildPieChart(bool darkMode) {
    return FutureBuilder<Map<String, int>>(
      future: fetchIllnessData(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text("No data available"));
        }

        Map<String, int> illnessData = snapshot.data!;
        return Container(
          height: 250,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: darkMode ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: illnessData.entries.map((entry) {
                int index = illnessData.keys.toList().indexOf(entry.key);
                return PieChartSectionData(
                  value: entry.value.toDouble(),
                  title: entry.key.length > 6 ? "${entry.key.substring(0, 5)}.. (${entry.value})" : "${entry.key} (${entry.value})",
                  color: getAssignedColor(index),
                  radius: 50,
                  titleStyle: TextStyle(
                    fontSize: entry.value > 1 ? 12 : 10, // Adjust font size based on value
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),

            ),
          ),
        );
      },
    );
  }

  // Function to assign colors dynamically
  Color getAssignedColor(int index) {
    final List<Color> colors = [
      Colors.blue,
      Colors.green,
      Colors.red,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
    ];
    return colors[index % colors.length]; // Ensures different colors for different indices
  }


  Widget buildBarChart(bool darkMode, Map<String, int> lastWeekData) {
    return Container(
      height: 250,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: darkMode ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: BarChart(
        BarChartData(
          gridData: FlGridData(show: false),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey[300]!, width: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value % 1 == 0) { // Show only whole numbers
                    return Text(
                      value.toInt().toString(), // Convert to integer
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    );
                  }
                  return Container(); // Hide decimal values
                },
              ),
            ),

            rightTitles: AxisTitles( // Remove right Y-axis values
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles( // Remove top X-axis values
              sideTitles: SideTitles(showTitles: false),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  List<String> dates = lastWeekData.keys.toList();
                  return Text(
                    dates[value.toInt()].substring(8), // Show only the day (DD)
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  );
                },
              ),
            ),
          ),
          barGroups: lastWeekData.entries.map((entry) {
            return BarChartGroupData(
              x: lastWeekData.keys.toList().indexOf(entry.key),
              barRods: [
                BarChartRodData(toY: entry.value.toDouble(), color: Colors.blue, width: 15),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  LineChartBarData buildLineBarData(Color color, List<int> values) {
    return LineChartBarData(
      isCurved: true,
      color: Colors.blueAccent,
      barWidth: 4,
      dotData: FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.5), // More visible glow effect
            Colors.transparent,
          ],
          begin: Alignment.topCenter, // Ensure even distribution
          end: Alignment.bottomCenter,
        ),
      ),
      spots: values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.toDouble())).toList(),
    );
  }
}