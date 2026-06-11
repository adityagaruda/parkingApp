import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:payu_checkoutpro_flutter/payu_checkoutpro_flutter.dart';
import 'dynamic_field.dart';
import 'form_builder_controller.dart';


class PreviewFormView extends StatefulWidget {
  @override
  _PreviewFormViewState  createState() => _PreviewFormViewState ();
}

class _PreviewFormViewState  extends State<PreviewFormView>
    implements PayUCheckoutProProtocol
{
  final controller = Get.find<FormBuilderController>();
  bool isProcessing = false;
  late PayUCheckoutProFlutter _checkoutPro;

  @override
  void initState() {
    super.initState();
    _checkoutPro = PayUCheckoutProFlutter(this);
  }

  @override
  void dispose() {
    super.dispose();
  }
  Future<void> startPayment() async {

    setState(() {
      isProcessing = true;
    });

    try {

      String txnId = "TXN${DateTime.now().millisecondsSinceEpoch}";

      Map<String, dynamic> payUPaymentParams = {
        "key": "mQyW9w",
        "amount": "20",
        "productInfo": "DNL User Payment",
        "firstName": "DNL",
        "email": "daynightsolutionindia@gmail.com",
        "phone": "9953844686",

        // Success & Failure URLs
        "ios_surl": "https://payu.herokuapp.com/ios_success",
        "ios_furl": "https://payu.herokuapp.com/ios_failure",
        "android_surl": "https://payu.herokuapp.com/android_success",
        "android_furl": "https://payu.herokuapp.com/android_failure",

        // 0 = Production
        // 1 = Test/Sandbox
        "environment": "1",

        "transactionId": txnId,
        // REMOVE THIS TEMPORARILY
         "userCredential": "mQyW9w:daynightsolutionindia@gmail.com"
      };

      Map<String, dynamic> payUCheckoutProConfig = {
        "primaryColor": "#4994EC",
        "secondaryColor": "#FFFFFF",
        "merchantName": "DNL Live User",
        "merchantLogo": "logo",
        "showExitConfirmationOnCheckoutScreen": true,
        "showLogs": true,
      };

      _checkoutPro.openCheckoutScreen(
        payUPaymentParams: payUPaymentParams,
        payUCheckoutProConfig: payUCheckoutProConfig,
      );

    } catch (e) {

      setState(() {
        isProcessing = false;
      });

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  generateHash(Map response) {
    try {

      String hashName = response["hashName"];

      String hashString = response["hashString"];

      String salt = "r83I5zjBiagzJr9Uuc0DYLiOklLGXDSk";

      String finalHash = sha512.convert(utf8.encode(hashString + salt),).toString();

      Map<String, String> result = {
        hashName: finalHash,
      };

      _checkoutPro.hashGenerated(
        hash: result,
      );

    } catch (e) {

      debugPrint("HASH ERROR => $e");
    }
  }
  void onPaymentSuccess(dynamic response) async {
    setState(() {
      isProcessing = false;
    });

    debugPrint("SUCCESS => $response");

    Get.snackbar(
      "Success",
      "Payment Successful",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    await savePaymentToDb(
      status: "success",
      responseData: response,
    );
  }
  @override
  void onPaymentFailure(dynamic response) async {

    setState(() {
      isProcessing = false;
    });

    debugPrint("FAILED => $response");

    Get.snackbar(
      "Failed",
      "Payment Failed",
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );

    await savePaymentToDb(
      status: "failed",
      responseData: response.toString(),
    );
  }

  @override
  void onError(dynamic response) async {

    setState(() {
      isProcessing = false;
    });

    debugPrint("ERROR => $response");

    Get.snackbar(
      "Error",
      response.toString(),
      backgroundColor: Colors.orange,
      colorText: Colors.white,
    );

    await savePaymentToDb(
      status: "error",
      responseData: response.toString(),
    );
  }
  @override
  void onPaymentCancel(Map? response) async {

    setState(() {
      isProcessing = false;
    });

    Get.snackbar(
      "Cancelled",
      "Payment Cancelled",
      backgroundColor: Colors.black,
      colorText: Colors.white,
    );

    await savePaymentToDb(
      status: "cancelled",
      responseData: response.toString(),
    );
  }

  /// =========================
  /// SEND TO DATABASE API
  /// =========================

  Future<void> savePaymentToDb({
    required String status,
    required dynamic responseData,
  })
  async {
    final token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MywicGhvbmUiOiI5NjU0ODA0MDYyIiwiaWF0IjoxNzc5Nzg1NTQwLCJleHAiOjE3ODIzNzc1NDB9.QwKvB3wN-KKeXe_X9IAgE0uaZWlED9970XHG2QPFO0U";

    var connectivity = await Connectivity().checkConnectivity();

    if (connectivity == ConnectivityResult.none) {
      Get.snackbar("Error", "No Internet Connection",);
      return;
    }

    try {
      setState(() {
        isProcessing = true;
      });

      final Map<String, dynamic> data =Map<String, dynamic>.from(responseData);
      final rawPayu = data["payuResponse"];
      Map<String, dynamic> payuMap = {};
      if (rawPayu is String) {
        payuMap = Map<String, dynamic>.from(jsonDecode(rawPayu));
      } else if (rawPayu is Map) {
        payuMap = Map<String, dynamic>.from(rawPayu);
      }

      debugPrint("===== PAYU PARSED DATA =====");
      debugPrint(jsonEncode(payuMap));
      // ✅ Step 3: Extract required fields
      final transactionId = payuMap["txnid"]?.toString() ?? "";
      final paymentId = payuMap["mihpayid"]?.toString() ?? payuMap["bank_ref_no"]?.toString() ?? "";
      final amount = payuMap["amount"]?.toString() ?? "";
      final productInfo = payuMap["productinfo"]?.toString() ?? "";
      final signature = payuMap["hash"]?.toString() ?? "";
      // ✅ DEBUG FINAL VALUES
      debugPrint("🔹 transactionId: $transactionId");
      debugPrint("🔹 paymentId: $paymentId");
      debugPrint("🔹 amount: $amount");
      debugPrint("🔹 productInfo: $signature");

      final url = Uri.parse("https://creatorapi.daynightlive.com/api/user/payment/store",);

      final body = {
        "razorpay_order_id": transactionId,
        "razorpay_payment_id": paymentId,
        "amount": amount,
        "razorpay_signature": signature,
        "coin_id": 1,

      };
      final prettyJson = const JsonEncoder.withIndent("  ").convert(body);
      debugPrint("PAYMENT STORE BODY");
      debugPrint(prettyJson);

      final res = await http.post(url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",

        },
        body: jsonEncode(body),
      );

      debugPrint("STORE RESPONSE => ${res.body}");

      setState(() {
        isProcessing = false;
      });

      if (res.statusCode == 200 || res.statusCode == 201) {

        Get.dialog(

          AlertDialog(

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            title: const Row(

              children: [

                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),

                SizedBox(width: 10),

                Text(
                  "Payment Successful",
                ),
              ],
            ),

            content: const Text(
              "Payment saved successfully",
            ),

            actions: [

              ElevatedButton(

                onPressed: () {

                  Get.back();

                },

                child: const Text("OK"),
              ),
            ],
          ),
        );
      }

      /// =========================
      /// UNAUTHORIZED
      /// =========================

      else if (res.statusCode == 401) {

        Get.snackbar(

          "Error",

          "Session expired. Please login again",
        );
      }

      /// =========================
      /// OTHER ERROR
      /// =========================

      else {

        Get.snackbar(

          "Error",

          data["message"] ??
              "Something went wrong",
        );
      }

    } catch (e) {

      setState(() {
        isProcessing = false;
      });

      debugPrint("DB ERROR => $e");

      Get.snackbar(
        "Error",
        e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Preview Form")),
      body: Stack(
        children: [
          Obx(() => ListView(
            padding: EdgeInsets.all(16),
            children: controller.fields.map((field) {

              switch (field.type) {

                case "text":
                  return _box(
                    TextField(
                      decoration: InputDecoration(
                        labelText: field.label,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  );

                case "dropdown":
                  return _box(
                    DropdownButtonFormField(
                      decoration: InputDecoration(
                        labelText: field.label,
                        border: OutlineInputBorder(),
                      ),
                      items: field.options!
                          .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                          .toList(),
                      onChanged: (val) {
                        field.selectedValue = val.toString();
                      },
                    ),
                  );

                case "radio":
                  return _box(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(field.label,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        ...field.options!.map((e) => RadioListTile(
                          value: e,
                          groupValue: field.selectedValue,
                          onChanged: (val) {
                            field.selectedValue = val.toString();
                            controller.fields.refresh();
                          },
                          title: Text(e),
                        ))
                      ],
                    ),
                  );

                case "checkbox":
                  return _box(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(field.label,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        ...field.options!.map((e) {
                          return CheckboxListTile(
                            value: field.selectedList.contains(e),
                            title: Text(e),
                            onChanged: (val) {
                              if (val!) {
                                field.selectedList.add(e);
                              } else {
                                field.selectedList.remove(e);
                              }
                              controller.fields.refresh();
                            },
                          );
                        })
                      ],
                    ),
                  );

                case "toggle":
                  return _box(
                    SwitchListTile(
                      title: Text(field.label),
                      value: field.boolValue,
                      onChanged: (val) {
                        field.boolValue = val;
                        controller.fields.refresh();
                      },
                    ),
                  );

                case "slider":
                  return _box(Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${field.label}: ${field.sliderValue.toInt()}"),
                        Slider(
                          value: field.sliderValue,
                          min: 0,
                          max: 100,
                          onChanged: (val) {
                            field.sliderValue = val;
                            controller.fields.refresh();
                          },
                        ),
                      ],
                    ),);

                case "label":
                  return Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text(
                      field.label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: field.textColor,
                      ),
                    ),
                  );
                case "button":

                  return Padding(

                    padding: EdgeInsets.only(bottom: 14),

                    child: GestureDetector(

                      onTap: () async {

                        await startPayment();
                      },

                      child: Container(

                        height: 50,

                        decoration: BoxDecoration(

                          color: field.useGradient
                              ? null
                              : field.buttonColor,

                          gradient: field.useGradient
                              ? LinearGradient(
                            colors: [
                              field.buttonColor1,
                              field.buttonColor2
                            ],
                          )
                              : null,

                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Center(

                          child: Text(

                            isProcessing
                                ? "Processing..."
                                : field.label,

                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                default:
                  return SizedBox();
              }

            }).toList(),
          )),
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
  Widget _box(Widget child) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: child,
    );
  }



}