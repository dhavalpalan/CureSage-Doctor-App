import 'package:curesage_doctor/data/repositories/user/user_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../features/personalization/controller/user_controller.dart';
import '../../../features/personalization/screens/profile/profile.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/http/network_manager.dart';
import '../../../utils/loaders/loaders.dart';
import '../../../utils/popups/full_screen_loader.dart';

class UpdateAgeController extends GetxController{
  static UpdateAgeController get instance => Get.find();

  final age = TextEditingController();
  final userController = UserController.instance;
  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> updateAgeFormKey = GlobalKey<FormState>();


  @override
  void onInit() {
    initializeNames();
    super.onInit();
  }

  Future<void> initializeNames() async{
    age.text = userController.user.value.age;
  }

  void updateAge() async{

    try {
      CFullScreenLoader.openLoadingDialog(
          "We are updating your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!updateAgeFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      Map<String, dynamic>name = {"Age": age.text.trim()};
      await userRepository.updateSingleField(name);

      userController.user.value.age = age.text.trim();

      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: "Congratulations", message: "Your age has been updated.");

      Get.off(()=> const ProfileScreen());

    }
    catch (e) {
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

}
