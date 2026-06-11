import 'package:get/get.dart';
import '../../core/services/pref_service.dart';
import '../../routes/app_routes.dart';


class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();

    checkLogin();
  }

  void checkLogin() async {

    await Future.delayed(const Duration(seconds: 3));
    bool isLogin = await PrefService.isLogin();
    bool isValid = await PrefService.isTokenValid();
    if (isLogin && isValid) {
      Get.offAllNamed(Routes.dashboard);
    } else {
      await PrefService.logout();
      Get.offAllNamed(Routes.login);
    }
  }

}