import 'package:cloud_firestore/cloud_firestore.dart';

class DriverData {
  final String uid;
  final String addedBy;
  final DateTime addedAt;
  final String email;
  final String name;
  final String password;
  final String phone;
  final String plateNo;
  final String status;
  final DateTime updatedAt;

  DriverData({
    required this.uid,
    required this.addedBy,
    required this.addedAt,
    required this.email,
    required this.name,
    required this.password,
    required this.phone,
    required this.plateNo,
    required this.status,
    required this.updatedAt,
  });

  // Convert from Firestore document
  factory DriverData.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DriverData(
      uid: data['uid'] ?? '',
      addedBy: data['added_by'] ?? '',
      addedAt: (data['added_at'] as Timestamp).toDate(),
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      password: data['password'] ?? '',
      phone: data['phone'] ?? '',
      plateNo: data['plate_no'] ?? '',
      status: data['status'] ?? '',
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'added_by': addedBy,
      'added_at': Timestamp.fromDate(addedAt),
      'email': email,
      'name': name,
      'password': password,
      'phone': phone,
      'plate_no': plateNo,
      'status': status,
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }
}