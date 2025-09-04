import '../entities/my_user_entity.dart';

class MyUser {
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

  const MyUser({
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

  static final empty = MyUser(
    id: '',
    email: '',
    name: '',
    phone: '',
    createdAt: DateTime.now(),
  );

  bool get isEmpty => this == MyUser.empty;
  bool get isNotEmpty => this != MyUser.empty;

  MyUser copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? profileImage,
    DateTime? createdAt,
    String? selectedCity,
    String? googleMapsLink,
    double? latitude,
    double? longitude,
    String? address,
  }) {
    return MyUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      selectedCity: selectedCity ?? this.selectedCity,
      googleMapsLink: googleMapsLink ?? this.googleMapsLink,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyUser && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MyUser(id: $id, email: $email, name: $name, phone: $phone)';
  }

  MyUserEntity toEntity() {
    return MyUserEntity(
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

  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      id: entity.id,
      email: entity.email,
      name: entity.name,
      phone: entity.phone,
      profileImage: entity.profileImage,
      createdAt: entity.createdAt,
      selectedCity: entity.selectedCity,
      googleMapsLink: entity.googleMapsLink,
      latitude: entity.latitude,
      longitude: entity.longitude,
      address: entity.address,
    );
  }
}
