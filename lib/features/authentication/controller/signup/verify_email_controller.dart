import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../../common/widgets/succes_screen/success_screen1.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/loaders/loaders.dart';

class VerifyEmailController extends GetxController {
  static VerifyEmailController get instance => Get.find();

  @override
  void onInit() {
    sendEmailVerification();
    setTimerForAutoRedirect();
    super.onInit();
  }

  sendEmailVerification() async {
    try {
      await AuthenticationRepository.instance.sendEmailVerification();
      CLoaders.successSnackBar(
          title: "Email sent",
          message: "Please check your inbox & verify email");
    } catch (e) {
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

  setTimerForAutoRedirect() async {
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user?.emailVerified ?? false) {
        timer.cancel();
        Get.off(() => SuccessScreen1(
            image: CImages.otp_success,
            title: "Your account created successfully!",
            subtitle: "Congratulations!",
            onPressed: () =>
                AuthenticationRepository.instance.screenRedirect()
            )
        );
      }
    });
  }

  checkEmailVerificationStatus() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if(currentUser != null && currentUser.emailVerified){
      Get.off(() => SuccessScreen1(
          image: CImages.otp_success,
          title: "Your account created successfully!",
          subtitle: "Welcome to your ultimate clinic manager.\nYour account is created.",
          onPressed: () =>
              AuthenticationRepository.instance.screenRedirect()
          )
      );
    }
  }

}
