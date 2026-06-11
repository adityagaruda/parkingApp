import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../core/services/pref_service.dart';
import '../../data/models/vehicle_model.dart';

class DashboardController extends GetxController {
  var vehicles = <VehicleModel>[].obs;
  var filteredVehicles = <VehicleModel>[].obs;
  var searchText = "".obs;
  var isLoading = false.obs;
  var errorMessage = "".obs;
  //final String apiUrl = "http://sunilvishwakarma.co.in/vehicle-api/api/vehicles";
  final String apiUrl = "http://sunilvishwakarma.co.in/vehicle-api/api/user/vehicles";
  final box = GetStorage();
  final String storageKey = "vehicles_cache";

  StreamSubscription? connectivitySubscription;
  Timer? _timer;
  var expiryVehicles = <VehicleModel>[].obs;
  var expiryCount = 0.obs;


  @override
  void onInit() {
    super.onInit();

    loadFromLocal();

    fetchVehicles();

    loadExpiryVehicles();

    connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
          if (result != ConnectivityResult.none) {
            fetchVehicles(); // auto refresh
            loadExpiryVehicles();
          }
        });
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      loadExpiryVehicles();
    });
  }


  Future<void> loadExpiryVehicles() async {
    try {
      isLoading.value = true;
      String token = await PrefService.getToken();
      final response = await http.get(
        Uri.parse("http://sunilvishwakarma.co.in/vehicle-api/api/pass_expiry_vehicles_today"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final newList = (jsonData["data"] as List)
            .map((e) => VehicleModel.fromJson(e))
            .toList();
        final oldIds = expiryVehicles.map((e) => e.id).toSet();
        final newItems =
        newList.where((e) => !oldIds.contains(e.id)).toList();

        if (newItems.isNotEmpty) {
          Get.snackbar(
            "New Expiry Vehicles",
            "${newItems.length} new vehicles added",
            snackPosition: SnackPosition.TOP,
          );
        }

        expiryVehicles.value = newList;
        expiryCount.value = newList.length;

        saveOffline(newList);
      } else {
        loadOffline();
      }
    } catch (e) {
      loadOffline();
    } finally {
      isLoading.value = false;
    }
  }

  void saveOffline(List<VehicleModel> list) {
    final box = GetStorage();
    box.write("expiryVehicles", list.map((e) => e.toJson()).toList());
  }

  void loadOffline() {
    final box = GetStorage();
    final data = box.read("expiryVehicles");

    if (data != null) {
      expiryVehicles.value =
          (data as List).map((e) => VehicleModel.fromJson(e)).toList();
      expiryCount.value = expiryVehicles.length;
    }
  }
  @override
  void onClose() {
    connectivitySubscription?.cancel();
    _timer?.cancel();
    super.onClose();
  }

  void loadFromLocal() {
    final data = box.read(storageKey);

    if (data != null) {
      List list = data;
      vehicles.value = list.map((e) => VehicleModel.fromJson(e)).toList();
      filteredVehicles.value = vehicles.toList();
    }
  }
  void saveToLocal(List data) {
    box.write(storageKey, data);
  }
  Future<void> fetchVehicles() async {
    var connectivity = await Connectivity().checkConnectivity();

    if (connectivity == ConnectivityResult.none) {
      errorMessage.value = "Showing offline data";
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = "";
      String token = await PrefService.getToken();
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ).timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        if (decoded["data"] != null) {
          List list = decoded["data"];

          saveToLocal(list);
          vehicles.value = list.map((e) => VehicleModel.fromJson(e)).toList();

          filteredVehicles.value = vehicles.toList();
        } else {
          errorMessage.value = "No data found";
        }
      } else if (response.statusCode == 401) {
        errorMessage.value = "Unauthorized access";
      } else if (response.statusCode == 500) {
        errorMessage.value = "Server error";
      } else {
        errorMessage.value =
        "Something went wrong (${response.statusCode})";
      }
    } on Exception catch (e) {
      errorMessage.value = "Offline mode";
    } finally {
      isLoading.value = false;
    }
  }
  void searchVehicle(String value) {
    final query = value.trim().toLowerCase().replaceAll(" ", "");
    searchText.value = value;

    if (query.isEmpty) {
      filteredVehicles.value = vehicles.toList();
      return;
    }

    filteredVehicles.value = vehicles.where((item) {
      final rcRaw = item.rc.toLowerCase();
      final rcClean = rcRaw.replaceAll(" ", "");
      final rcAlphaNum =
      rcClean.replaceAll(RegExp(r'[^a-z0-9]'), '');

      final owner = item.owner.toLowerCase();
      final mobile = item.mobile.toLowerCase();
      final points = (item.points ?? "").toLowerCase().replaceAll(" ", "");

      return rcClean.contains(query) ||
          rcAlphaNum.contains(query) ||
          owner.contains(query) ||
          mobile.contains(query) ||
          points.contains(query);
    }).toList();
  }
}