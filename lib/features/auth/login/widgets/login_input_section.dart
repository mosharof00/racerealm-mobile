import 'package:aarongonzales01/features/auth/login/widgets/login_password_field.dart';
import 'package:aarongonzales01/features/auth/login/widgets/login_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginInputSection extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePasswordVisibility;

  const LoginInputSection({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePasswordVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LoginTextField(
          controller: emailController,
          label: 'Email address',
          hintText: 'Enter your mail',
        ),
        SizedBox(height: 24.h),
        LoginPasswordField(
          controller: passwordController,
          obscurePassword: obscurePassword,
          onToggleVisibility: onTogglePasswordVisibility,
        ),
      ],
    );
  }
}
