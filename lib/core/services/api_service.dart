import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../data/models/login_response.dart';


class ApiService {
  static const String baseUrl = "http://sunilvishwakarma.co.in/vehicle-api/api/user/login";

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {

    try {

      var response = await http.post(
        Uri.parse(baseUrl),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      print(response.body);

      switch (response.statusCode) {

        case 200:

          return {
            "success": true,
            "data": LoginResponse.fromJson(
              jsonDecode(response.body),
            ),
          };

        case 400:
          return {
            "success": false,
            "message": "Bad Request"
          };

        case 401:
          return {
            "success": false,
            "message": "Invalid Email or Password"
          };

        case 403:
          return {
            "success": false,
            "message": "Access Denied"
          };

        case 404:
          return {
            "success": false,
            "message": "API Not Found"
          };

        case 500:
          return {
            "success": false,
            "message": "Server Error"
          };

        default:
          return {
            "success": false,
            "message":
            "Something went wrong (${response.statusCode})"
          };
      }

    } on SocketException {

      return {
        "success": false,
        "message": "No Internet Connection"
      };

    } on HttpException {

      return {
        "success": false,
        "message": "Server Error"
      };

    } on FormatException {

      return {
        "success": false,
        "message": "Invalid Response"
      };

    } catch (e) {

      return {
        "success": false,
        "message": e.toString()
      };
    }
  }
}