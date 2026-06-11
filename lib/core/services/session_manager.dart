import 'package:get/get.dart';
import 'package:parking_app/core/services/pref_service.dart';

import '../../routes/app_routes.dart';


class SessionManager {

  static Future<void> checkSession() async {

    bool isValid = await PrefService.isTokenValid();

    if (!isValid) {
      await PrefService.logout();

      Get.offAllNamed(Routes.login);
    }
  }
}