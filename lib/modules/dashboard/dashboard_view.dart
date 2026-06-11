import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/vehicle_model.dart';
import '../../routes/app_routes.dart';
import '../profileView/profile_view.dart';
import 'dashboard_controller.dart';
import 'package:get/get.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardView extends StatelessWidget {
  final controller = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1565C0),

      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  //Icon(Icons.menu, color: Colors.white),
                  Spacer(),
                  Row(
                    children: [
                      Icon(Icons.local_parking,
                          color: Color(0xFFFFC107)),
                      SizedBox(width: 5),
                      Text("PARKING",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Spacer(),

                  IconButton(
                    onPressed: () {
                      Get.to(() => ProfileView());
                    },
                    icon: Icon(
                      Icons.person,
                      color: Colors.white,
                    ),
                  ),

                  Obx(() {
                    final controller = Get.find<DashboardController>();

                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications, color: Colors.white),
                          onPressed: () {
                            controller.loadExpiryVehicles();
                            showExpiryPopup();
                          },
                        ),
                        if (controller.expiryCount.value > 0)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                controller.expiryCount.value.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.all(12),
              child:
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 5)
                  ],
                ),
                child: TextField(
                  onChanged: controller.searchVehicle,
                  showCursor: false,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                      hintText: "Search by vehicle no., name, mobile or points...",
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              )
            ),
            SizedBox(height: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFFF5F7FA),
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child:
                Obx(() {
                  /// 🔄 LOADING
                  if (controller.isLoading.value) {
                    return Center(child: CircularProgressIndicator());
                  }

                  /// ⚠️ MESSAGE (offline / error info)
                  if (controller.errorMessage.isNotEmpty && controller.filteredVehicles.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.errorMessage.value,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: controller.fetchVehicles,
                            child: const Text("Retry"),
                          )
                        ],
                      ),
                    );
                  }

                  /// ❌ NO DATA FROM API
                  if (controller.vehicles.isEmpty) {
                    return Center(
                      child: Text(
                        "No vehicles found 🚫",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    );
                  }

                  /// 🔍 NO SEARCH RESULT
                  if (controller.filteredVehicles.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 50, color: Colors.grey),
                          SizedBox(height: 10),
                          Text(
                            "No matching vehicle found",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: controller.filteredVehicles.length,
                    itemBuilder: (_, index) {
                      var item = controller.filteredVehicles[index];
                      return GestureDetector(
                          onTap: () async {
                            final result = await Get.toNamed("/details", arguments: item);
                            if (result == true) {
                              controller.fetchVehicles();
                            }
                          },
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 5)
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.type.toLowerCase() == "car"
                                    ? Icons.directions_car
                                    : Icons.two_wheeler,
                                size: 40,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 10),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.rc,
                                        style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text("Owner: ${item.owner}",
                                        style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ),

                              Icon(Icons.arrow_forward_ios, size: 16)
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFFFFC107),
          onPressed: () async {
            final result = await Get.toNamed("/addVehicle");
            if (result == true) {
              controller.fetchVehicles();
            }
          },
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }


  void showExpiryPopup() {
    final controller = Get.find<DashboardController>();
    Map<String, List<VehicleModel>> groupedVehicles = {};

    for (var item in controller.expiryVehicles) {
      try {
        DateTime expiryDate = DateTime.parse(item.passValidTo);
        final now = DateTime.now();
        String title;
        if (expiryDate.year == now.year &&
            expiryDate.month == now.month &&
            expiryDate.day == now.day) {
          title = "Today";
        }
        else if (expiryDate.year == now.year &&
            expiryDate.month == now.month &&
            expiryDate.day ==
                now.subtract(const Duration(days: 1)).day) {
          title = "Yesterday";
        }
        else {
          title =
              DateFormat("EEEE dd, yyyy").format(expiryDate);
        }
        if (!groupedVehicles.containsKey(title)) {
          groupedVehicles[title] = [];
        }
        groupedVehicles[title]!.add(item);
      } catch (e) {
        if (!groupedVehicles.containsKey("Unknown")) {
          groupedVehicles["Unknown"] = [];
        }
        groupedVehicles["Unknown"]!.add(item);
      }
    }

    final sectionTitles = groupedVehicles.keys.toList();

    Get.dialog(
      Scaffold(
        backgroundColor: Colors.black54,

        body: SafeArea(
          child: Container(
            width: double.infinity,
            height: double.infinity,

            margin: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),

            child: Obx(() {
              return Column(
                children: [
                  /// HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),

                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0xFFEAEAEA),
                        ),
                      ),
                    ),

                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Expiry Vehicles List",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),

                        InkWell(
                          onTap: () => Get.back(),
                          child: const Icon(
                            Icons.close,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// EMPTY DATA
                  if (controller.expiryVehicles.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text(
                          "No expiry vehicles today",
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                  /// LIST
                  if (controller.expiryVehicles.isNotEmpty)
                    Expanded(
                      child: ListView.builder(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),

                        itemCount: sectionTitles.length,

                        itemBuilder:
                            (context, sectionIndex) {
                          final sectionTitle =
                          sectionTitles[sectionIndex];

                          final vehicles =
                          groupedVehicles[
                          sectionTitle]!;

                          return Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [
                              /// DATE HEADER
                              Padding(
                                padding:
                                const EdgeInsets.only(
                                  top: 14,
                                  bottom: 10,
                                ),

                                child: Text(
                                  sectionTitle,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),

                              /// VEHICLE LIST
                              ...vehicles.map((item) {
                                return GestureDetector(
                                  onTap: () async {
                                    Get.back();

                                    final result =
                                    await Get.toNamed(
                                      "/details",
                                      arguments: item,
                                    );

                                    if (result == true) {
                                      controller
                                          .loadExpiryVehicles();
                                    }
                                  },

                                  child: Container(
                                    width:
                                    double.infinity,

                                    margin:
                                    const EdgeInsets
                                        .only(
                                      bottom: 10,
                                    ),

                                    padding:
                                    const EdgeInsets
                                        .all(14),

                                    decoration:
                                    BoxDecoration(
                                      color: Colors
                                          .red.shade50,

                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          12),

                                      border: Border.all(
                                        color: Colors
                                            .red.shade100,
                                      ),
                                    ),

                                    child: Row(
                                      children: [
                                        /// ICON
                                        Container(
                                          padding:
                                          const EdgeInsets
                                              .all(10),

                                          decoration:
                                          BoxDecoration(
                                            color: Colors
                                                .red
                                                .shade100,

                                            shape: BoxShape
                                                .circle,
                                          ),

                                          child: Icon(
                                            item.type
                                                .toLowerCase() ==
                                                "car"
                                                ? Icons
                                                .directions_car
                                                : Icons
                                                .two_wheeler,

                                            color:
                                            Colors.red,
                                          ),
                                        ),

                                        const SizedBox(
                                          width: 12,
                                        ),

                                        /// DETAILS
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,

                                            children: [
                                              Text(
                                                item.rc,

                                                style:
                                                const TextStyle(
                                                  fontWeight:
                                                  FontWeight
                                                      .bold,
                                                  fontSize:
                                                  15,
                                                ),
                                              ),

                                              const SizedBox(
                                                height: 3,
                                              ),

                                              Text(
                                                item.owner,

                                                style:
                                                const TextStyle(
                                                  color: Colors
                                                      .black87,
                                                ),
                                              ),

                                              const SizedBox(
                                                height: 4,
                                              ),

                                              Text(
                                                "Expiry: ${item.passValidity}",

                                                style:
                                                TextStyle(
                                                  color: Colors
                                                      .red
                                                      .shade700,
                                                  fontSize:
                                                  13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        /// ARROW
                                        const Icon(
                                          Icons
                                              .arrow_forward_ios,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              );
            }),
          ),
        ),
      ),

      barrierDismissible: false,
    );
  }
}