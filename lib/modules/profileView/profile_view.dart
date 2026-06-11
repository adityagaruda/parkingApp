import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/pref_service.dart';
import '../../core/services/session_manager.dart';
import '../../routes/app_routes.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {

  String name = "";
  String email = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
    init();
  }
  void init() async {
    await SessionManager.checkSession();
    final nameValue = await PrefService.getName();
    final emailValue = await PrefService.getEmail();
    setState(() {
      name = nameValue;
      email = emailValue;
      isLoading = false;
    });
  }
  void loadData() async {

    final nameValue = await PrefService.getName();
    final emailValue = await PrefService.getEmail();

    setState(() {
      name = nameValue;
      email = emailValue;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),

      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFF5F7FA),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),

        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [

            const SizedBox(height: 40),

            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.blueAccent,
              child: const Icon(
                Icons.person,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              email,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 50),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  onPressed: showLogoutDialog,

                  icon: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),

                  label: const Text(
                    "Logout",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// LOGOUT DIALOG
  void showLogoutDialog() {

    Get.dialog(

      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),

        title: const Text("Logout"),

        content: const Text("Do you want to logout?"),

        actions: [

          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              "No",
              style: TextStyle(color: Colors.grey),
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),

            onPressed: () async {

              await PrefService.logout();

              Get.back();
              Get.offAllNamed(Routes.login);
            },

            child: const Text(
              "Yes",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),

      barrierDismissible: false,
    );
  }
}