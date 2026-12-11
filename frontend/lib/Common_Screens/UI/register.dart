
import 'package:flutter/material.dart';
import '../Common_Screens/transitions/fade.dart';
import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../app_routes.dart';
import '../UI_Logic/register_logic.dart';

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.darkBurgundy,
              onPrimary: AppColors.cream,
              surface: AppColors.cream,
              onSurface: AppColors.darkBurgundy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      setState(() {
        logic.dateOfBirth = selectedDate;
      });
    }
  }

  // =========================================================
  // PASSWORD INFORMATION
  // =========================================================

  void showPasswordInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppDimensions.registerPasswordPopupRadius,
          ),
          side: const BorderSide(color: AppColors.gold),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppColors.darkBurgundy,
            ),
            SizedBox(
              width: AppDimensions.registerPopupIconGap,
            ),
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
              'Make it strong by combining letters, numbers '
              'and special characters.',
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
  // REGISTRATION
  // =========================================================

  void performRegistration() {
    if (logic.isLoading) return;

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
  }

  // =========================================================
  // LOGIN NAVIGATION WITH FADE TRANSITION
  // =========================================================

  void goToLogin() {
    Navigator.pushReplacement(
      context,
      createFadeRoute(
        AppRoutes.routes[AppRoutes.login]!(context),
      ),
    );
  }

  // =========================================================
  // COMMON INPUT DECORATION
  // =========================================================

  InputDecoration fieldDecoration(
      String hint, {
        IconData? prefixIcon,
        Widget? suffix,
      }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.burgundy,
        fontSize: 14,
      ),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(
        prefixIcon,
        color: AppColors.darkBurgundy,
        size: AppDimensions.registerInputIconSize,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppDimensions.registerFieldHorizontalPadding,
        vertical: AppDimensions.registerDateVerticalPadding,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          AppDimensions.registerFieldRadius,
        ),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          AppDimensions.registerFieldRadius,
        ),
        borderSide: BorderSide(
          color: AppColors.gold,
          width: AppDimensions.registerFieldBorderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          AppDimensions.registerFieldRadius,
        ),
        borderSide: BorderSide(
          color: AppColors.darkBurgundy,
          width: AppDimensions.registerFieldFocusedBorderWidth,
        ),
      ),
    );
  }

  TextStyle get inputTextStyle => const TextStyle(
    color: AppColors.darkBurgundy,
    fontSize: 15,
  );

  // =========================================================
  // COMMON TEXT FIELD
  // =========================================================

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    int maxLines = 1,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      style: inputTextStyle,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      cursorColor: AppColors.burgundy,
      decoration: fieldDecoration(
        hint,
        prefixIcon: icon,
        suffix: suffix,
      ),
    );
  }

  // =========================================================
  // PASSWORD SUFFIX
  // =========================================================

  Widget passwordSuffix({
    required bool visible,
    required VoidCallback onVisibilityTap,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Password requirements',
          onPressed: showPasswordInfo,
          icon: Icon(
            Icons.info_outline,
            color: AppColors.darkBurgundy,
            size: AppDimensions.registerPasswordInfoIconSize,
          ),
        ),
        Container(
          height: 23,
          width: 1,
          color: AppColors.gold,
        ),
        IconButton(
          onPressed: onVisibilityTap,
          icon: Icon(
            visible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: AppColors.darkBurgundy,
          ),
        ),
        const SizedBox(width: 5),
      ],
    );
  }

  // =========================================================
  // SECTION HEADING
  // =========================================================

  Widget sectionHeading(
      String title, {
        String? subtitle,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.darkBurgundy,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            fontFamily: 'serif',
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.burgundy,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  // =========================================================
  // PREMIUM DROPDOWN
  // =========================================================

  Widget buildDropdown({
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      menuMaxHeight: 280,
      alignment: AlignmentDirectional.centerStart,
      borderRadius: BorderRadius.circular(16),
      elevation: 8,
      dropdownColor: AppColors.cream,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.darkBurgundy,
        size: 25,
      ),
      style: inputTextStyle,
      decoration: fieldDecoration(hint).copyWith(
        prefixIcon: const Icon(
          Icons.expand_circle_down_outlined,
          color: AppColors.darkBurgundy,
          size: 21,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.registerFieldHorizontalPadding,
          vertical: AppDimensions.registerDateVerticalPadding,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item.value,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: DefaultTextStyle(
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              child: item.child,
            ),
          ),
        );
      }).toList(),
      selectedItemBuilder: (context) {
        return items.map((item) {
          return Align(
            alignment: Alignment.centerLeft,
            child: DefaultTextStyle(
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              child: item.child,
            ),
          );
        }).toList();
      },
      onChanged: onChanged,
    );
  }

  // =========================================================
  // DATE FIELD
  // =========================================================

  Widget buildDateField() {
    final date = logic.dateOfBirth;

    final dateText = date == null
        ? 'Date of birth'
        : '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';

    return InkWell(
      onTap: selectDateOfBirth,
      borderRadius: BorderRadius.circular(
        AppDimensions.registerFieldRadius,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.registerFieldHorizontalPadding,
          vertical: AppDimensions.registerDateVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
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
                dateText,
                style: TextStyle(
                  color: date == null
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
    );
  }

  // =========================================================
  // STORE SELECTION
  // =========================================================

  Widget buildStoreSelection() {
    return Row(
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
    );
  }

  // =========================================================
  // VENDOR DETAILS
  // =========================================================

  Widget buildVendorDetails() {
    if (logic.hasStore != true) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppDimensions.registerStoreDetailsGap,
        ),
        Container(
          padding: EdgeInsets.all(
            AppDimensions.registerFieldHorizontalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.gold,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              sectionHeading(
                'Store details',
                subtitle:
                'Tell us a little about your rental business.',
              ),
              SizedBox(
                height: AppDimensions.registerStoreFirstFieldGap,
              ),
              buildTextField(
                controller: logic.storeNameController,
                hint: 'Store / Brand name',
                icon: Icons.storefront_outlined,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.businessDescriptionController,
                hint: 'Business description',
                icon: Icons.description_outlined,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildDropdown(
                hint: 'Owner type',
                value: logic.ownerType,
                items: const [
                  DropdownMenuItem(
                    value: 'individual',
                    child: Text('Individual'),
                  ),
                  DropdownMenuItem(
                    value: 'store_owner',
                    child: Text('Store owner'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    logic.ownerType = value;
                  });
                },
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.addressController,
                hint: 'Address',
                icon: Icons.location_on_outlined,
                maxLines: 2,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.cityController,
                hint: 'City',
                icon: Icons.location_city_outlined,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.stateController,
                hint: 'State',
                icon: Icons.map_outlined,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.pincodeController,
                hint: 'Pincode',
                icon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.instagramController,
                hint: 'Instagram username (optional)',
                icon: Icons.camera_alt_outlined,
                keyboardType: TextInputType.url,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.aadhaarController,
                hint: 'Aadhaar number (optional)',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: AppDimensions.registerFieldGap),
              buildTextField(
                controller: logic.panController,
                hint: 'PAN number (optional)',
                icon: Icons.credit_card_outlined,
              ),
            ],
          ),
        ),
      ],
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          // FULL-SCREEN BACKGROUND
          Image.asset(
            'assets/background/splash_background2_blur.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),

          // SUBTLE BURGUNDY OVERLAY
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.darkBurgundy.withOpacity(0.08),
                  Colors.transparent,
                  AppColors.darkBurgundy.withOpacity(0.20),
                ],
              ),
            ),
          ),

          // REGISTER CONTENT
          SafeArea(
            top: true,
            left: true,
            right: false,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 650;

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,

                  // ONLY TOP AND LEFT OUTER SPACING.
                  // RIGHT AND BOTTOM EXTEND TO SCREEN EDGES.
                  padding: EdgeInsets.fromLTRB(
                    AppDimensions.registerHorizontalPadding,
                    AppDimensions.registerTopPadding,
                    0,
                    0,
                  ),

                  child: Align(
                    alignment: Alignment.topLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 650,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.cream,

                          // TOP-LEFT CORNER RETAINS THE FLOATING LOOK.
                          // RIGHT AND BOTTOM EDGES ARE FLUSH.
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(34),
                            topRight: Radius.zero,
                            bottomLeft: Radius.zero,
                            bottomRight: Radius.zero,
                          ),

                          // Only the top and left edges are outlined.
                          border: const Border(
                            top: BorderSide(
                              color: AppColors.gold,
                              width: 1.4,
                            ),
                            left: BorderSide(
                              color: AppColors.gold,
                              width: 1.4,
                            ),
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 22,
                              offset: const Offset(3, 5),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 38 : 21,
                          vertical: 29,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                          children: [
                            // LOTUS LOGO
                            Center(
                              child: Image.asset(
                                'assets/logos/burgandy_attirely_logo.png',
                                height:
                                AppDimensions.registerLogoHeight,
                                fit: BoxFit.contain,
                              ),
                            ),

                            SizedBox(
                              height:
                              AppDimensions.registerLogoTitleGap,
                            ),

                            // TITLE
                            const Text(
                              'Create your account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.darkBurgundy,
                                fontSize: 29,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'serif',
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerTitleSubtitleGap,
                            ),

                            // SUBTITLE
                            const Text(
                              'Join Attirely and Rent your style.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.burgundy,
                                fontSize: 14,
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerSubtitleFieldsGap,
                            ),

                            // DECORATIVE DIVIDER
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(
                                    color: AppColors.gold,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.gold,
                                    size: 18,
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            // PERSONAL INFORMATION
                            sectionHeading(
                              'Personal information',
                              subtitle:
                              'A few details to get you started.',
                            ),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildTextField(
                              controller: logic.fullNameController,
                              hint: 'Full name',
                              icon: Icons.person_outline,
                              textInputAction: TextInputAction.next,
                            ),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildTextField(
                              controller: logic.phoneNumberController,
                              hint: 'Phone number',
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                            ),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildTextField(
                              controller: logic.emailController,
                              hint: 'Email address',
                              icon: Icons.mail_outline,
                              keyboardType:
                              TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerStoreQuestionGap,
                            ),

                            // ACCOUNT SECURITY
                            sectionHeading('Account security'),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildTextField(
                              controller: logic.passwordController,
                              hint: 'Password',
                              icon: Icons.lock_outline,
                              obscureText: !showPassword,
                              textInputAction: TextInputAction.next,
                              suffix: passwordSuffix(
                                visible: showPassword,
                                onVisibilityTap: () {
                                  setState(() {
                                    showPassword = !showPassword;
                                  });
                                },
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildTextField(
                              controller:
                              logic.confirmPasswordController,
                              hint: 'Confirm password',
                              icon: Icons.lock_reset_outlined,
                              obscureText: !showConfirmPassword,
                              textInputAction: TextInputAction.next,
                              suffix: passwordSuffix(
                                visible: showConfirmPassword,
                                onVisibilityTap: () {
                                  setState(() {
                                    showConfirmPassword =
                                    !showConfirmPassword;
                                  });
                                },
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerStoreQuestionGap,
                            ),

                            // PERSONAL DETAILS
                            sectionHeading('A little more about you'),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildDateField(),

                            SizedBox(
                              height: AppDimensions.registerFieldGap,
                            ),

                            buildDropdown(
                              hint: 'Gender',
                              value: logic.gender,
                              items: const [
                                DropdownMenuItem(
                                  value: 'Female',
                                  child: Text('Female'),
                                ),
                                DropdownMenuItem(
                                  value: 'Male',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'Other',
                                  child: Text('Other'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  logic.gender = value;
                                });
                              },
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerStoreQuestionGap,
                            ),

                            // STORE QUESTION
                            sectionHeading(
                              'Do you have a store?',
                              subtitle:
                              'Register your store to showcase your collections.',
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerStoreOptionTopGap,
                            ),

                            buildStoreSelection(),

                            // CONDITIONAL VENDOR DETAILS
                            buildVendorDetails(),

                            SizedBox(
                              height: AppDimensions
                                  .registerFormBottomGap,
                            ),

                            // CREATE ACCOUNT BUTTON
                            SizedBox(
                              width: double.infinity,
                              height:
                              AppDimensions.registerButtonHeight,
                              child: ElevatedButton(
                                onPressed: logic.isLoading
                                    ? null
                                    : performRegistration,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                  AppColors.darkBurgundy,
                                  foregroundColor: AppColors.cream,
                                  disabledBackgroundColor:
                                  AppColors.darkBurgundy
                                      .withOpacity(0.65),
                                  elevation: 3,
                                  side: BorderSide(
                                    color: AppColors.gold,
                                    width: AppDimensions
                                        .registerButtonBorderWidth,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(
                                      AppDimensions
                                          .registerButtonRadius,
                                    ),
                                  ),
                                ),
                                child: logic.isLoading
                                    ? SizedBox(
                                  height: AppDimensions
                                      .registerLoaderSize,
                                  width: AppDimensions
                                      .registerLoaderSize,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: AppDimensions
                                        .registerLoaderStrokeWidth,
                                    color: AppColors.cream,
                                  ),
                                )
                                    : const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    color: AppColors.cream,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(
                              height: AppDimensions
                                  .registerButtonLoginGap,
                            ),

                            // LOGIN NAVIGATION
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  const Text(
                                    'Already have an account? ',
                                    style: TextStyle(
                                      color: AppColors.darkBurgundy,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: goToLogin,
                                    child: const Text(
                                      'Login',
                                      style: TextStyle(
                                        color: AppColors.burgundy,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        decoration:
                                        TextDecoration.underline,
                                        decorationColor: AppColors.gold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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
        duration: const Duration(milliseconds: 200),
        height: AppDimensions.registerStoreOptionHeight,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withOpacity(0.25)
              : AppColors.white,
          borderRadius: BorderRadius.circular(
            AppDimensions.registerStoreOptionRadius,
          ),
          border: Border.all(
            color: selected
                ? AppColors.darkBurgundy
                : AppColors.gold,
            width: selected ? 1.5 : 1,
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
            SizedBox(
              width:
              AppDimensions.registerStoreOptionIconTextGap,
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.check_circle,
                color: AppColors.burgundy,
                size: 16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
