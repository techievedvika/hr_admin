import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/shared_preferences/shared_preferences.dart';
import 'package:online17000ft_new/splash/splash_screen.dart';
import 'package:online17000ft_new/theme/theme_controller.dart';
import 'homepage/home_page.dart';
import 'login/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashWrapper(),
    );
  }
}

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    // Show splash screen for 2-3 seconds
    await Future.delayed(const Duration(seconds: 2));

    // Check login status
    bool isLoggedIn = await UserSession.isUserLoggedIn();

    // Navigate accordingly
    if (isLoggedIn) {
      Get.off(() => const HomePage());
    } else {
      Get.off(() => LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen(); // your splash screen widget
  }
}
