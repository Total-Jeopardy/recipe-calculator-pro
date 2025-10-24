import 'package:flutter/material.dart';
import 'package:my_first_app/presentation/views/screens/login_view.dart';

class AppRoutes {
  static const String home = '/';
  static const String authScreen = '/authScreen';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const LoginView());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
