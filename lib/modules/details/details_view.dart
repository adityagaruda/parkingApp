import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/vehicle_model.dart';
import 'details_controller.dart';
/// ================= IMPORTS =================

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/models/vehicle_model.dart';
import 'details_controller.dart';

/// ================= DETAILS VIEW =================
//latest code
class DetailsView extends StatelessWidget {
  DetailsView({super.key});


  final DetailsController controller = Get.put(DetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),

      /// ================= APPBAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: const [
            Icon(Icons.local_parking, color: Color(0xFFFFC107)),
            SizedBox(width: 6),
            Text(
              "PARKING",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      /// ================= BODY =================
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.isNotEmpty &&
            controller.vehicle.value == null) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final item = controller.vehicle.value!;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F7FA),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [

              /// ================= TOP CARD =================

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                    )
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.directions_car,
                      size: 50,
                      color: Colors.blue,
                    ),

                    const SizedBox(width: 12),

                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(
                          item.rc,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          item.owner,
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 15),

              /// ================= DETAILS =================

              Expanded(
                child: ListView(
                  children: [

                    buildItem(
                      Icons.person,
                      "Owner Name",
                      item.owner,
                    ),

                    buildItem(
                      Icons.phone,
                      "Mobile Number",
                      item.mobile,
                    ),

                    buildItem(
                      Icons.directions_car,
                      "Vehicle Type",
                      item.type,
                    ),

                    buildItem(
                      Icons.payment,
                      "Pass Type",
                      item.passType,
                    ),
                    buildItem(
                      Icons.currency_rupee,
                      "Amount",
                      "₹ ${item.amount}",
                    ),

                    buildItem(
                      Icons.calendar_today,
                      "Created Date",
                      item.createdDate,
                    ),

                    buildItem(
                      Icons.event,
                      "Pass Validity",
                      item.passValidity,
                    ),

                    buildItem(
                      Icons.map,
                      "Sector",
                      item.sectors ?? "N/A",
                    ),

                    buildItem(
                      Icons.location_city,
                      "Points",
                      item.points ?? "N/A",
                    ),

                  Container(
                    margin: EdgeInsets.only(top: 10),
                    padding: EdgeInsets.all(14),
                    decoration: boxDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.red),
                            SizedBox(width: 6),
                            Text("Location", style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Text(item.address),
                      ],
                    ),
                  ),

                    const SizedBox(height: 20),

                    /// ================= PRINT BUTTON =================

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(14),
                          ),
                        ),

                        onPressed: () async {
                          await generateSlipPdf(item);
                        },

                        icon: const Icon(Icons.print),

                        label: const Text(
                          "PRINT / SHARE SLIP",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  /// ================= ITEM WIDGET =================

  Widget buildItem(
      IconData icon,
      String title,
      String value,
      ) {

    bool isPassValidity = title == "Pass Validity";

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: isPassValidity
            ? Colors.blue.shade50
            : Colors.white,

        borderRadius: BorderRadius.circular(14),

        border: Border.all(
          color: isPassValidity
              ? Colors.blue
              : Colors.grey.shade200,
        ),

        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          )
        ],
      ),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          Icon(icon, color: Colors.blue),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isPassValidity
                        ? Colors.blue
                        : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ================= BOX DECORATION =================

  BoxDecoration boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: Colors.grey.shade200,
      ),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 5,
        )
      ],
    );
  }

  /// ================= PDF SLIP =================
  Future<void> generateSlipPdf(
      VehicleModel item,
      )
  async {

    final pdf = pw.Document();

    /// SLIP NUMBER

    final slipNo = (DateTime.now().millisecondsSinceEpoch % 1000).toString().padLeft(3, '0');
    /// LOAD LOGO

    final ByteData data =
    await rootBundle.load('assets/noida_logo.png');

    final Uint8List bytes = data.buffer.asUint8List();

    final image = pw.MemoryImage(bytes);
    pdf.addPage(pw.Page(pageFormat: PdfPageFormat.a4,
        build: (context) {

          return pw.Center(

            child: pw.Container(

              width: 420,

              padding:
              const pw.EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 20,
              ),

              decoration: pw.BoxDecoration(
                border: pw.Border.all(
                  color: PdfColors.grey400,
                  width: 1,
                ),
              ),

              child: pw.Stack(
                children: [

                  /// WATERMARK

                  pw.Positioned.fill(
                    child: pw.Center(
                      child: pw.Transform.rotate(
                        angle: -0.5,

                        child: pw.Opacity(
                          opacity: 0.08,

                          child: pw.Text(
                            "NOIDA AUTHORITY",

                            style: pw.TextStyle(
                              fontSize: 60,

                              fontWeight:
                              pw.FontWeight.bold,

                              color: PdfColors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// MAIN CONTENT

                  pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,

                    crossAxisAlignment:
                    pw.CrossAxisAlignment.start,

                    children: [

                      /// HEADER

                      pw.Center(
                        child: pw.Column(
                          children: [

                            pw.Image(
                              image,
                              width: 60,
                              height: 60,
                            ),

                            pw.SizedBox(height: 8),

                            pw.Text(
                              "NOIDA AUTHORITY",

                              textAlign:
                              pw.TextAlign.center,

                              style: pw.TextStyle(
                                fontWeight:
                                pw.FontWeight.bold,

                                fontSize: 28,
                              ),
                            ),

                            pw.SizedBox(height: 4),

                            pw.Text(
                              "AUTHORISED CAR / SCOOTER & BIKE / BUS PARKING",

                              textAlign:
                              pw.TextAlign.center,

                              style: pw.TextStyle(
                                fontSize: 10,

                                color:
                                PdfColors.grey700,
                              ),
                            ),

                            pw.SizedBox(height: 5),

                            pw.Text(
                              "DIGITAL PARKING SLIP",
                              style: pw.TextStyle(
                                fontSize: 14,

                                fontWeight:
                                pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 15),

                      pw.Divider(),

                      pw.SizedBox(height: 15),

                      /// DETAILS

                      buildPdfRow("SLIP NO", slipNo),
                      buildPdfRow("VEHICLE NO", item.rc.toUpperCase()),
                      buildPdfRow("OWNER", item.owner.toUpperCase()),
                      buildPdfRow("MOBILE", item.mobile),
                      buildPdfRow("VEHICLE TYPE", item.type.toUpperCase()),
                      buildPdfRow("PASS TYPE", item.passType.toUpperCase()),
                      buildPdfRow("AMOUNT", "₹ ${item.amount}"),
                      buildPdfRow("SECTOR", (item.sectors ?? "N/A").toUpperCase()),
                      buildPdfRow("POINT", (item.points ?? "N/A").toUpperCase()),
                      buildPdfRow("CREATED DATE", item.createdDate.toUpperCase()),
                      buildPdfRow("PASS VALIDITY", item.passValidity.toUpperCase()),
                      buildPdfRow("ADDRESS", item.address.isEmpty ? "NO ADDRESS FOUND" : item.address.toUpperCase(),),

                      pw.SizedBox(height: 35),

                      /// SIGNATURE SECTION

                      pw.Row(
                        mainAxisAlignment:
                        pw.MainAxisAlignment
                            .spaceBetween,

                        children: [

                          pw.Column(
                            children: [

                              pw.Container(
                                width: 120,
                                height: 1,
                                color:
                                PdfColors.black,
                              ),

                              pw.SizedBox(height: 6),

                              pw.Text(
                                "CONTRACTOR SIGN",
                                style:
                                const pw.TextStyle(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),

                          pw.Column(
                            children: [

                              pw.Container(
                                width: 120,
                                height: 1,
                                color:
                                PdfColors.black,
                              ),

                              pw.SizedBox(height: 6),

                              pw.Text(
                                "AUTHORISED SIGN",

                                style:
                                const pw.TextStyle(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      pw.SizedBox(height: 25),

                      /// FOOTER

                      pw.Center(
                        child: pw.Text(
                          "This is a digitally generated slip",

                          style: pw.TextStyle(
                            fontSize: 10,

                            color:
                            PdfColors.grey700,

                            fontStyle:
                            pw.FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    /// SAVE PDF

    final Uint8List pdfBytes = await pdf.save();

    final Directory dir = await getTemporaryDirectory();

    final String path = "${dir.path}/parking_slip_$slipNo.pdf";

    final File file = File(path);

    await file.writeAsBytes(
      pdfBytes,
      flush: true,
    );

    /// SHARE ONLY PDF

    String mobile = item.mobile.replaceAll("+91", "");
    String message = "Parking Slip\n"
        "Owner Name: ${item.owner}\n"
        "Vehicle No: ${item.rc}";
    final whatsappUrl = "https://wa.me/91$mobile?text=${Uri.encodeComponent(message)}";
    await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication,);
    await Share.shareXFiles([XFile(file.path)], text: message, subject: "Parking Slip",);
  }
  pw.Widget buildPdfRow(
      String title,
      String value,
      ) {

    return pw.Padding(
      padding:
      const pw.EdgeInsets.only(bottom: 12),

      child: pw.Row(
        crossAxisAlignment:
        pw.CrossAxisAlignment.start,

        children: [

          /// TITLE

          pw.Container(
            width: 160,

            child: pw.Text(
              title,

              style: pw.TextStyle(
                fontWeight:
                pw.FontWeight.bold,

                fontSize: 13,

                color:
                PdfColors.grey800,
              ),
            ),
          ),

          /// COLON

          pw.Text(
            " : ",

            style: const pw.TextStyle(
              fontSize: 13,
            ),
          ),

          /// VALUE

          pw.Expanded(
            child: pw.Padding(
              padding:
              const pw.EdgeInsets.only(
                left: 8,
              ),

              child: pw.Text(
                value,

                style: const pw.TextStyle(
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// class DetailsView extends StatelessWidget {
//   final DetailsController controller = Get.put(DetailsController());
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFF1565C0),
//       appBar: AppBar(
//         backgroundColor: Color(0xFF1565C0),
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Get.back(),
//         ),
//         title: Row(
//           children: [
//             Icon(Icons.local_parking, color: Color(0xFFFFC107)),
//             SizedBox(width: 6),
//             Text("PARKING", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
//           ],
//         ),
//       ),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return Center(child: CircularProgressIndicator());
//         }
//         if (controller.errorMessage.isNotEmpty &&
//             controller.vehicle.value == null) {
//           return Center(
//             child: Text(
//               controller.errorMessage.value,
//               style: const TextStyle(color: Colors.red),
//             ),
//           );
//         }
//         final item = controller.vehicle.value!;
//         return Container(
//           padding: EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Color(0xFFF5F7FA),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//           ),
//           child: Column(
//             children: [
//               Container(
//                 padding: EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(color: Colors.black12, blurRadius: 6)
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.directions_car, size: 50, color: Colors.blue),
//                     SizedBox(width: 12),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(item.rc,
//                             style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold)),
//                         SizedBox(height: 4),
//                         Text(item.owner,
//                             style: TextStyle(color: Colors.grey)),
//                       ],
//                     )
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 15),
//               Expanded(
//                 child: ListView(
//                   children: [
//                     buildItem(Icons.person, "Owner Name", item.owner),
//                     buildItem(Icons.phone, "Mobile Number", item.mobile),
//                     buildItem(Icons.directions_car, "Vehicle Type", item.type),
//                     buildItem(Icons.payment, "Pass Type", item.passType),
//                     buildItem(Icons.calendar_today, "Created Date", item.createdDate),
//                     buildItem(Icons.event, "Pass Validity", item.passValidity),
//                     buildItem(Icons.map, "Sector", item.sectors ?? "N/A"),
//                     buildItem(Icons.podcasts_sharp, "Points", item.points ?? "N/A"),
//                     Container(
//                       margin: EdgeInsets.only(top: 10),
//                       padding: EdgeInsets.all(14),
//                       decoration: boxDecoration(),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Icon(Icons.location_on, color: Colors.red),
//                               SizedBox(width: 6),
//                               Text("Location", style: TextStyle(fontWeight: FontWeight.bold)),
//                             ],
//                           ),
//                           Text(item.address),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               /// 🔘 BUTTON (UNCHANGED)
//               // SafeArea(
//               //   child: Padding(
//               //     padding: const EdgeInsets.only(top: 10, bottom: 16),
//               //     child: Row(
//               //       children: [
//               //         Expanded(
//               //           child: SizedBox(
//               //             height: 50,
//               //             child: ElevatedButton(
//               //               style: ElevatedButton.styleFrom(
//               //                 backgroundColor: Colors.red,
//               //                 foregroundColor: Colors.white,
//               //                 shape: RoundedRectangleBorder(
//               //                   borderRadius: BorderRadius.circular(12),
//               //                 ),
//               //               ),
//               //               onPressed: () {
//               //                 final VehicleModel data = Get.arguments;
//               //                 controller.deleteVehicle(data.id);
//               //               },
//               //               child: Text("Delete",
//               //                   style: TextStyle(fontWeight: FontWeight.bold)),
//               //             ),
//               //           ),
//               //         ),
//               //       ],
//               //     ),
//               //   ),
//               // )
//             ],
//           ),
//         );
//       }),
//     );
//   }
//   Widget buildItem(IconData icon, String title, String value) {
//     bool isPassValidity = title == "Pass Validity";
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: isPassValidity ? Colors.blue.shade50 : Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isPassValidity ? Colors.blue : Colors.grey.shade200,
//         ),
//         boxShadow: const [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 5,
//           )
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: Colors.blue),
//           const SizedBox(width: 10),
//
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//
//                 Text(
//                   title.toUpperCase(),
//                   style: TextStyle(
//                     color: Colors.grey[700],
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//
//                 const SizedBox(height: 4),
//
//                 Text(
//                   value.toUpperCase(),
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: isPassValidity ? Colors.blue : Colors.black,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//   BoxDecoration boxDecoration() {
//     return BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: Colors.grey.shade200),
//       boxShadow: [
//         BoxShadow(color: Colors.black12, blurRadius: 5)
//       ],
//     );
//   }
// }