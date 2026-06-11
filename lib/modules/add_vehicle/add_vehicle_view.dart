import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_vehicle_controller.dart';
import 'package:get/get.dart';

class AddVehicleView extends StatelessWidget {
  final controller = Get.put(AddVehicleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1565C0),
      appBar: AppBar(
        backgroundColor: Color(0xFF1565C0),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            Icon(Icons.local_parking, color: Color(0xFFFFC107)),
            SizedBox(width: 6),
            Text("PARKING", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Color(0xFFF5F7FA),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              buildInput("Vehicle Number", controller.rcController),
              buildInput("Owner Name",
                controller.ownerController,
                maxLength: 30,
                extraFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                ],
              ),
              buildInput(
                "Mobile Number",
                controller.mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                extraFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              buildInput("Sector", controller.sectorsController, maxLength: 30,),
              buildInput("Points", controller.pointsController, maxLength: 30,),
              Obx(() => buildDropdown(
                "Vehicle Type",
                ["Bike", "Car", "Bus"],
                controller.vehicleType.value,
                (val) => controller.updateVehicleType(val),
              )),

              Obx(() => buildDropdown(
                "Pass Type",
                controller.passTypeList,
                controller.passType.value,
                    (val) {
                  controller.passType.value = val;
                  if (controller.vehicleType.value == "Bike") {
                    controller.amountController.text =
                    val == "Monthly" ? "600" : "7000";
                  }
                  else if (controller.vehicleType.value == "Car") {
                    controller.amountController.text =
                    val == "Monthly" ? "1200" : "14000";
                  }
                  else {
                    controller.amountController.text =
                    val == "Monthly" ? "3000" : "30000";
                  }
                },
              )),
              buildInput(
                "Amount",
                controller.amountController,
                keyboardType: TextInputType.number,
                maxLength: 8,
                extraFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),

              buildDateField(context),
              buildCalendarField(context),
              buildLocationCard(),
              SizedBox(height: 25),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16, top: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: controller.saveVehicle,
                            child: Text(
                              "Save",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade300,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Get.back(),
                            child: Text(
                              "Cancel",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
  Widget buildInput(
      String title,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        int? maxLength,
        List<TextInputFormatter>? extraFormatters,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(
            height: 50,
            decoration: boxDecoration(),
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              maxLength: maxLength,
              inputFormatters: [
                UpperCaseTextFormatter(),
                if (extraFormatters != null) ...extraFormatters,
              ],
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: "",
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget buildDropdown(
      String title,
      List<String> items,
      String selectedValue,
      Function(String) onChanged)
  {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Container(
            height: 50,
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: boxDecoration(),
            child: DropdownButtonHideUnderline(
              child: DropdownButton(
                value: selectedValue,
                isExpanded: true,
                items: items
                    .map((e) =>
                    DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => onChanged(val.toString()),
              ),
            ),
          ),
        ],
      ),
    );
  }
  /// 📅 CREATED DATE
  // Widget buildDateField(BuildContext context) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 14),
  //     child: Obx(() => buildBox(
  //       "Created Date",
  //       controller.createdDate.value,
  //     )),
  //   );
  // }
  Widget buildDateField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () async {

          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );

          if (picked != null) {
            controller.createdDate.value =
            "${picked.day}/${picked.month}/${picked.year}";
          }
        },

        child: Obx(() => buildBox(
          "Created Date",
          controller.createdDate.value,
        )),
      ),
    );
  }

  /// 📅 PASS DATE
  Widget buildCalendarField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () async {
          DateTimeRange? range = await showDateRangePicker(
            context: context,
            firstDate:  DateTime(2000),
            lastDate: DateTime(2100),
          );

          if (range != null) {
            controller.passStartDate.value =
            "${range.start.day}/${range.start.month}/${range.start.year}";
            controller.passEndDate.value =
            "${range.end.day}/${range.end.month}/${range.end.year}";
          }
        },
        child: Obx(() => buildBox(
          "Pass Validity",
          controller.passStartDate.value.isEmpty
              ? "Select Date Range"
              : "${controller.passStartDate.value}  ➜  ${controller.passEndDate.value}",
          isBlue: controller.passStartDate.value.isEmpty,
        )),
      ),
    );
  }

  /// 📦 COMMON BOX
  Widget buildBox(String title, String value, {bool isBlue = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(fontWeight: FontWeight.w600)),
        SizedBox(height: 6),
        Container(
          height: 50,
          padding: EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          decoration: boxDecoration(),
          child: Text(
            value,
            style: TextStyle(
                color: isBlue ? Colors.blue : Colors.black),
          ),
        ),
      ],
    );
  }

  /// 📍 LOCATION
  Widget buildLocationCard() {
    return Obx(() {
      return Container(
        padding: EdgeInsets.all(12),
        decoration: boxDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Location",
                    style: TextStyle(fontWeight: FontWeight.w600)),
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.blue),
                  onPressed: controller.getCurrentLocation,
                )
              ],
            ),

            SizedBox(height: 5),

            /// 🔄 LOADING
            if (controller.isLoading.value)
              Row(
                children: [
                  SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text("Fetching location..."),
                ],
              )

            /// ❌ ERROR
            else if (controller.address.value.contains("denied") ||
                controller.address.value.contains("disabled") ||
                controller.address.value.contains("Error"))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(controller.address.value,
                      style: TextStyle(color: Colors.red)),
                  SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: controller.getCurrentLocation,
                    child: Text("Retry"),
                  )
                ],
              )

            /// ✅ SUCCESS
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(
                  //   "Lat: ${controller.latitude.value}, Long: ${controller.longitude.value}",
                  //   style: TextStyle(color: Colors.blue),
                  // ),
                  // SizedBox(height: 4),
                  Text(controller.address.value),
                ],
              ),
          ],
        ),
      );
    });
  }
  /// 🎨 STYLE
  BoxDecoration boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade300),
      boxShadow: [
        BoxShadow(color: Colors.black12, blurRadius: 6)
      ],
    );
  }
}
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}