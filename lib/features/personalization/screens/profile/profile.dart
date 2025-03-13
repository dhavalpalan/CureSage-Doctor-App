import 'package:curesage_doctor/features/personalization/screens/profile/widgets/change_age.dart';
import 'package:curesage_doctor/features/personalization/screens/profile/widgets/change_gender.dart';
import 'package:curesage_doctor/features/personalization/screens/profile/widgets/change_name.dart';
import 'package:curesage_doctor/features/personalization/screens/profile/widgets/change_phone_number.dart';
import 'package:curesage_doctor/features/personalization/screens/profile/widgets/profile_menu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../common/widgets/headings/section_heading.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/formatters/formatter.dart';
import '../../controller/user_controller.dart';

class ProfileScreen extends StatelessWidget implements PreferredSizeWidget{
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());
    return Scaffold(
      appBar: CAppBar(
        title: Text("Profile"),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          ClipOval(
                            child: Image.asset(
                              CImages.user, // Path to your image
                              width: 110,  // Diameter of the image
                              height: 110, // Diameter of the image
                              fit: BoxFit.cover, // Ensures the image is cropped correctly
                            ),
                          ),


                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    // const Divider(),
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Profile Information', showActionButton: false),
                    const SizedBox(height: 16),


                    ProfileMenu(title: 'Name', value: controller.user.value.fullName, onPressed: ()=> Get.to(()=> const ChangeName()),),
                    ProfileMenu(title: 'Username', value: controller.user.value.username, onPressed: (){Clipboard.setData(ClipboardData(text:controller.user.value.username));}, icon: Iconsax.copy),
                    ProfileMenu(title: 'Role', value: controller.user.value.role, onPressed: (){Clipboard.setData(ClipboardData(text:controller.user.value.role));}, icon: Iconsax.copy),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Personal Information', showActionButton: false),
                    const SizedBox(height: 16),
                    ProfileMenu(title: 'E-mail', value: controller.user.value.email, onPressed: (){Clipboard.setData(ClipboardData(text:controller.user.value.email));},icon: Iconsax.copy),
                    ProfileMenu(title: 'Phone number', value: CFormatter.formatPhoneNumber(controller.user.value.phoneNumber), onPressed:()=> Get.to(()=> const ChangePhoneNumber()),),
                    ProfileMenu(title: 'Age', value: controller.user.value.age, onPressed: ()=> Get.to(()=> const ChangeAge()),),
                    ProfileMenu(title: 'Gender', value: controller.user.value.gender??'', onPressed: ()=> Get.to(()=> const ChangeGender()),),
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Close Account Button
                        TextButton(
                          onPressed: () => controller.deleteAccountWarningPopup(),
                          child: const Text(
                            "Close Account",
                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800),
                          ),
                        ),
                        // Logout Button
                        TextButton(
                          onPressed: () => AuthenticationRepository.instance.logout(),
                          child: const Text(
                            "Logout",
                            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
      ),
    ]),
    ));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}