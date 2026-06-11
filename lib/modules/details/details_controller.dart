import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../data/models/vehicle_model.dart';

class DetailsController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = "".obs;

  var vehicle = Rxn<VehicleModel>();

  @override
  void onInit() {
    super.onInit();
    final VehicleModel data = Get.arguments;
      vehicle.value = data;
  }

  Future<bool> deleteVehicle(int id) async {
    try {
      isLoading.value = true;

      final response = await http.delete(
        Uri.parse("http://sunilvishwakarma.co.in/vehicle-api/api/vehicles/$id"),
      );

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200) {
        Get.back(result: true);
        Get.snackbar("Success", decoded["message"] ?? "Deleted successfully");
        return true;
      } else {
        Get.snackbar("Error", decoded["message"] ?? "Delete failed");
        return false;
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}