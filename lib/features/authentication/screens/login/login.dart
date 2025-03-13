import 'package:curesage_doctor/features/authentication/screens/login/widgets/login_form.dart';
import 'package:curesage_doctor/features/authentication/screens/login/widgets/login_header.dart';
import 'package:flutter/material.dart';
import '../../../../common/styles/spacing_style.dart';
import '../../../../utils/helpers/helper_functions.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = CHelperfunctions.isDarkMode(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: CSpacingStyle.paddingWithAppBarHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoginHeader(dark: dark),
                const TabBar(
                  tabs: [
                    Tab(text: 'Doctor'),
                    Tab(text: 'Staff'),
                  ],
                ),
                SizedBox(
                  height: 400,
                  child: TabBarView(
                    children: [
                      LoginForm(userType: 'Doctor',),
                      LoginForm(userType: 'Staff',),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}