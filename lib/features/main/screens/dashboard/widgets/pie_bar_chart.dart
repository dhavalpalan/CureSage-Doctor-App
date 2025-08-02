import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/dashboard_controller.dart';
import 'chart_widgets.dart';

class PieBarChart extends StatefulWidget {
  const PieBarChart({
    super.key,
    required this.chartWidgets,
    required this.darkMode,
  });

  final ChartWidgets chartWidgets;
  final bool darkMode;

  @override
  _PieBarChartState createState() => _PieBarChartState();
}

class _PieBarChartState extends State<PieBarChart> {
  final AppointmentStatsController aptController = Get.put(AppointmentStatsController());

  @override
  void initState() {
    super.initState();
    aptController.fetchLastWeekAppointments();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return SingleChildScrollView(
      child: screenWidth > 600
          ? Row( // Use Row layout for tablets & large screens
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _buildPieChartSection(),
          ),
          SizedBox(width: 20),
          Expanded(
            child: _buildBarChartSection(),
          ),
        ],
      )
          : Column( // Use Column layout for mobile screens
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPieChartSection(),
          SizedBox(height: 20),
          _buildBarChartSection(),
        ],
      ),
    );
  }

  Widget _buildPieChartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Top Diseases', style: Theme.of(context).textTheme.headlineMedium),
        SizedBox(height: 10),
        widget.chartWidgets.buildPieChart(widget.darkMode),
      ],
    );
  }

  Widget _buildBarChartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Patients per Day', style: Theme.of(context).textTheme.headlineMedium),
        SizedBox(height: 10),
        Obx(() => widget.chartWidgets.buildBarChart(widget.darkMode, aptController.lastWeekAppointments)),
      ],
    );
  }
}