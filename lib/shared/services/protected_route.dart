import 'package:flutter/material.dart';
import 'firebase_user_http_service.dart';

class ProtectedRoute extends StatelessWidget {
  final Widget child;
  final String redirectRoute;

  const ProtectedRoute({
    super.key,
    required this.child,
    this.redirectRoute = '/login',
  });

  @override
  Widget build(BuildContext context) {
    if (FirebaseUserHttpService().isLoggedIn) {
      return child;
    } else {
      // Redirect to login page after the widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, redirectRoute);
      });
      
      // Show loading indicator while redirecting
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
  }
}