import '../dynamic_form/form_builder_view.dart';
import '../modules/add_vehicle/add_vehicle_view.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/details/details_view.dart';
import 'package:get/get.dart';

import '../modules/login/login_view.dart';
import '../modules/splash/splash_view.dart';

class Routes {
  static const form_bulider = "/";
  static const splash = "/";
  static const login = "/login";
  static const dashboard = "/dashboard";
  static const addVehicle = "/addVehicle";
  static const details = "/details";
}

class AppRoutes {
  static final routes = [
    //GetPage(name: Routes.form_bulider, page: () => FormBuilderView()),
    GetPage(name: Routes.splash, page: () => SplashView()),
    GetPage(name: Routes.login, page: () => LoginView()),
    GetPage(name: Routes.dashboard, page: () => DashboardView()),
    GetPage(name: Routes.addVehicle, page: () => AddVehicleView()),
    GetPage(name: Routes.details, page: () => DetailsView()),
  ];
}