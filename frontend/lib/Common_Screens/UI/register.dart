import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/register_logic.dart';
import '../../app_routes.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late RegisterLogic logic;

  bool showPassword = false;
  bool showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    logic = RegisterLogic();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  // =========================================================
  // DATE OF BIRTH
  // =========================================================

  Future<void> selectDateOfBirth() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      setState(() {
        logic.dateOfBirth = selectedDate;
      });
    }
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
        borderRadius: BorderRadius.circular(AppDimensions.registerFieldRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.registerFieldRadius),
        borderSide: BorderSide(
          color: AppColors.gold,
          width: AppDimensions.registerFieldBorderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.registerFieldRadius),
        borderSide: BorderSide(
          color: AppColors.darkBurgundy,
          width: AppDimensions.registerFieldFocusedBorderWidth,
        ),
      ),
    );
  }

  // =========================================================
  // INPUT TEXT STYLE
  // =========================================================

  TextStyle get inputTextStyle =>
      const TextStyle(color: AppColors.darkBurgundy, fontSize: 15);

  // =========================================================
  // MAIN TEXT STYLE
  // =========================================================

  TextStyle get shadowTextStyle => const TextStyle(
    color: AppColors.darkBurgundy,
    shadows: [
      Shadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 1)),
    ],
  );

  // =========================================================
  // PASSWORD INFO
  // =========================================================

  void showPasswordInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppDimensions.registerPasswordPopupRadius,
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.darkBurgundy),
            SizedBox(width: AppDimensions.registerPopupIconGap),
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
  // GO TO LOGIN
  // =========================================================

  void goToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null &&
              details.primaryVelocity! > 300) {
            goToLogin();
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

            // REGISTER CONTENT
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppDimensions.registerHorizontalPadding,
                        AppDimensions.registerTopPadding,
                        AppDimensions.registerHorizontalPadding,
                        AppDimensions.registerContentBottomPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // LOGO
                          Center(
                            child: Image.asset(
                              'assets/logos/burgandy_attirely_logo.png',
                              height: AppDimensions.registerLogoHeight,
                            ),
                          ),

                          SizedBox(height: AppDimensions.registerLogoTitleGap),

                          // TITLE
                          Center(
                            child: Text(
                              'Create your account',
                              textAlign: TextAlign.center,
                              style: shadowTextStyle.copyWith(
                                fontSize: 29,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),

                          SizedBox(
                            height: AppDimensions.registerTitleSubtitleGap,
                          ),

                          // SUBTITLE
                          const Center(
                            child: Text(
                              'Join Attirely and Rent your style.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.burgundy,
                                fontSize: 14,
                              ),
                            ),
                          ),

                          SizedBox(
                            height: AppDimensions.registerSubtitleFieldsGap,
                          ),

                          // FULL NAME
                          TextField(
                            controller: logic.fullNameController,
                            style: inputTextStyle,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration('Full name'),
                          ),

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // PHONE NUMBER
                          TextField(
                            controller: logic.phoneNumberController,
                            style: inputTextStyle,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration('Phone number')
                                .copyWith(
                                  prefixIcon: Icon(
                                    Icons.phone_outlined,
                                    color: AppColors.darkBurgundy,
                                    size: AppDimensions.registerInputIconSize,
                                  ),
                                ),
                          ),

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // EMAIL
                          TextField(
                            controller: logic.emailController,
                            style: inputTextStyle,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration('Email address'),
                          ),

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // PASSWORD
                          TextField(
                            controller: logic.passwordController,
                            style: inputTextStyle,
                            obscureText: !showPassword,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration('Password').copyWith(
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Password requirements',
                                    onPressed: showPasswordInfo,
                                    icon: Icon(
                                      Icons.info_outline,
                                      color: AppColors.darkBurgundy,
                                      size: AppDimensions
                                          .registerPasswordInfoIconSize,
                                    ),
                                  ),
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

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // CONFIRM PASSWORD
                          TextField(
                            controller: logic.confirmPasswordController,
                            style: inputTextStyle,
                            obscureText: !showConfirmPassword,
                            textInputAction: TextInputAction.next,
                            decoration: fieldDecoration('Confirm password')
                                .copyWith(
                                  suffixIcon: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Password requirements',
                                        onPressed: showPasswordInfo,
                                        icon: Icon(
                                          Icons.info_outline,
                                          color: AppColors.darkBurgundy,
                                          size: AppDimensions
                                              .registerPasswordInfoIconSize,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          setState(() {
                                            showConfirmPassword =
                                                !showConfirmPassword;
                                          });
                                        },
                                        icon: Icon(
                                          showConfirmPassword
                                              ? Icons.visibility
                                              : Icons.visibility_off,
                                          color: AppColors.darkBurgundy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          ),

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // DATE OF BIRTH
                          InkWell(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.registerFieldRadius,
                            ),
                            onTap: selectDateOfBirth,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: AppDimensions
                                    .registerFieldHorizontalPadding,
                                vertical:
                                    AppDimensions.registerDateVerticalPadding,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.registerFieldRadius,
                                ),
                                border: Border.all(
                                  color: AppColors.gold,
                                  width: AppDimensions.registerFieldBorderWidth,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      logic.dateOfBirth == null
                                          ? 'Date of birth'
                                          : '${logic.dateOfBirth!.day.toString().padLeft(2, '0')}/'
                                                '${logic.dateOfBirth!.month.toString().padLeft(2, '0')}/'
                                                '${logic.dateOfBirth!.year}',
                                      style: TextStyle(
                                        color: logic.dateOfBirth == null
                                            ? AppColors.burgundy
                                            : AppColors.darkBurgundy,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    color: AppColors.darkBurgundy,
                                    size: AppDimensions.registerInputIconSize,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: AppDimensions.registerFieldGap),

                          // GENDER
                          DropdownButtonFormField<String>(
                            value: logic.gender,
                            dropdownColor: Colors.white,
                            style: const TextStyle(
                              color: AppColors.darkBurgundy,
                              fontSize: 15,
                            ),
                            decoration: fieldDecoration('Gender'),
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.darkBurgundy,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Female',
                                child: Text(
                                  'Female',
                                  style: TextStyle(
                                    color: AppColors.darkBurgundy,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Male',
                                child: Text(
                                  'Male',
                                  style: TextStyle(
                                    color: AppColors.darkBurgundy,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Other',
                                child: Text(
                                  'Other',
                                  style: TextStyle(
                                    color: AppColors.darkBurgundy,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                logic.gender = value;
                              });
                            },
                          ),

                          SizedBox(
                            height: AppDimensions.registerStoreQuestionGap,
                          ),

                          // STORE QUESTION
                          Text(
                            'Do you have a store?',
                            style: shadowTextStyle.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(
                            height: AppDimensions.registerStoreOptionTopGap,
                          ),

                          Row(
                            children: [
                              Expanded(
                                child: _StoreOption(
                                  label: 'Yes',
                                  selected: logic.hasStore == true,
                                  onTap: () {
                                    setState(() {
                                      logic.hasStore = true;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(
                                width: AppDimensions.registerStoreOptionGap,
                              ),
                              Expanded(
                                child: _StoreOption(
                                  label: 'No',
                                  selected: logic.hasStore == false,
                                  onTap: () {
                                    setState(() {
                                      logic.hasStore = false;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          // VENDOR DETAILS
                          if (logic.hasStore == true) ...[
                            SizedBox(
                              height: AppDimensions.registerStoreDetailsGap,
                            ),

                            Text(
                              'Store details',
                              style: shadowTextStyle.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions.registerStoreDescriptionGap,
                            ),

                            const Text(
                              'Tell us a little about your rental business.',
                              style: TextStyle(
                                color: AppColors.burgundy,
                                fontSize: 13,
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions.registerStoreFirstFieldGap,
                            ),

                            // STORE NAME
                            TextField(
                              controller: logic.storeNameController,
                              style: inputTextStyle,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('Store / Brand name'),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // BUSINESS DESCRIPTION
                            TextField(
                              controller: logic.businessDescriptionController,
                              style: inputTextStyle,
                              maxLines: 3,
                              textInputAction: TextInputAction.newline,
                              decoration: fieldDecoration(
                                'Business description',
                              ),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // OWNER TYPE
                            DropdownButtonFormField<String>(
                              value: logic.ownerType,
                              dropdownColor: Colors.white,
                              style: const TextStyle(
                                color: AppColors.darkBurgundy,
                                fontSize: 15,
                              ),
                              decoration: fieldDecoration('Owner type'),
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.darkBurgundy,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'individual',
                                  child: Text(
                                    'Individual',
                                    style: TextStyle(
                                      color: AppColors.darkBurgundy,
                                    ),
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'store_owner',
                                  child: Text(
                                    'Store owner',
                                    style: TextStyle(
                                      color: AppColors.darkBurgundy,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  logic.ownerType = value;
                                });
                              },
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // ADDRESS
                            TextField(
                              controller: logic.addressController,
                              style: inputTextStyle,
                              maxLines: 2,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('Address'),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // CITY
                            TextField(
                              controller: logic.cityController,
                              style: inputTextStyle,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('City'),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // STATE
                            TextField(
                              controller: logic.stateController,
                              style: inputTextStyle,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('State'),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // PINCODE
                            TextField(
                              controller: logic.pincodeController,
                              style: inputTextStyle,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration('Pincode'),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // INSTAGRAM
                            TextField(
                              controller: logic.instagramController,
                              style: inputTextStyle,
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration(
                                'Instagram username (optional)',
                              ),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // AADHAAR
                            TextField(
                              controller: logic.aadhaarController,
                              style: inputTextStyle,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: fieldDecoration(
                                'Aadhaar number (optional)',
                              ),
                            ),

                            SizedBox(height: AppDimensions.registerFieldGap),

                            // PAN
                            TextField(
                              controller: logic.panController,
                              style: inputTextStyle,
                              textInputAction: TextInputAction.done,
                              decoration: fieldDecoration(
                                'PAN number (optional)',
                              ),
                            ),
                          ],

                          SizedBox(height: AppDimensions.registerFormBottomGap),
                        ],
                      ),
                    ),
                  ),

                  // FIXED BOTTOM SECTION
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppDimensions.registerBottomHorizontalPadding,
                      AppDimensions.registerBottomTopPadding,
                      AppDimensions.registerBottomHorizontalPadding,
                      AppDimensions.registerBottomPadding,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: AppDimensions.registerButtonHeight,
                          child: ElevatedButton(
                            onPressed: logic.isLoading
                                ? null
                                : () {
                                    setState(() {
                                      logic.isLoading = true;
                                    });

                                    logic.register(context).whenComplete(() {
                                      if (mounted) {
                                        setState(() {
                                          logic.isLoading = false;
                                        });
                                      }
                                    });
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.darkBurgundy,
                              elevation: 0,
                              side: BorderSide(
                                color: AppColors.gold,
                                width: AppDimensions.registerButtonBorderWidth,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.registerButtonRadius,
                                ),
                              ),
                            ),
                            child: logic.isLoading
                                ? SizedBox(
                                    height: AppDimensions.registerLoaderSize,
                                    width: AppDimensions.registerLoaderSize,
                                    child: CircularProgressIndicator(
                                      strokeWidth: AppDimensions
                                          .registerLoaderStrokeWidth,
                                      color: AppColors.darkBurgundy,
                                    ),
                                  )
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      color: AppColors.darkBurgundy,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        SizedBox(height: AppDimensions.registerButtonLoginGap),

                        Center(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: goToLogin,
                            child: const Text(
                              'Already have an account? Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.darkBurgundy),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// STORE OPTION
// =============================================================

class _StoreOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StoreOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        AppDimensions.registerStoreOptionRadius,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: AppDimensions.registerStoreOptionHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            AppDimensions.registerStoreOptionRadius,
          ),
          border: Border.all(
            color: selected ? AppColors.darkBurgundy : AppColors.gold,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: AppColors.darkBurgundy,
              size: AppDimensions.registerStoreOptionIconSize,
            ),
            SizedBox(width: AppDimensions.registerStoreOptionIconTextGap),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
