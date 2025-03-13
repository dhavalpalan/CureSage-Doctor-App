import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AppointmentStatsController extends GetxController {
  RxMap<String, int> monthlyAppointments = <String, int>{}.obs;
  RxMap<String, int> lastWeekAppointments = <String, int>{}.obs;
  var selectedEntries = 10.obs;
  var appointments = <Map<String, dynamic>>[].obs;
  var offlineAppointments = <Map<String, dynamic>>[].obs;
  var searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMonthlyAppointments();
    fetchLastWeekAppointments();
    fetchOfflineAppointmentsForToday();
  }

  /// Fetches monthly appointment statistics
  Future<void> fetchMonthlyAppointments() async {
    try {
      DateTime now = DateTime.now();
      DateTime startOfYear = DateTime(now.year, 1, 1);

      // Fetch both online and offline appointments
      var onlineSnapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfYear))
          .get();

      var offlineSnapshot = await FirebaseFirestore.instance
          .collection('OfflineAppointments')
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfYear))
          .get();

      Map<String, int> monthlyData = {};

      // Process online & offline appointments
      for (var doc in [...onlineSnapshot.docs, ...offlineSnapshot.docs]) {
        var data = doc.data();
        if (!data.containsKey('appointmentDate')) continue;

        DateTime date;
        try {
          date = (data['appointmentDate'] as Timestamp).toDate();
        } catch (e) {
          print("Error parsing date for document ${doc.id}: $e");
          continue;
        }

        String monthKey = "${date.month}-${date.year}"; // Example: "1-2025", "2-2025"
        monthlyData[monthKey] = (monthlyData[monthKey] ?? 0) + 1;
      }

      monthlyAppointments.assignAll(monthlyData);
      print("Monthly Appointments: $monthlyAppointments");
    } catch (e) {
      print("Error fetching monthly appointments: $e");
    }
  }

  /// Fetches daily appointment statistics for the last 7 days
  Future<void> fetchLastWeekAppointments() async {
    try {
      DateTime today = DateTime.now();
      DateTime oneWeekAgo = today.subtract(Duration(days: 6));
      DateFormat formatter = DateFormat('yyyy-MM-dd');

      // Fetch online and offline appointments
      var onlineSnapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(oneWeekAgo))
          .where('appointmentDate', isLessThanOrEqualTo: Timestamp.fromDate(today))
          .get();

      var offlineSnapshot = await FirebaseFirestore.instance
          .collection('OfflineAppointments')
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(oneWeekAgo))
          .where('appointmentDate', isLessThanOrEqualTo: Timestamp.fromDate(today))
          .get();

      Map<String, int> dailyData = {
        for (int i = 6; i >= 0; i--) formatter.format(today.subtract(Duration(days: i))): 0
      };

      // Process online & offline appointments
      for (var doc in [...onlineSnapshot.docs, ...offlineSnapshot.docs]) {
        var data = doc.data();
        if (!data.containsKey('appointmentDate')) continue;

        DateTime date = (data['appointmentDate'] as Timestamp).toDate();
        String dateKey = formatter.format(date);

        if (dailyData.containsKey(dateKey)) {
          dailyData[dateKey] = (dailyData[dateKey] ?? 0) + 1;
        }
      }

      lastWeekAppointments.assignAll(dailyData);
    } catch (e) {
      print("Error fetching last week's appointments: $e");
    }
  }

  /// Fetches today's appointments and updates in real-time
  void fetchAppointments() async {
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Listen to real-time updates for online and offline appointments
    FirebaseFirestore.instance
        .collection('Appointments')
        .where('appointmentDate', isEqualTo: today)
        .orderBy('Time') // Ensure 'Time' field exists and is indexed
        .limit(selectedEntries.value)
        .snapshots()
        .listen((onlineSnapshot) {
      FirebaseFirestore.instance
          .collection('OfflineAppointments')
          .where('appointmentDate', isEqualTo: today)
          .orderBy('Time') // Ensure 'Time' field exists and is indexed
          .limit(selectedEntries.value)
          .snapshots()
          .listen((offlineSnapshot) {
        // Combine online & offline appointments
        appointments.value = [
          ...onlineSnapshot.docs.map((doc) => doc.data()),
          ...offlineSnapshot.docs.map((doc) => doc.data()),
        ];
        print("Fetched Today's Appointments: ${appointments.length}");
      });
    });
  }

  /// Updates the number of entries displayed
  void updateEntries(int newValue) {
    selectedEntries.value = newValue;
    fetchAppointments();
  }

  ///Fetches today's offline appointments
  void fetchOfflineAppointmentsForToday() async {
    try {
      DateTime today = DateTime.now();
      DateTime startOfDay = DateTime(today.year, today.month, today.day);
      DateTime endOfDay = startOfDay.add(Duration(days: 1));

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('OfflineAppointments')
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('appointmentDate', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      offlineAppointments.value = querySnapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    } catch (e) {
      print("Error fetching offline appointments: $e");
    }
  }

}
