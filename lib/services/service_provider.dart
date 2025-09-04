import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:user_repository/user_repository.dart';
import 'package:post_repository/post_repository.dart';
import 'auth_service.dart';

class ServiceProvider extends StatelessWidget {
  final Widget child;
  const ServiceProvider({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserRepo>(create: (_) => FirebaseUserRepository()),
        Provider<PostRepo>(create: (_) => FirebasePostRepository()),
        ProxyProvider<UserRepo, AuthService>(
          update: (_, userRepo, __) => AuthService(userRepository: userRepo),
        ),
      ],
      child: child,
    );
  }
}
