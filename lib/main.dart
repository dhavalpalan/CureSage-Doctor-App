import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'app.dart';
import 'data/repositories/authentication/authentication_repository.dart';
import 'features/main/controller/dashboard_controller.dart';
import 'firebase_options.dart';
import 'dart:html' as html;


Future<void> main() async {

  html.document.title = "CureSage Doctor";

  Get.put(AppointmentStatsController());
  final WidgetsBinding widgetsBinding =
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
      .then((FirebaseApp value) => Get.put(AuthenticationRepository()));

  runApp(const App());
}
