import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:online17000ft_new/components/app_version.dart';
import 'dart:io';
import '../api_helper/api.dart';
import '../components/snackbar.dart';
import '../homepage/home_page.dart';
import '../shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  var isLoading = false.obs;
  var passwordVisible = true.obs;

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  void togglePassword() {
    passwordVisible.value = !passwordVisible.value;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) {
      customSnackbarPremium("Error", "Please fill all fields", "error");
      return;
    }

    isLoading.value = true;

    try {
      final response = await ApiHelper.login({
        "username": usernameController.text,
        "password": passwordController.text,
        'version' : AppVersion.getCurrentVersion()
      });

      if (response["status"] == 1) {
        customSnackbarPremium(
          "Success",
          response["message"] ?? "Login successful",
          "success",
        );

        await UserSession.setUserLoggedIn(true);
        await UserSession.setUserData(response["user"]);



        Get.offAll(() => HomePage());
      } else {
        customSnackbarPremium("Error", response["message"] ?? "Login failed", "error");
      }
    } on SocketException {
      customSnackbarPremium("Error", "No internet connection", "error");
    } catch (e) {
      customSnackbarPremium("Error", "Something went wrong", "error");
      print(e);
    } finally {
      isLoading.value = false;
    }
  }
}
