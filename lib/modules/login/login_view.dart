import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_controller.dart';

class LoginView extends StatelessWidget {

  LoginView({super.key});

  final LoginController controller =
  Get.put(LoginController());

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      resizeToAvoidBottomInset: true,

      body: Container(
        width: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0D47A1),
              Color(0xFF1976D2),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(

          child: SingleChildScrollView(

            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,

            child: Padding(
              padding: const EdgeInsets.all(24),

              child: ConstrainedBox(

                constraints: BoxConstraints(
                  minHeight:
                  MediaQuery.of(context).size.height - 100,
                ),

                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [

                    const SizedBox(height: 40),

                    /// LOGO
                    Container(
                      height: 110,
                      width: 110,

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107),
                        shape: BoxShape.circle,

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 15,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),

                      child: const Center(
                        child: Icon(
                          Icons.local_parking,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// TITLE
                    const Text(
                      "Welcome Back",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// SUBTITLE
                    const Text(
                      "Login to continue",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 45),

                    /// EMAIL FIELD
                    TextField(

                      controller:
                      controller.emailController,

                      keyboardType:
                      TextInputType.emailAddress,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(

                        filled: true,
                        fillColor: Colors.white24,

                        hintText: "Email",

                        hintStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: Colors.white,
                        ),

                        contentPadding:
                        const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),

                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),

                          borderSide: const BorderSide(
                            color: Colors.white,
                            width: 1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// PASSWORD FIELD
                    TextField(

                      controller:
                      controller.passwordController,

                      obscureText: true,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(

                        filled: true,
                        fillColor: Colors.white24,

                        hintText: "Password",

                        hintStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Colors.white,
                        ),

                        contentPadding:
                        const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),

                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),

                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(16),

                          borderSide: const BorderSide(
                            color: Colors.white,
                            width: 1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    /// LOGIN BUTTON
                    Obx(() {

                      return SizedBox(
                        width: double.infinity,
                        height: 58,

                        child: ElevatedButton(

                          style:
                          ElevatedButton.styleFrom(

                            backgroundColor:
                            const Color(0xFFFFC107),

                            elevation: 5,

                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(16),
                            ),
                          ),

                          onPressed:
                          controller.isLoading.value
                              ? null
                              : controller.login,

                          child:
                          controller.isLoading.value

                              ? const SizedBox(
                            height: 24,
                            width: 24,

                            child:
                            CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )

                              : const Text(
                            "LOGIN",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight:
                              FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 30),

                    /// FOOTER TEXT
                    const Text(
                      "Smart Parking Solution",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}