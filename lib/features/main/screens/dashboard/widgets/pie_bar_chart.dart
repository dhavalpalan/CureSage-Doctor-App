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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top Diseases', style: Theme.of(context).textTheme.headlineMedium),
              SizedBox(height: 10),
              widget.chartWidgets.buildPieChart(widget.darkMode),
            ],
          ),
        ),
        SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Patients per Day', style: Theme.of(context).textTheme.headlineMedium),
              SizedBox(height: 10),
              Obx(() => widget.chartWidgets.buildBarChart(widget.darkMode, aptController.lastWeekAppointments)),
            ],
          ),
        ),
      ],
    );
  }
}
