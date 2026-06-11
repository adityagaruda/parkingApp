class LoginResponse {
  bool? success;
  String? message;
  Data? data;

  LoginResponse({this.success, this.message, this.data});

  LoginResponse.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];

    data = json['data'] != null
        ? Data.fromJson(json['data'])
        : null;
  }
}

class Data {
  String? token;
  int? id;
  String? name;
  String? email;

  Data({
    this.token,
    this.id,
    this.name,
    this.email,
  });

  Data.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    id = json['id'];
    name = json['name'];
    email = json['email'];
  }
}