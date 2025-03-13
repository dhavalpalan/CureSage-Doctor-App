import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage_doctor/features/main/screens/dashboard/DashboardScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../features/authentication/screens/login/login.dart';
import '../../../features/authentication/screens/onboarding/onboarding.dart';
import '../../../features/authentication/screens/signup/verify_email.dart';
import '../../../utils/exceptions/firebase_auth_exceptions.dart';
import '../../../utils/exceptions/firebase_exceptions.dart';
import '../user/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  final deviceStorage = GetStorage();
  final _auth = FirebaseAuth.instance;
  late String verificationId;
  User? get authUser => _auth.currentUser;
  FirebaseAuth get auth => _auth;
  @override
  void onReady() {
    FlutterNativeSplash.remove();
    screenRedirect();
  }

  screenRedirect() async {
    final user = _auth.currentUser;
    if(user!= null){
      if (user.emailVerified){
        Get.offAll(() => DashboardScreen());
      }
      else{
        Get.offAll(()=> VerifyEmail(email: _auth.currentUser?.email));
      }
    }
    else{
      final prefs = await SharedPreferences.getInstance();
      bool? isFirstTime = prefs.getBool("isFirstTime");

      if (isFirstTime == null || isFirstTime == true) {
        await prefs.setBool("isFirstTime", false);
        Get.offAll(() => const OnBoardingScreen());
      } else {
        Get.offAll(() => const LoginScreen());
      }
    }

  }

  Future<UserCredential> registerWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<UserCredential> loginWithEmailAndPassword(
      String email, String password, String role) async {
    try {
      print("Attempting login for $email as $role...");
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);

      print("User signed in. Fetching Firestore data...");

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection(role == "Doctor" ? "Doctors" : "Staff")
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        print("User document not found in Firestore!");
        throw "No account found for this user type.";
      }

      if (userDoc["Role"] != role) {
        print("User type mismatch! Expected: $role, Found: ${userDoc["Role"]}");
        throw "Unauthorized access! This account is not registered as a $role.";
      }

      print("Login successful!");
      return userCredential;

    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<UserCredential> logInWithGoogle() async {
    try {

      final GoogleSignInAccount? userAccount = await GoogleSignIn().signIn();

      final GoogleSignInAuthentication? googleAuth = await userAccount?.authentication;

      final credentials = GoogleAuthProvider.credential(accessToken: googleAuth?.accessToken, idToken: googleAuth?.idToken);

      return await _auth.signInWithCredential(credentials);

    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<UserCredential>reAunthenticatewithEmailAndPassword(
      String email, String password) async {
    try {
      AuthCredential credential = EmailAuthProvider.credential(email: email, password: password);
      return await _auth.currentUser!.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void> logout() async{
    try {
      await FirebaseAuth.instance.signOut();
      Get.offAll(() => LoginScreen());
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

  Future<void>deleteAccount() async {
    try {
      print("Deleting user record from Firestore...");
      await UserRepository.instance.removeUserRecord(_auth.currentUser!.uid);
      print("Deleting Firebase user...");
      await _auth.currentUser?.delete();
      print("User deleted successfully. Logging out...");
    } on FirebaseAuthException catch (e) {
      throw CFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw CFirebaseException(e.code).message;
    } catch (e) {
      throw "Something went wrong. Please try again later.";
    }
  }

}
