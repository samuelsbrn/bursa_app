import 'package:flutter/material.dart';
import 'package:bursa_app/frontend/widgets/hero_section.dart';
import 'package:bursa_app/frontend/widgets/stats_section.dart';
import 'package:bursa_app/frontend/widgets/ecosystem_section.dart';
import 'package:bursa_app/frontend/widgets/why_bursa_section.dart';
import 'package:bursa_app/frontend/widgets/how_it_works_section.dart';
import 'package:bursa_app/frontend/widgets/cta_section.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: const [
              HeroSection(),
              StatsSection(),
              EcosystemSection(),
              WhyBursaSection(),
              HowItWorksSection(),
              CtaSection(),
            ],
          ),
        ),
      ),
    );
  }
}
