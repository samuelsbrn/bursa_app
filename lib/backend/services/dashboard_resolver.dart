import 'package:flutter/material.dart';
import 'package:bursa_app/backend/models/app_user.dart';
import 'package:bursa_app/frontend/screens/farmer/farmer_dashboard.dart';
import 'package:bursa_app/frontend/screens/industri/industri_dashboard.dart';
import 'package:bursa_app/frontend/screens/mitra/mitra_dashboard.dart';

Widget dashboardForRole(AppRole role, {int initialIndex = 0}) {
  switch (role) {
    case AppRole.farmer:
      return FarmerDashboard(initialIndex: initialIndex);
    case AppRole.mitra:
      return MitraDashboard(initialIndex: initialIndex);
    case AppRole.industri:
      return IndustriDashboard(initialIndex: initialIndex);
  }
}
