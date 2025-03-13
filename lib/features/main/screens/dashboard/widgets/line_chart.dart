import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import '../../../controller/dashboard_controller.dart';
import 'chart_widgets.dart';

class LineCharts extends StatefulWidget {
  const LineCharts({
    super.key,
    required this.darkMode,
    required this.chartWidgets,
    required this.aptController,
  });

  final bool darkMode;
  final ChartWidgets chartWidgets;
  final AppointmentStatsController aptController;

  @override
  _LineChartsState createState() => _LineChartsState();
}

class _LineChartsState extends State<LineCharts> {
  @override
  void initState() {
    super.initState();
    widget.aptController.fetchMonthlyAppointments();
  }

  @override
  Widget build(BuildContext context) {
    // Get max patients count to adjust Y-axis dynamically
    int maxPatients = widget.aptController.monthlyAppointments.values.isNotEmpty
        ? widget.aptController.monthlyAppointments.values.reduce((a, b) => a > b ? a : b)
        : 10; // Default to 10 if no data is available

    // Set a dynamic interval (adjusting based on maxPatients)
    int interval = (maxPatients / 5).ceil(); // Divides into 5 steps

    return Obx(
          () => Container(
        height: 200,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.darkMode ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              horizontalInterval: interval.toDouble(), // Dynamic interval
              verticalInterval: 1,
              getDrawingHorizontalLine: (value) => FlLine(
                color: widget.darkMode ? Colors.white24 : Colors.grey[300],
                strokeWidth: 1,
              ),
              getDrawingVerticalLine: (value) => FlLine(
                color: widget.darkMode ? Colors.white24 : Colors.grey[300],
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(
              show: true,
              border: Border.all(
                color: widget.darkMode ? Colors.white24 : Colors.grey[300]!,
                width: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: interval.toDouble(), // Adjusted dynamically
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    );
                  },
                ),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: interval.toDouble(), // Adjusted dynamically
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    List<String> months = [
                      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
                      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
                    ];
                    int index = value.toInt();
                    if (index >= 0 && index < months.length) {
                      return Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(
                          months[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: widget.darkMode ? Colors.white : Colors.black,
                          ),
                        ),
                      );
                    }
                    return Container();
                  },
                ),
              ),
            ),
            lineBarsData: [
              widget.chartWidgets.buildLineBarData(
                widget.darkMode ? Colors.blueAccent : Colors.blue,
                List.generate(DateTime.now().month, (index) {
                  String key = "${index + 1}-${DateTime.now().year}";
                  return widget.aptController.monthlyAppointments[key] ?? 0;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}