import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/formatters/formatter.dart';

class UserModel {
  final String id;
  String firstname;
  String lastname;
  final String username;
  final String email;
  String phoneNumber;
  String profilePicture;
  String age;
  String? gender;
  String role;

  UserModel({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.profilePicture,
    required this.age,
    required this.gender,
    required this.role
  });

  String get fullName => '$firstname $lastname';

  String get formattedPhoneNumber => CFormatter.formatPhoneNumber(phoneNumber);

  static List<String> nameParts(fullName) => fullName.split(" ");

  static String generateUsername(fullName) {
    List<String> nameParts = fullName.split(" ");
    String firstname = nameParts[0].toLowerCase();
    String lastname = nameParts.length > 1 ? nameParts[1].toLowerCase() : "";

    String camelCaseUsername = "$firstname$lastname";
    String usernameWithPrefix = "cs_$camelCaseUsername";
    return usernameWithPrefix;
  }

  static UserModel empty() =>
      UserModel(id: '',
          firstname: '',
          lastname: '',
          username: '',
          email: '',
          phoneNumber: '',
          profilePicture: '',
          age: '',
          gender: '',
          role: ''
      );




  Map<String, dynamic> toJson() {
    return {
      'FirstName': firstname,
      'LastName': lastname,
      'Username': username,
      'Email': email,
      'PhoneNumber': phoneNumber,
      'ProfilePicture': profilePicture,
      'Age': age,
      'Gender': gender,
      'Role': role,
    };
  }

  factory UserModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> document){
    if (document.data() != null) {
      final data = document.data();
      return UserModel(id: document.id,
          firstname: data?['FirstName']??'',
          lastname: data?['LastName']??'',
          username: data?['Username']??'',
          email: data?['Email']??'',
          phoneNumber: data?['PhoneNumber']??'Not Specified',
          profilePicture: data?['ProfilePicture']??'',
          age: data?['Age']??'Not Specified',
          gender: data?['Gender']??'Not Specified',
          role: data?['Role']??'Not Specified'
      );
    }
    else {
      throw Exception('Document data is null');
    }
  }
  @override
  String toString() {
    return 'UserModel(firstName: $firstname, lastName: $lastname, email: $email, phoneNumber: $phoneNumber, gender: $gender, age: $age, role: $role, profilePicture: $profilePicture)';
  }
}