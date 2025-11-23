 import 'package:flutter/material.dart';
import 'package:taskapp/models/app_user.dart';
import 'package:taskapp/viewmodels/auth/auth_vm.dart';

import '../components/custom_button.dart';
import '../components/custom_textfield.dart';
import '../components/google_button.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController nameController = TextEditingController();
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    TextEditingController phoneController = TextEditingController();
    AuthVm _authVm = AuthVm();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Text("Create Account 👋",
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text("Register now and start managing your projects easily"),
              const SizedBox(height: 40),
              CustomTextField(label: "Full Name", controller: nameController),
              CustomTextField(label: "Email", controller: emailController),
              CustomTextField(
                label: "Password",
                controller: passwordController,
                obscureText: true,
              ),

              CustomTextField(
                label: "Phone",
                controller: phoneController,

              ),

              const SizedBox(height: 20),
              CustomButton(
                  text: "Register",
                  onPressed: ()async{
                    AppUser newUser=AppUser(name: nameController.text,email: emailController.text, phone: phoneController.text,password: passwordController.text);
                    dynamic result=await _authVm.createAccountByEmailAndPassword(user:newUser);
                    if (result == true) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Successfully registered")));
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
                  const Text("Already have an account? "),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
