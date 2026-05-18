import 'dart:convert';

import 'package:biznary/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

class AuthController extends GetxController {

  // =========================
  // CONFIG
  // =========================

  // emulator android
  // final String baseUrl = "http://10.0.2.2:5000/api/auth";
  final String baseUrl = "http://127.0.0.1:5000/api/auth";

  // kalau real device pakai:
  // final String baseUrl = "http://192.168.1.xxx:5000/api/auth";

  final box = GetStorage();

  // =========================
  // FORM CONTROLLER
  // =========================

  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // =========================
  // STATE
  // =========================

  var authStep = 0.obs;

  var isPasswordVisible = false.obs;
  var isLoading = false.obs;
  var isPasswordHidden = true.obs;
  var isTermsAccepted = false.obs;

  @override
  void onInit() {
    super.onInit();
    runSplashScreen();
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();

    loginEmailController.dispose();
    loginPasswordController.dispose();

    super.onClose();
  }

  // =========================
  // NAVIGATION
  // =========================

  void runSplashScreen() async {
    await Future.delayed(const Duration(seconds: 3));
    authStep.value = 1;
  }

  void goToRegister() {
    authStep.value = 2;
  }

  void goToLogin() {
    authStep.value = 1;
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // =========================
  // REGISTER
  // =========================

  Future<void> registerProcess() async {

    if (!isTermsAccepted.value) {
      Get.snackbar(
        "Peringatan",
        "Anda harus menyetujui Terms & Conditions",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "username": usernameController.text,
          "email": emailController.text,
          "password": passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {

        Get.snackbar(
          "Sukses",
          data["message"],
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        usernameController.clear();
        emailController.clear();
        passwordController.clear();

        authStep.value = 1;

      } else {

        Get.snackbar(
          "Error",
          data["message"],
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }

  // =========================
  // LOGIN
  // =========================

  Future<void> loginProcess() async {

    isLoading.value = true;

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "email": loginEmailController.text,
          "password": loginPasswordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {

        // simpan token JWT
        await box.write("token", data["token"]);

        // simpan username
        await box.write("username", data["username"]);

        Get.snackbar(
          "Sukses",
          data["message"],
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Get.offAllNamed(Routes.DASHBOARD);

      } else {

        Get.snackbar(
          "Error",
          data["message"],
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }

    } catch (e) {

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    isLoading.value = false;
  }
}