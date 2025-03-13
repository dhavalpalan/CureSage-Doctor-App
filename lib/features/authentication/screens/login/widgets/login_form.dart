import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../../utils/validators/validation.dart';
import '../../../controller/login/login_controller.dart';
import '../../password_configuration/forgot_password.dart';
import '../../signup/signup.dart';

class LoginForm extends StatelessWidget {
  final String userType;

  const LoginForm({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    return Form(
      key: controller.loginFormKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Column(children: [
          TextFormField(
            controller: controller.email,
            validator: (value) => CValidators.validateEmail(value),
            decoration: InputDecoration(
              prefixIcon: Icon(Iconsax.direct_right),
              label: Text('$userType E-mail'),
            ),
          ),
          const SizedBox(height: 16.0),
          Obx(
                () => TextFormField(
              controller: controller.password,
              validator: (value) => CValidators.validateEmptyText("Password", value),
              obscureText: controller.hidePassword.value,
              decoration: InputDecoration(
                  prefixIcon: Icon(Iconsax.password_check),
                  label: Text('Password'),
                  suffixIcon: IconButton(
                    onPressed: () => controller.hidePassword.value = !controller.hidePassword.value,
                    icon: Icon(controller.hidePassword.value ? Iconsax.eye_slash : Iconsax.eye),
                  )),
            ),
          ),
          const SizedBox(height: 8.0),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(
              children: [
                Obx(() => Checkbox(
                    value: controller.rememberMe.value,
                    onChanged: (value) => controller.rememberMe.value = !controller.rememberMe.value)),
                Text('Remember me'),
              ],
            ),
            TextButton(
                onPressed: () => Get.to(() => ForgotPassword()),
                child: Text('Forgot Password?'))
          ]),
          const SizedBox(height: 32.0),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: () => controller.emailAndPasswordLogin(userType),
                  child: Text('Log in'))),
          const SizedBox(height: 16.0),
          SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                  onPressed: () => Get.to(() => const SignupScreen()),
                  child: Text('Create account'))),
          const SizedBox(height: 16.0),
        ]),
      ),
    );
  }
}