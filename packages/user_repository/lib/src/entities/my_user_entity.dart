import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/my_user.dart';

class MyUserEntity {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String profileImage;
  final DateTime createdAt;
  final String? selectedCity;
  final String? googleMapsLink;
  final double? latitude;
  final double? longitude;
  final String? address;

  const MyUserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    this.profileImage = '',
    required this.createdAt,
    this.selectedCity,
    this.googleMapsLink,
    this.latitude,
    this.longitude,
    this.address,
  });

  Map<String, Object?> toDocument() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'profileImage': profileImage,
      'createdAt': Timestamp.fromDate(createdAt),
      'selectedCity': selectedCity,
      'googleMapsLink': googleMapsLink,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  static MyUserEntity fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MyUserEntity(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      profileImage: data['profileImage'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      selectedCity: data['selectedCity'],
      googleMapsLink: data['googleMapsLink'],
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      address: data['address'],
    );
  }

  MyUser toModel() {
    return MyUser(
      id: id,
      email: email,
      name: name,
      phone: phone,
      profileImage: profileImage,
      createdAt: createdAt,
      selectedCity: selectedCity,
      googleMapsLink: googleMapsLink,
      latitude: latitude,
      longitude: longitude,
      address: address,
    );
  }

  static MyUserEntity fromModel(MyUser user) {
    return MyUserEntity(
      id: user.id,
      email: user.email,
      name: user.name,
      phone: user.phone,
      profileImage: user.profileImage,
      createdAt: user.createdAt,
      selectedCity: user.selectedCity,
      googleMapsLink: user.googleMapsLink,
      latitude: user.latitude,
      longitude: user.longitude,
      address: user.address,
    );
  }
}
