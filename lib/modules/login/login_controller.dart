import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/api_service.dart';
import '../../core/services/pref_service.dart';
import '../../data/models/login_response.dart';
import '../../routes/app_routes.dart';


class LoginController extends GetxController {

  TextEditingController emailController =
  TextEditingController();

  TextEditingController passwordController =
  TextEditingController();

  RxBool isLoading = false.obs;

  // COMMON SNACKBAR
  void showSnackBar({
    required String title,
    required String message,
    Color bgColor = Colors.red,
  }) {

    Get.snackbar(
      title,
      message,

      snackPosition: SnackPosition.BOTTOM,

      backgroundColor: bgColor,
      colorText: Colors.white,

      margin: EdgeInsets.all(12),
      borderRadius: 12,

      duration: Duration(seconds: 2),

      icon: Icon(
        Icons.error,
        color: Colors.white,
      ),
    );
  }

  // INTERNET CHECK
  Future<bool> checkInternet() async {

    var connectivityResult =
    await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {

      showSnackBar(
        title: "No Internet",
        message:
        "Please check your internet connection",
      );

      return false;
    }

    return true;
  }

  // LOGIN API
  void login() async {

    FocusManager.instance.primaryFocus?.unfocus();

    // INTERNET CHECK
    bool hasInternet = await checkInternet();

    if (!hasInternet) return;

    // EMAIL VALIDATION
    if (emailController.text.trim().isEmpty) {

      showSnackBar(
        title: "Error",
        message: "Enter email",
      );

      return;
    }

    // PASSWORD VALIDATION
    if (passwordController.text.trim().isEmpty) {

      showSnackBar(
        title: "Error",
        message: "Enter password",
      );

      return;
    }

    isLoading.value = true;

    var result = await ApiService.login(
      email: emailController.text.trim(),
      password:
      passwordController.text.trim(),
    );

    isLoading.value = false;

    if (result["success"] == true) {

      LoginResponse response =
      result["data"];

      await PrefService.saveUserData(
        token: response.data?.token ?? "",
        name: response.data?.name ?? "",
        email: response.data?.email ?? "",
        id: response.data?.id ?? 0,
      );

      showSnackBar(
        title: "Success",
        message:
        response.message ?? "Login Success",
        bgColor: Colors.green,
      );

      Get.offAllNamed(Routes.dashboard);

    } else {

      showSnackBar(
        title: "Failed",
        message: result["message"],
      );
    }
  }
}