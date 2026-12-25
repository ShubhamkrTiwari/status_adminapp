import 'package:flutter/material.dart';
import 'controllers/admin_controller.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const StatusAdminApp());
}

class StatusAdminApp extends StatefulWidget {
  const StatusAdminApp({super.key});

  @override
  State<StatusAdminApp> createState() => _StatusAdminAppState();
}

class _StatusAdminAppState extends State<StatusAdminApp> {
  final AdminController _adminController = AdminController();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _adminController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Caratone Admin Control Panel',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _adminController.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: LoginScreen(controller: _adminController),
        );
      },
    );
  }
}
