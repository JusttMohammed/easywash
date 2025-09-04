import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_repo.dart';
import 'models/my_user.dart';
import 'entities/my_user_entity.dart';

class FirebaseUserRepository implements UserRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersCollection => _firestore.collection('users');

  @override
  Future<void> createUser({
    required String userId,
    required String email,
    required String name,
    required String phone,
    String? selectedCity,
    String? googleMapsLink,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final user = MyUser(
        id: userId,
        email: email,
        name: name,
        phone: phone,
        createdAt: DateTime.now(),
        selectedCity: selectedCity,
        googleMapsLink: googleMapsLink,
        latitude: latitude,
        longitude: longitude,
      );

      final userEntity = user.toEntity();
      await _usersCollection.doc(userId).set(userEntity.toDocument());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  @override
  Future<MyUser> getUser(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();

      if (!doc.exists) {
        throw Exception('User not found');
      }

      return MyUserEntity.fromDocument(doc).toModel();
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  @override
  Future<void> updateUser(MyUser user) async {
    try {
      final userEntity = user.toEntity();
      await _usersCollection.doc(user.id).update(userEntity.toDocument());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await _usersCollection.doc(userId).delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  @override
  Stream<MyUser?> getUserStream(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return MyUserEntity.fromDocument(doc).toModel();
    });
  }
}
