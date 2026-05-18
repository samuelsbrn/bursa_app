import 'package:flutter/material.dart';
import 'package:bursa_app/backend/services/app_crud_service.dart';
import 'package:bursa_app/backend/services/dashboard_resolver.dart';
import 'package:bursa_app/backend/services/profile_realtime_service.dart';
import 'package:bursa_app/backend/services/realtime_data_service.dart';
import 'package:bursa_app/backend/services/session_service.dart';
import 'package:bursa_app/frontend/screens/home_screen.dart';

class AppEntryScreen extends StatefulWidget {
  const AppEntryScreen({super.key});

  @override
  State<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends State<AppEntryScreen> {
  late Future<void> _bootstrap;

  @override
  void initState() {
    super.initState();
    _bootstrap = _initialize();
  }

  Future<void> _initialize() async {
    await SessionService.instance.init();
    await ProfileRealtimeService.instance.init();
    await AppCrudService.instance.init();
    RealtimeDataService.instance.start();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _bootstrap,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = SessionService.instance.user;
        if (user == null) {
          return const HomeScreen();
        }
        return dashboardForRole(user.role);
      },
    );
  }
}
