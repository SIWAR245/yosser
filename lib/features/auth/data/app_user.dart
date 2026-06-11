import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.region,
    required this.city,
  });

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String region;
  final String city;

  String get fullName => '$firstName $lastName';

  Map<String, Object?> toCreateMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'name': fullName, // Keeping 'name' for backward compatibility in some UI parts
      'email': email,
      'phone': phone,
      'role': role,
      'region': region,
      'city': city,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
