import 'package:flutter/material.dart';

import '../../app_colors.dart';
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

  // // =========================================================
  // // COLORS
  // // =========================================================
  //
  // static const Color AppColors.darkBurgundy = Color(0xFF8E2945);
  // static const Color AppColors.burgundy = Color(0xFFA4536A);
  // static const Color AppColors.AppColors.gold = Color(0xFFE5D6DA);
  // static const Color AppColors.gold = Color(0xFFD4AF37);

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
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppColors.darkBurgundy,
            ),
            SizedBox(width: 10),
            Text(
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
      hintStyle: const TextStyle(
        color: AppColors.burgundy,
        fontSize: 14,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.gold,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.darkBurgundy,
          width: 1.2,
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
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.register,
    );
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
            // =====================================================
            // BACKGROUND
            // =====================================================

            Positioned.fill(
              child: Image.asset(
                'assets/background/login_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // =====================================================
            // CONTENT
            // =====================================================

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  28,
                  45,
                  28,
                  25,
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    // =================================================
                    // LOGO
                    // =================================================

                    Center(
                      child: Image.asset(
                        'assets/logos/burgandy_attirely_logo.png',
                        height: 70,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // =================================================
                    // TITLE
                    // =================================================

                    Center(
                      child: Text(
                        'Welcome to Attirely',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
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

                    const SizedBox(height: 7),

                    // =================================================
                    // SUBTITLE
                    // =================================================

                    Center(
                      child: Text(
                        'Rent your style. Share your wardrobe.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.burgundy,
                          fontSize: 14,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // =================================================
                    // WHO ARE YOU?
                    // =================================================

                    Center(
                      child: Text(
                        'Who are you?',
                        style: const TextStyle(
                          color: AppColors.darkBurgundy,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // =================================================
                    // USER / VENDOR
                    // =================================================

                    Row(
                      children: [
                        Expanded(
                          child: _RoleOption(
                            icon: Icons.person_outline,
                            label: 'User',
                            selected:
                            logic.selectedRole == 'user',
                            onTap: () {
                              setState(() {
                                logic.selectedRole = 'user';
                              });
                            },
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: _RoleOption(
                            icon: Icons.storefront_outlined,
                            label: 'Vendor',
                            selected:
                            logic.selectedRole == 'vendor',
                            onTap: () {
                              setState(() {
                                logic.selectedRole = 'vendor';
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // =================================================
                    // EMAIL
                    // =================================================

                    TextField(
                      controller: logic.emailController,
                      style: const TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: 15,
                      ),
                      keyboardType:
                      TextInputType.emailAddress,
                      textInputAction:
                      TextInputAction.next,
                      decoration:
                      fieldDecoration('Email address'),
                    ),

                    const SizedBox(height: 14),

                    // =================================================
                    // PASSWORD
                    // =================================================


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
                              icon: const Icon(
                                Icons.info_outline,
                                color: AppColors.darkBurgundy,
                                size: 21,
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


                    const SizedBox(height: 25),

                    // =================================================
                    // LOGIN BUTTON
                    // =================================================

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: logic.isLoading
                            ? null
                            : performLogin,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.darkBurgundy,
                          elevation: 0,

                          side: const BorderSide(
                            color: AppColors.gold,
                            width: 1.5,
                          ),

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(18),
                          ),
                        ),

                        child: logic.isLoading
                            ? const SizedBox(
                          height: 22,
                          width: 22,
                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.darkBurgundy,
                          ),
                        )
                            : const Text(
                          'Login',
                          style: TextStyle(
                            color: AppColors.darkBurgundy,
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // =================================================
                    // REGISTER
                    // =================================================

                    Center(
                      child: TextButton(
                        onPressed: goToRegister,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize:
                          MaterialTapTargetSize
                              .shrinkWrap,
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

      borderRadius:
      BorderRadius.circular(16),

      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 180),

        height: 70,

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
          BorderRadius.circular(16),

          border: Border.all(
            color: selected
                ? AppColors.darkBurgundy
                : AppColors.gold,

            width: selected ? 1.5 : 1,
          ),

          boxShadow: selected
              ? [
            BoxShadow(
              color:
              AppColors.gold.withOpacity(0.15),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ]
              : null,
        ),

        child: Row(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              color: AppColors.darkBurgundy,
              size: 23,
            ),

            const SizedBox(width: 9),

            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 15,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            if (selected) ...[
              const SizedBox(width: 7),

              const Icon(
                Icons.check_circle,
                color: AppColors.darkBurgundy,
                size: 17,
              ),
            ],
          ],
        ),
      ),
    );
  }
}