import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:intl/intl.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/services/pref_service.dart';

class AddVehicleController extends GetxController {

  final rcController = TextEditingController();
  final ownerController = TextEditingController();
  final sectorsController = TextEditingController();
  final mobileController = TextEditingController();
  final pointsController = TextEditingController();
  final amountController = TextEditingController();

  var vehicleType = "Bike".obs;
  var passType = "".obs;

  var isLoading = false.obs;
  var createdDate = "".obs;
  var passStartDate = "".obs;
  var passEndDate = "".obs;

  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var address = "".obs;

  List<String> get passTypeList {
    return ["Monthly", "Yearly"];
  }


  //List<String> get passTypeList {
  //  if (vehicleType.value == "Bike") {
   //   return ["Monthly Pass (₹600)", "Yearly Pass (₹7000)"];
  //  } else {
  //    return ["Monthly Pass (₹1200)", "Yearly Pass (₹14000)"];
  //  }
  //}
  StreamSubscription? connectivitySubscription;

 // final String apiUrl = "http://sunilvishwakarma.co.in/vehicle-api/api/create_vehicle";
  final String apiUrl = "http://sunilvishwakarma.co.in/vehicle-api/api/user/create_vehicle";

  void updateVehicleType(String val) {
    vehicleType.value = val;
    passType.value = passTypeList.first;
  }
  void setTodayDate() {
    createdDate.value = DateFormat("yyyy-MM-dd").format(DateTime.now());
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      address.value = "";

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        address.value = "Location services disabled";
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          address.value = "Permission denied";
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        address.value = "Permission permanently denied";
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      latitude.value = position.latitude;
      longitude.value = position.longitude;

      List<Placemark> placemarks =
      await placemarkFromCoordinates(
          position.latitude, position.longitude);

      Placemark place = placemarks.first;

      address.value =
      "${place.street}, ${place.subLocality}, ${place.locality}, "
          "${place.administrativeArea}, ${place.country}, ${place.postalCode}";
    } catch (e) {
      address.value = "Error fetching location";
    } finally {
      isLoading.value = false;
    }
  }
  Future<bool> hasInternet() async {
    return await InternetConnectionChecker().hasConnection;
  }
  Future<void> saveVehicle() async {
    bool internet = await hasInternet();

    if (!internet) {
      _showErrorDialog(
        "No Internet Connection",
        "Please check your internet and try again.",
      );
      return;
    }

    /// Validation
    if (rcController.text.trim().isEmpty) {
      Get.snackbar("Error", "Vehicle number is required");
      return;
    }

    if (ownerController.text.trim().isEmpty) {
      Get.snackbar("Error", "Owner name is required");
      return;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(
      mobileController.text.trim(),
    )) {
      Get.snackbar("Error", "Enter valid 10-digit mobile number");
      return;
    }

    try {
      isLoading.value = true;

      /// Date Convert
      final startDate = DateFormat(
        "dd/MM/yyyy",
      ).parse(passStartDate.value);

      final endDate = DateFormat(
        "dd/MM/yyyy",
      ).parse(passEndDate.value);

      /// Final API Request Body
      final Map<String, dynamic> requestBody = {
        "vehicle_number": rcController.text.trim(),
        "owner_name": ownerController.text.trim(),
        "mobile_number": mobileController.text.trim(),
        "vehicle_type": vehicleType.value.toLowerCase(),
        "pass_type": passType.value.toLowerCase(),
        "amount": int.tryParse(
          amountController.text.trim(),
        ) ??
            0,

        "pass_create_date":
        DateFormat("yyyy-MM-dd").format(
          DateTime.now(),
        ),

        "pass_valid_from":
        DateFormat("yyyy-MM-dd").format(startDate),

        "pass_valid_to":
        DateFormat("yyyy-MM-dd").format(endDate),

        "latitude": latitude.value,
        "longitude": longitude.value,
        "address": address.value,

        "sectors": sectorsController.text.trim(),
        "points": pointsController.text.trim(),
      };

      debugPrint(
        "========== REQUEST BODY ==========",
      );

      debugPrint(jsonEncode(requestBody));

      /// Token
      String token = await PrefService.getToken();

      debugPrint("TOKEN => $token");

      /// API CALL
      final response = await http
          .post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(requestBody),
      )
          .timeout(
        const Duration(seconds: 15),
      );

      debugPrint(
        "========== RESPONSE ==========",
      );

      debugPrint(response.body);

      final Map<String, dynamic> decoded =
      jsonDecode(response.body);

      /// SUCCESS
      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        Get.back(result: true);

        Get.snackbar(
          "Success",
          decoded["message"]?.toString() ??
              "Vehicle created successfully",
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      /// ERROR
      else {
        Get.snackbar(
          "Error",
          decoded["message"]?.toString() ??
              "Something went wrong",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }

    /// EXCEPTION
    catch (e) {

      debugPrint(
        "========== EXCEPTION ==========",
      );

      debugPrint(e.toString());

      if (e.toString().contains("SocketException")) {

        Get.snackbar(
          "Error",
          "No Internet Connection",
        );

      } else if (e.toString().contains(
        "TimeoutException",
      )) {

        Get.snackbar(
          "Error",
          "Request Timeout",
        );

      } else {

        Get.snackbar(
          "Error",
          e.toString(),
        );
      }
    }

    finally {
      isLoading.value = false;
    }
  }
  void _showErrorDialog(String title, String message) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text("OK"),
          )
        ],
      ),
    );
  }
  String formatToApiDate(String inputDate) {
    try {
      final parsed = DateFormat("d/M/yyyy").parse(inputDate);
      return DateFormat("yyyy-MM-dd").format(parsed);
    } catch (e) {
      return inputDate; // fallback
    }
  }
  @override
  void onInit() {
    super.onInit();
    passType.value = passTypeList.first;
    setTodayDate();
    getCurrentLocation();
    final now = DateTime.now();
    createdDate.value =
    "${now.day}/${now.month}/${now.year}";

  }
  @override
  void onClose() {
    rcController.dispose();
    ownerController.dispose();
    mobileController.dispose();
    sectorsController.dispose();
    super.onClose();
  }
}