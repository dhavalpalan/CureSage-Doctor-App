import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../data/repositories/user/user_repository.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/http/network_manager.dart';
import '../../../../utils/loaders/loaders.dart';
import '../../../../utils/popups/full_screen_loader.dart';
import '../../../personalization/models/user_model.dart';
import '../../screens/signup/verify_email.dart';

class SignupController extends GetxController {
  static SignupController get instance => Get.find();

  final fname = TextEditingController();
  final lname = TextEditingController();
  final username = TextEditingController();
  final email = TextEditingController();
  final phoneNumber = TextEditingController();
  final age = TextEditingController();
  final password = TextEditingController();
  final gender = RxnString();
  final hidePassword = true.obs;
  final privacyPolicy = true.obs;
  var isDoctor = false.obs;
  var isStaff = false.obs;
  GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final UserRepository _userRepository = UserRepository.instance;
  final AuthenticationRepository _authRepository = AuthenticationRepository.instance;
  void selectRole(bool isDoctorSelected) {
    isDoctor.value = isDoctorSelected;
    isStaff.value = !isDoctorSelected;
  }

  void signup() async {
    try {
      final authRepo = AuthenticationRepository.instance;
      final userRepository = Get.put(UserRepository());

      CFullScreenLoader.openLoadingDialog(
          "We are processing your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!signupFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!privacyPolicy.value) {
        CLoaders.warningSnackBar(
            title: "Accept Privacy Policy",
            message:
            "In order to create account you must accept Privacy Policy & Terms of use"
        );
        return;
      }

      if (gender.value == null) {
        CFullScreenLoader.stopLoading();
        CLoaders.warningSnackBar(
            title: "Select Gender",
            message: "Please select your gender before signing up");
        return;
      }

      if (isDoctor.value) {
        bool isApproved = await _userRepository.isApprovedDoctor(phoneNumber.text.trim());
        if (!isApproved) {
          throw "This phone number is not approved for doctor signup.";
        }
      }

      if (!isDoctor.value && !isStaff.value) {
        Get.snackbar("Error", "Please select a role (Doctor or Staff)");
        return;
      }

      final userCredential = await AuthenticationRepository.instance
          .registerWithEmailAndPassword(
          email.text.trim(), password.text.trim()
      );


      final newUser = UserModel(
        id: userCredential.user!.uid,
        firstname: fname.text.trim(),
        lastname: lname.text.trim(),
        username: username.text.trim(),
        email: email.text.trim(),
        phoneNumber: phoneNumber.text.trim(),
        profilePicture: '',
        age: age.text.trim(),
        gender: gender.value,
        role: isDoctor.value ? "Doctor" : "Staff",
      );


      await userRepository.saveUserRecord(newUser);

      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: "Congratulations", message: "Your account has been created! Verify email to continue");

      Get.to(()=> VerifyEmail(email: email.text.trim()));

    } catch (e) {
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }
}