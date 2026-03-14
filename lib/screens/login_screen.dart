import 'package:flutter/material.dart';
import '../core/themes/app_colors.dart';
import '../services/auth_services.dart';
import '../widgets/app_background.dart';
import '../widgets/app_snackbar.dart';
import '../screens/deadline_alert_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final _formKey = GlobalKey<FormState>();

  /// Login Controllers
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  /// Signup Controllers
  final signupEmailController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupConfirmPasswordController = TextEditingController();

  bool isLogin = true;

  bool loginPasswordVisible = false;
  bool signupPasswordVisible = false;
  bool confirmPasswordVisible = false;

  /// Email Validator
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return "Email is required";
    }

    final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value)) {
      return "Enter valid email address";
    }

    return null;
  }

  /// Password Validator
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }

    if (value.length < 6) {
      return "Password must be at least 6 characters";
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width > 600 ? width * 0.3 : 24,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    /// Logo
                    Column(
                      children: const [
                        Text(
                          "🌾 KrushiMitra",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Government Scheme Assistant for Farmers",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    /// Glass Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            /// Toggle
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isLogin = true;
                                    });
                                  },
                                  child: Text(
                                    "Login",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isLogin
                                          ? Colors.white
                                          : Colors.white54,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isLogin = false;
                                    });
                                  },
                                  child: Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: !isLogin
                                          ? Colors.white
                                          : Colors.white54,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 30),

                            /// Email
                            TextFormField(
                              controller: isLogin
                                  ? loginEmailController
                                  : signupEmailController,
                              validator: validateEmail,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: "Email",
                                hintStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                errorStyle: const TextStyle(
                                  color: Colors.redAccent,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            /// Password
                            TextFormField(
                              controller: isLogin
                                  ? loginPasswordController
                                  : signupPasswordController,
                              validator: validatePassword,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              obscureText: isLogin
                                  ? !loginPasswordVisible
                                  : !signupPasswordVisible,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: "Password",
                                hintStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                errorStyle: const TextStyle(
                                  color: Colors.redAccent,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    isLogin
                                        ? (loginPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off)
                                        : (signupPasswordVisible
                                            ? Icons.visibility
                                            : Icons.visibility_off),
                                    color: Colors.white70,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      if (isLogin) {
                                        loginPasswordVisible =
                                            !loginPasswordVisible;
                                      } else {
                                        signupPasswordVisible =
                                            !signupPasswordVisible;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            /// Confirm Password
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: !isLogin
                                  ? TextFormField(
                                      key: const ValueKey("confirmPassword"),
                                      controller:
                                          signupConfirmPasswordController,
                                      obscureText: !confirmPasswordVisible,
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                      validator: (value) {
                                        if (value !=
                                            signupPasswordController.text) {
                                          return "Passwords do not match";
                                        }
                                        return null;
                                      },
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Confirm Password",
                                        hintStyle: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                        errorStyle: const TextStyle(
                                          color: Colors.redAccent,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white.withOpacity(
                                          0.1,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            confirmPasswordVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: Colors.white70,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              confirmPasswordVisible =
                                                  !confirmPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    )
                                  : const SizedBox(),
                            ),

                            const SizedBox(height: 25),

                            /// Button
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }

                                  try {
                                    if (isLogin) {
                                      await _authService.login(
                                        email: loginEmailController.text.trim(),
                                        password:
                                            loginPasswordController.text.trim(),
                                      );

                                      AppSnackbar.show(
                                        context,
                                        message: "Login Successful",
                                        isError: false,
                                      );

                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const DeadlineAlertPage(),
                                        ),
                                      );
                                    } else {
                                      await _authService.signUp(
                                        email:
                                            signupEmailController.text.trim(),
                                        password: signupPasswordController.text
                                            .trim(),
                                      );

                                      AppSnackbar.show(
                                        context,
                                        message: "Account Created",
                                        isError: false,
                                      );
                                    }
                                  } catch (e) {
                                    AppSnackbar.show(
                                      context,
                                      message: e.toString(),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.button,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  isLogin ? "Login" : "Create Account",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// Bottom Toggle
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  isLogin
                                      ? "New farmer? "
                                      : "Already registered? ",
                                  style: const TextStyle(color: Colors.white60),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isLogin = !isLogin;
                                    });
                                  },
                                  child: Text(
                                    isLogin ? "Create Account" : "Login",
                                    style: const TextStyle(
                                      color: AppColors.button,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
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
