import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/features/auth/login/widgets/login_button.dart';
import 'package:aarongonzales01/features/auth/login/widgets/login_header.dart';
import 'package:aarongonzales01/features/auth/login/widgets/login_input_section.dart';
import 'package:aarongonzales01/features/auth/login/widgets/login_navigation.dart';
import 'package:aarongonzales01/features/auth/login/widgets/register_redirect_text.dart';
import 'package:aarongonzales01/features/auth/login/widgets/remember_forgot_section.dart';
import 'package:aarongonzales01/features/auth/login/widgets/social_login_section.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = true;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) return ToastUtil.showShortToast('Email is required.');
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return ToastUtil.showShortToast('Please enter a valid email address.');
    }
    if (password.isEmpty)
      return ToastUtil.showShortToast('Password is required.');

    final loginModel = await loginRxObj.loginRx(
      email: email,
      password: password,
      rememberMe: _rememberMe ? 1 : 0,
    );

    if (loginModel != null && mounted) {
      final isProfileSelected = loginModel.data?.isProfileSelected ?? false;
      final role = loginModel.data?.user?.role?.toString().toLowerCase() ?? "";

      // Persist profile state for startup routing
      appData.write(kKeyIsProfileSelected, isProfileSelected);
      appData.write(kKeyUserRole, role);

      handleLoginNavigation(context, role, isProfileSelected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/register_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(flex: 2),
                        const LoginHeader(),
                        const Spacer(flex: 3),
                        LoginInputSection(
                          emailController: _emailController,
                          passwordController: _passwordController,
                          obscurePassword: _obscurePassword,
                          onTogglePasswordVisibility: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        RememberForgotSection(
                          rememberMe: _rememberMe,
                          onRememberMeChanged: (val) =>
                              setState(() => _rememberMe = val ?? false),
                        ),
                        const Spacer(flex: 2),
                        LoginButton(onPressed: _handleLogin),
                        const Spacer(flex: 2),
                        const SocialLoginSection(),
                        const Spacer(flex: 3),
                        const RegisterRedirectText(),
                        const Spacer(flex: 2),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
