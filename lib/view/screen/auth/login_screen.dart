// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:dr_ai/core/router/routes.dart';
import 'package:dr_ai/view/widget/custom_button.dart';
import 'package:dr_ai/view/widget/custom_text_field.dart';
import 'package:dr_ai/view/widget/custom_text_span.dart';
import 'package:gap/gap.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _email;
  String? _password;

  login() async {
    if (_email == null || _password == null) return;

    try {
      // Simple Firebase login
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email!.trim(),
        password: _password!.trim(),
      );

      // Navigate to main/home screen
      Navigator.pushNamedAndRemoveUntil(
        context,
        RouteManager.nav,
        (route) => false,
      );
    } catch (e) {
      // Show error if login fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: ${e.toString()}")),
      );
    }
  }

  forgotPassword() {
    // Call your existing bottom sheet
    (context);
  }

  goToSignUp() {
    Navigator.pushNamed(context, RouteManager.email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            children: [
              Gap(MediaQuery.of(context).size.height / 7),
              const CustomTextSpan(textOne: "Welcome ", textTwo: "back"),
              Gap(8),
              Text(
                "Please enter your email & password to access your account.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Gap(20),
              CustomTextFormField(
                keyboardType: TextInputType.emailAddress,
                onChanged: (data) => _email = data,
                hintText: "Enter your Email",
                title: "Email",
              ),
              CustomTextFormField(
                keyboardType: TextInputType.visiblePassword,
                onChanged: (data) => _password = data,
                hintText: "Enter Your Password",
                title: "Password",
                isVisible: true,
              ),
              Gap(12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: GestureDetector(
                  onTap: forgotPassword,
                  child: Text(
                    "Forgot Password?",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
              Gap(32),
              CustomButton(
                title: "Login",
                onPressed: login,
              ),
              Gap(16),
              GestureDetector(
                onTap: goToSignUp,
                child: Text(
                  "Sign Up",
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              Gap(32),
            ],
          ),
        ),
      ),
    );
  }
}
