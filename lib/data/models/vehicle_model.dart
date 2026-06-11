class VehicleModel {
  int id;
  String rc;
  String owner;
  String mobile;
  String type;
  String passType;
  String amount;
  String createdDate;

  String passValidFrom;
  String passValidTo;
  String passValidity;

  double lat;
  double lng;
  String address;
  String? sectors;
  String? points;

  VehicleModel({
    required this.id,
    required this.rc,
    required this.owner,
    required this.mobile,
    required this.type,
    required this.passType,
    required this.amount,
    required this.createdDate,
    required this.passValidFrom,
    required this.passValidTo,
    required this.passValidity,
    required this.lat,
    required this.lng,
    required this.address,
    this.sectors,
    this.points,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    String from = json["pass_valid_from"] ?? "";
    String to = json["pass_valid_to"] ?? "";

    String formattedValidity;

    if (from.isEmpty || from == "0000-00-00") {
      formattedValidity = formatDate(to);
    } else {
      formattedValidity = "${formatDate(from)} ➜ ${formatDate(to)}";
    }

    return VehicleModel(
      id: json["id"] ?? 0,
      rc: json["vehicle_number"] ?? "",
      owner: json["owner_name"] ?? "",
      mobile: json["mobile_number"] ?? "",
      type: json["vehicle_type"] ?? "",
      passType: json["pass_type"] ?? "",
      amount: json["amount"] ?? "",
      createdDate: formatDate(json["pass_create_date"] ?? ""),

      passValidFrom: from,
      passValidTo: to,
      passValidity: formattedValidity,

      lat: double.tryParse(json["latitude"]?.toString() ?? "0") ?? 0.0,
      lng: double.tryParse(json["longitude"]?.toString() ?? "0") ?? 0.0,

      address: json["address"] ?? "",
      sectors: json["sectors"]?.toString(),
      points: json["points"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "vehicle_number": rc,
      "owner_name": owner,
      "mobile_number": mobile,
      "vehicle_type": type,
      "pass_type": passType,
      "amount": amount,
      "pass_create_date": createdDate,
      "pass_valid_from": passValidFrom,
      "pass_valid_to": passValidTo,
      "latitude": lat.toString(),
      "longitude": lng.toString(),
      "address": address,
      "sectors": sectors,
      "points": points,
    };
  }
}

String formatDate(String date) {
  try {
    if (date.isEmpty || date == "0000-00-00") return "N/A";

    final parsed = DateTime.parse(date);

    return "${parsed.day.toString().padLeft(2, '0')}-"
        "${parsed.month.toString().padLeft(2, '0')}-"
        "${parsed.year}";
  } catch (e) {
    return "N/A";
  }
}