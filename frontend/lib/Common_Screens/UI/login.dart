
import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../app_routes.dart';
import '../UI_Logic/login_logic.dart';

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
  // PASSWORD INFORMATION POPUP
  // =========================================================

  void showPasswordInfo() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.gold),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.darkBurgundy,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Password Tips',
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Your password must contain at least 6 characters.\n\n'
                    'Make it strong by combining letters, numbers '
                    'and special characters.',
                style: TextStyle(
                  color: AppColors.burgundy,
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Got it',
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // LOGIN
  // =========================================================

  void performLogin() {
    if (logic.isLoading) return;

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
  // MAIN SCREEN
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBurgundy,
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final isTablet = width >= 600;
          final isDesktop = width >= 900;

          final horizontalPadding = isDesktop
              ? 50.0
              : isTablet
              ? 55.0
              : 14.0;

          final topSpacing = height *
              (isDesktop ? 0.19 : isTablet ? 0.21 : 0.235);

          return Stack(
            fit: StackFit.expand,
            children: [
              // BACKGROUND
              Image.asset(
                'assets/background/splash_background2_blur.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),

              // SUBTLE OVERLAY
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.darkBurgundy.withOpacity(0.05),
                      AppColors.darkBurgundy.withOpacity(0.15),
                    ],
                  ),
                ),
              ),

              // LOGIN CONTENT
              SafeArea(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    topSpacing,
                    horizontalPadding,
                    25,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 850 : 650,
                      ),
                      child: _buildLoginCard(
                        compact: !isTablet,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // =========================================================
  // ASYMMETRIC LOGIN CARD
  // =========================================================

  Widget _buildLoginCard({required bool compact}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(34),
          topRight: Radius.circular(105),
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(34),
        ),
        border: Border.all(
          color: AppColors.gold,
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.20),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.gold.withOpacity(0.10),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 22 : 48,
          vertical: compact ? 30 : 42,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // GOLD DECORATIVE DIVIDER
            _buildGoldDivider(),

            SizedBox(height: compact ? 21 : 28),

            // TITLE
            Text(
              'Welcome to Attirely',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: compact ? 29 : 39,
                fontWeight: FontWeight.w400,
                fontFamily: 'serif',
                letterSpacing: -0.8,
              ),
            ),

            const SizedBox(height: 9),

            // SUBTITLE
            Text(
              'Rent your style. Share your wardrobe.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.burgundy,
                fontSize: compact ? 14 : 16,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.1,
              ),
            ),

            SizedBox(height: compact ? 28 : 35),

            // WHO ARE YOU?
            const Text(
              'Who are you?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 19,
                fontWeight: FontWeight.w600,
                fontFamily: 'serif',
              ),
            ),

            const SizedBox(height: 17),

            // USER / VENDOR SELECTION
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
                const SizedBox(width: 12),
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

            SizedBox(height: compact ? 24 : 30),

            // EMAIL FIELD
            _buildInputField(
              controller: logic.emailController,
              hint: 'Email address',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),

            const SizedBox(height: 15),

            // PASSWORD FIELD
            _buildInputField(
              controller: logic.passwordController,
              hint: 'Password',
              icon: Icons.lock_outline_rounded,
              obscureText: !showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!logic.isLoading) {
                  performLogin();
                }
              },
              suffix: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Password requirements',
                    onPressed: showPasswordInfo,
                    icon: const Icon(
                      Icons.info_outline,
                      color: AppColors.darkBurgundy,
                      size: 20,
                    ),
                  ),
                  Container(
                    height: 23,
                    width: 1,
                    color: AppColors.gold,
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                    icon: Icon(
                      showPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.darkBurgundy,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
              ),
            ),

            SizedBox(height: compact ? 26 : 32),

            // LOGIN BUTTON
            SizedBox(
              height: 58,
              child: ElevatedButton(
                onPressed: logic.isLoading ? null : performLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.burgundy,
                  disabledBackgroundColor:
                  AppColors.burgundy.withOpacity(0.65),
                  foregroundColor: AppColors.cream,
                  elevation: 4,
                  shadowColor:
                  AppColors.burgundy.withOpacity(0.30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                    side: const BorderSide(
                      color: AppColors.gold,
                      width: 1.4,
                    ),
                  ),
                ),
                child: logic.isLoading
                    ? const SizedBox(
                  height: 23,
                  width: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.cream,
                  ),
                )
                    : const Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 17,
                    color: AppColors.cream,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // REGISTER
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontSize: 13.5,
                    ),
                  ),
                  GestureDetector(
                    onTap: goToRegister,
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        color: AppColors.burgundy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 7),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GOLD DIVIDER
  // =========================================================

  Widget _buildGoldDivider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: AppColors.gold,
            thickness: 1,
          ),
        ),
        const SizedBox(width: 12),
        const Icon(
          Icons.auto_awesome,
          color: AppColors.gold,
          size: 18,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Divider(
            color: AppColors.gold,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // INPUT FIELD
  // =========================================================

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffix,
    Function(String)? onSubmitted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gold,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: AppColors.darkBurgundy,
          fontSize: 15,
        ),
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        onSubmitted: onSubmitted,
        cursorColor: AppColors.burgundy,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: AppColors.burgundy.withOpacity(0.70),
            fontSize: 14,
          ),
          prefixIcon: Icon(
            icon,
            color: AppColors.darkBurgundy,
            size: 21,
          ),
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppColors.darkBurgundy,
              width: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// USER / VENDOR ROLE OPTION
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      height: 61,
      decoration: BoxDecoration(
        color: selected
            ? AppColors.gold.withOpacity(0.25)
            : AppColors.cream,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: selected
              ? AppColors.darkBurgundy
              : AppColors.gold,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? [
          BoxShadow(
            color: AppColors.burgundy.withOpacity(0.08),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.darkBurgundy,
                size: 21,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkBurgundy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.check_circle,
                  color: AppColors.burgundy,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
