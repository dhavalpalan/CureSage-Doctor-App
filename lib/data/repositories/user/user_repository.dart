import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../features/personalization/models/user_model.dart';
import '../../../utils/exceptions/firebase_auth_exceptions.dart';
import '../../../utils/exceptions/firebase_exceptions.dart';
import '../authentication/authentication_repository.dart';

class UserRepository extends GetxController{
  static UserRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final List<String> approvedDoctorPhoneNumbers = [
    "9662394076",
    "9426972100",
    "9925312100"
  ];

  Future<bool> isApprovedDoctor(String phoneNumber) async {
    return approvedDoctorPhoneNumbers.contains(phoneNumber);
  }

  Future<void> saveUserRecord(UserModel user) async{
    try {
      String collectionName = user.role == "Doctor" ? "Doctors" : "Staff";
      await _db.collection(collectionName).doc(user.id).set(user.toJson());
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<UserModel> fetchUserDetails() async{
    try {
      final authUser = AuthenticationRepository.instance.authUser;

      if (authUser == null) {

        return UserModel.empty();
      }

      // Try fetching user details from both 'Doctors' and 'Staff' collections
      DocumentSnapshot<Map<String, dynamic>>? docSnapshot;

      // Try fetching from 'Doctors' collection
      var doctorSnapshot = await _db.collection("Doctors").doc(AuthenticationRepository.instance.authUser?.uid).get();
      if (doctorSnapshot.exists) {
        docSnapshot = doctorSnapshot;
        if (kDebugMode) {
          print("User available in$authUser");
          print("User found in 'Doctors': ${docSnapshot.data()}");
          print("Full name = ${doctorSnapshot.data()?.values}");
        }

      } else {
        // Try fetching from 'Staff' collection
        var staffSnapshot = await _db.collection("Staff").doc(authUser.uid).get();
        if (staffSnapshot.exists) {
          docSnapshot = staffSnapshot;
          if (kDebugMode) print("User found in 'Staff': ${docSnapshot.data()}");
        }
      }

      // Ensure a valid return
      if (docSnapshot != null && docSnapshot.exists) {
        return UserModel.fromSnapshot(docSnapshot);
      } else {
        if (kDebugMode) print("User not found in either collection.");
        return UserModel.empty();
      }
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> updateUserDetails(UserModel updateUser) async {
    try {
      final authUser = AuthenticationRepository.instance.authUser;
      if (authUser == null) throw "User not authenticated.";

      // Determine collection based on role
      String collectionName;
      if (updateUser.role == "Doctor") {
        collectionName = "Doctors";
      } else if (updateUser.role == "Staff") {
        collectionName = "Staff";
      } else {
        throw "Invalid role. Cannot update user details.";
      }

      await _db.collection(collectionName).doc(updateUser.id).update(updateUser.toJson());
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> updateSingleField(Map<String, dynamic> json) async {
    try {
      final authUser = AuthenticationRepository.instance.authUser;
      if (authUser == null) throw "User not authenticated.";

      // Fetch user's role from the existing stored data
      DocumentSnapshot<Map<String, dynamic>>? docSnapshot;
      String collectionName = "";

      // Check 'Doctors' collection first
      var doctorSnapshot = await _db.collection("Doctors").doc(authUser.uid).get();
      if (doctorSnapshot.exists) {
        docSnapshot = doctorSnapshot;
        collectionName = "Doctors";
      } else {
        // Check 'Staff' collection
        var staffSnapshot = await _db.collection("Staff").doc(authUser.uid).get();
        if (staffSnapshot.exists) {
          docSnapshot = staffSnapshot;
          collectionName = "Staff";
        }
      }

      // Ensure the document exists before updating
      if (docSnapshot != null && docSnapshot.exists) {
        await _db.collection(collectionName).doc(authUser.uid).update(json);
        print("Successfully updated ${json.keys.first} in $collectionName");
      } else {
        throw "User record not found in Doctors or Staff.";
      }
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> removeUserRecord(String userId) async{
    try {
      DocumentSnapshot<Map<String, dynamic>>? docSnapshot;

      // Check 'Doctors' collection
      var doctorSnapshot = await _db.collection("Doctors").doc(userId).get();
      if (doctorSnapshot.exists) {
        docSnapshot = doctorSnapshot;
      } else {
        // Check 'Staff' collection
        var staffSnapshot = await _db.collection("Staff").doc(userId).get();
        if (staffSnapshot.exists) {
          docSnapshot = staffSnapshot;
        }
      }

      if (docSnapshot != null && docSnapshot.exists) {
        String collectionName = docSnapshot.reference.parent.id;
        await _db.collection(collectionName).doc(userId).delete();
        if (kDebugMode) {
          print("User deleted from $collectionName collection.");
        }
      } else {
        if (kDebugMode) {
          print("User not found in either collection.");
        }
        throw "User record not found.";
      }
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

}