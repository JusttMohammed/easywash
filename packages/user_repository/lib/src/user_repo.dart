import 'models/my_user.dart';

abstract class UserRepo {
  Future<void> createUser({
    required String userId,
    required String email,
    required String name,
    required String phone,
    String? selectedCity,
    String? googleMapsLink,
    double? latitude,
    double? longitude,
  });

  Future<MyUser> getUser(String userId);

  Future<void> updateUser(MyUser user);

  Future<void> deleteUser(String userId);

  Stream<MyUser?> getUserStream(String userId);
}
