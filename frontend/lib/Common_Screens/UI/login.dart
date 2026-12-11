import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/login_logic.dart';
import '../../app_routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late LoginLogic logic;

  bool showPassword = false;

  @override
  void initState() {
    super.initState();
    logic = LoginLogic();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  // =========================================================
  // PASSWORD INFO POPUP
  // =========================================================

  void showPasswordInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppDimensions.loginPasswordPopupRadius,
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.darkBurgundy),
            SizedBox(width: AppDimensions.loginPopupIconGap),
            const Text(
              'Password Tips',
              style: TextStyle(
                color: AppColors.darkBurgundy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: const Text(
          'Your password must contain at least 6 characters.\n\n'
          'Make it strong by combining letters, numbers and special characters.',
          style: TextStyle(
            color: AppColors.burgundy,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Got it',
              style: TextStyle(
                color: AppColors.darkBurgundy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // INPUT DECORATION
  // =========================================================

  InputDecoration fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.burgundy, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.loginFieldRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.loginFieldRadius),
        borderSide: BorderSide(
          color: AppColors.gold,
          width: AppDimensions.loginFieldBorderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.loginFieldRadius),
        borderSide: BorderSide(
          color: AppColors.darkBurgundy,
          width: AppDimensions.loginFieldFocusedBorderWidth,
        ),
      ),
    );
  }

  // =========================================================
  // LOGIN
  // =========================================================

  void performLogin() {
    setState(() {
      logic.isLoading = true;
    });

    logic.login(context).whenComplete(() {
      if (mounted) {
        setState(() {
          logic.isLoading = false;
        });
      }
    });
  }

  // =========================================================
  // REGISTER
  // =========================================================

  void goToRegister() {
    Navigator.pushReplacementNamed(context, AppRoutes.register);
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! < -300) {
            goToRegister();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // BACKGROUND
            Positioned.fill(
              child: Image.asset(
                'assets/background/login_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // CONTENT
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.loginHorizontalPadding,
                  AppDimensions.loginTopPadding,
                  AppDimensions.loginHorizontalPadding,
                  AppDimensions.loginBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LOGO
                    Center(
                      child: Image.asset(
                        'assets/logos/burgandy_attirely_logo.png',
                        height: AppDimensions.loginLogoHeight,
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginLogoTitleGap),

                    // TITLE
                    const Center(
                      child: Text(
                        'Welcome to Attirely',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.darkBurgundy,
                          fontSize: 29,
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              color: Color(0x22000000),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginTitleSubtitleGap),

                    // SUBTITLE
                    const Center(
                      child: Text(
                        'Rent your style. Share your wardrobe.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.burgundy,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginSubtitleRoleGap),

                    // WHO ARE YOU?
                    const Center(
                      child: Text(
                        'Who are you?',
                        style: TextStyle(
                          color: AppColors.darkBurgundy,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginRoleTitleGap),

                    // USER / VENDOR
                    Row(
                      children: [
                        Expanded(
                          child: _RoleOption(
                            icon: Icons.person_outline,
                            label: 'User',
                            selected: logic.selectedRole == 'user',
                            onTap: () {
                              setState(() {
                                logic.selectedRole = 'user';
                              });
                            },
                          ),
                        ),

                        SizedBox(width: AppDimensions.loginRoleCardGap),

                        Expanded(
                          child: _RoleOption(
                            icon: Icons.storefront_outlined,
                            label: 'Vendor',
                            selected: logic.selectedRole == 'vendor',
                            onTap: () {
                              setState(() {
                                logic.selectedRole = 'vendor';
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppDimensions.loginRoleFieldsGap),

                    // EMAIL
                    TextField(
                      controller: logic.emailController,
                      style: const TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: 15,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: fieldDecoration('Email address'),
                    ),

                    SizedBox(height: AppDimensions.loginFieldGap),

                    // PASSWORD
                    TextField(
                      controller: logic.passwordController,
                      style: const TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: 15,
                      ),
                      obscureText: !showPassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!logic.isLoading) {
                          performLogin();
                        }
                      },
                      decoration: fieldDecoration('Password').copyWith(
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // INFO BUTTON
                            IconButton(
                              tooltip: 'Password requirements',
                              onPressed: showPasswordInfo,
                              icon: Icon(
                                Icons.info_outline,
                                color: AppColors.darkBurgundy,
                                size: AppDimensions.loginPasswordInfoIconSize,
                              ),
                            ),

                            // SHOW / HIDE PASSWORD
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  showPassword = !showPassword;
                                });
                              },
                              icon: Icon(
                                showPassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: AppColors.darkBurgundy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginPasswordButtonGap),

                    // LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: AppDimensions.loginButtonHeight,
                      child: ElevatedButton(
                        onPressed: logic.isLoading ? null : performLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.darkBurgundy,
                          elevation: 0,
                          side: BorderSide(
                            color: AppColors.gold,
                            width: AppDimensions.loginButtonBorderWidth,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.loginButtonRadius,
                            ),
                          ),
                        ),
                        child: logic.isLoading
                            ? SizedBox(
                                height: AppDimensions.loginLoaderSize,
                                width: AppDimensions.loginLoaderSize,
                                child: CircularProgressIndicator(
                                  strokeWidth:
                                      AppDimensions.loginLoaderStrokeWidth,
                                  color: AppColors.darkBurgundy,
                                ),
                              )
                            : const Text(
                                'Login',
                                style: TextStyle(
                                  color: AppColors.darkBurgundy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: AppDimensions.loginButtonRegisterGap),

                    // REGISTER
                    Center(
                      child: TextButton(
                        onPressed: goToRegister,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          "Don't have an account? Register",
                          style: TextStyle(
                            color: AppColors.darkBurgundy,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// ROLE OPTION
// =============================================================

class _RoleOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.loginRoleCardRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: AppDimensions.loginRoleCardHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            AppDimensions.loginRoleCardRadius,
          ),
          border: Border.all(
            color: selected ? AppColors.darkBurgundy : AppColors.gold,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(0.15),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: AppColors.darkBurgundy,
              size: AppDimensions.loginRoleIconSize,
            ),

            SizedBox(width: AppDimensions.loginRoleIconTextGap),

            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            if (selected) ...[
              SizedBox(width: AppDimensions.loginRoleSelectedGap),

              Icon(
                Icons.check_circle,
                color: AppColors.darkBurgundy,
                size: AppDimensions.loginRoleSelectedIconSize,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
