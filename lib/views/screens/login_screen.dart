import 'package:flutter/material.dart';
import 'package:taskapp/models/app_user.dart';

import '../../viewmodels/auth/auth_vm.dart';
import '../components/custom_button.dart';
import '../components/custom_textfield.dart';
import '../components/google_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    AuthVm _authVm = AuthVm();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Text("Welcome Back 👋", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text("Login to continue managing your projects"),
              const SizedBox(height: 40),
              CustomTextField(label: "Email", controller: emailController),
              CustomTextField(label: "Password", controller: passwordController, obscureText: true),
              const SizedBox(height: 20),
              CustomButton(text: "Login", onPressed: () async{
                final result = await _authVm.loginByEmailAndPassword(
                  email: emailController.text.trim(),
                  password: passwordController.text.trim(),
                );
                if (result == true) {
                  Navigator.pushReplacementNamed(context, '/home');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.toString())));
                }
              }),
              const SizedBox(height: 10),
              GoogleButton(onPressed: () async {
                final res = await _authVm.signInByGoogle();
                if (res == true) {
                  Navigator.pushReplacementNamed(context, '/home');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.toString())));
                }
              }),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/register'),
                    child: Text("Register", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
