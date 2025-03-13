import 'package:curesage_doctor/data/repositories/user/user_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../features/personalization/controller/user_controller.dart';
import '../../../features/personalization/screens/profile/profile.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/http/network_manager.dart';
import '../../../utils/loaders/loaders.dart';
import '../../../utils/popups/full_screen_loader.dart';

class UpdateGenderController extends GetxController{
  static UpdateGenderController get instance => Get.find();

  final gender = ''.obs;
  final userController = UserController.instance;
  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> updateGenderFormKey = GlobalKey<FormState>();


  @override
  void onInit() {
    initializeNames();
    super.onInit();
  }

  Future<void> initializeNames() async{
    gender.value = userController.user.value.gender ?? '';
  }

  void updateGender() async {
    try {
      CFullScreenLoader.openLoadingDialog(
          "We are updating your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!updateGenderFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      // Retrieve the role from the user model
      String? role = userController.user.value.role;
      if (role == null || role.isEmpty) {
        throw "Role is missing. Cannot determine where to update gender.";
      }

      // Determine the correct Firestore collection based on the role
      String collectionPath;
      if (role == "Doctor") {
        collectionPath = "Doctors";
      } else if (role == "Staff") {
        collectionPath = "Staff";
      } else {
        throw "Invalid role: $role. Cannot update gender.";
      }

      Map<String, dynamic> updateData = {"gender": gender.value};
      await userRepository.updateSingleField(updateData);

      // Update the reactive gender value in the user controller
      userController.user.update((user) {
        user?.gender = gender.value;
      });

      CFullScreenLoader.stopLoading();
      CLoaders.successSnackBar(
          title: "Success", message: "Your gender has been updated.");

      Get.off(() => const ProfileScreen());
    } catch (e) {
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Error", message: e.toString());
    }
  }

}