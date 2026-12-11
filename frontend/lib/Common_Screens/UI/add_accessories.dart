import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/add_accessories_logic.dart';
import '../session_manager.dart';

class AddAccessoriesPage extends StatefulWidget {
  const AddAccessoriesPage({super.key});

  @override
  State<AddAccessoriesPage> createState() => _AddAccessoriesPageState();
}

class _AddAccessoriesPageState extends State<AddAccessoriesPage> {
  late final AddAccessoriesLogic logic;

  final stepTitles = const [
    'Photos',
    'Details',
    'Pricing',
    'Variants',
    'Review',
  ];

  @override
  void initState() {
    super.initState();
    logic = AddAccessoriesLogic();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.white,
    body: SafeArea(
      child: AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Column(
          children: [
            _topBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.accessoriesPageHorizontalPadding,
                  AppDimensions.accessoriesPageTopPadding,
                  AppDimensions.accessoriesPageHorizontalPadding,
                  AppDimensions.accessoriesPageBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(),
                    SizedBox(height: AppDimensions.accessoriesHeroProgressGap),
                    _stepProgress(),
                    SizedBox(height: AppDimensions.accessoriesProgressTopGap),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _stepContent(key: ValueKey(logic.step)),
                    ),
                    SizedBox(height: AppDimensions.accessoriesNavigationTopGap),
                    _navigationButtons(),
                    SizedBox(height: AppDimensions.accessoriesPreviewGap),
                    Center(
                      child: Text(
                        'UI preview only · Backend connection will be added later',
                        style: TextStyle(
                          fontSize: AppDimensions.accessoriesPreviewFontSize,
                          color: Colors.black45,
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
    ),
  );

  Widget _topBar() => Padding(
    padding: EdgeInsets.fromLTRB(
      AppDimensions.accessoriesTopBarLeftPadding,
      AppDimensions.accessoriesTopBarVerticalPadding,
      AppDimensions.accessoriesTopBarRightPadding,
      AppDimensions.accessoriesTopBarVerticalPadding,
    ),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: AppDimensions.accessoriesTopBarIconSize,
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              'Add Accessories',
              style: TextStyle(
                fontSize: AppDimensions.accessoriesTopBarTitleSize,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(width: AppDimensions.accessoriesTopBarTrailingSpace),
      ],
    ),
  );

  Widget _hero() => Container(
    width: double.infinity,
    padding: EdgeInsets.all(AppDimensions.accessoriesHeroPadding),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.accessoriesHeroRadius),
      gradient: const LinearGradient(
        colors: [Color(0xFF800020), Color(0xFF4E1022)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE FINISHING TOUCH',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: AppDimensions.accessoriesHeroEyebrowSize,
                  letterSpacing: AppDimensions.accessoriesHeroLetterSpacing,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: AppDimensions.accessoriesHeroTextGap),
              Text(
                'Little details.\nBig statements.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppDimensions.accessoriesHeroTitleSize,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: AppDimensions.accessoriesHeroTextGap),
              Text(
                'List the pieces that complete the look.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppDimensions.accessoriesHeroSubtitleSize,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.diamond_outlined,
          color: const Color(0xFFD9B86C),
          size: AppDimensions.accessoriesHeroIconSize,
        ),
      ],
    ),
  );

  Widget _stepProgress() => Container(
    padding: EdgeInsets.symmetric(
      horizontal: AppDimensions.accessoriesProgressHorizontalPadding,
      vertical: AppDimensions.accessoriesProgressVerticalPadding,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(
        AppDimensions.accessoriesProgressRadius,
      ),
      border: Border.all(color: AppColors.gold),
    ),
    child: Column(
      children: [
        Row(
          children: List.generate(
            5,
            (i) => Expanded(
              child: Container(
                height: AppDimensions.accessoriesProgressBarHeight,
                margin: EdgeInsets.only(
                  right: i == 4 ? 0 : AppDimensions.accessoriesProgressBarGap,
                ),
                decoration: BoxDecoration(
                  color: i <= logic.step
                      ? AppColors.darkBurgundy
                      : const Color(0xFFECE5E1),
                  borderRadius: BorderRadius.circular(
                    AppDimensions.accessoriesProgressBarRadius,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppDimensions.accessoriesProgressLabelGap),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            5,
            (i) => Text(
              stepTitles[i],
              style: TextStyle(
                fontSize: AppDimensions.accessoriesProgressLabelSize,
                fontWeight: i == logic.step ? FontWeight.w800 : FontWeight.w500,
                color: i == logic.step
                    ? AppColors.darkBurgundy
                    : Colors.black45,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _stepContent({Key? key}) {
    switch (logic.step) {
      case 0:
        return _photosStep(key: key);
      case 1:
        return _detailsStep(key: key);
      case 2:
        return _pricingStep(key: key);
      case 3:
        return _variantsStep(key: key);
      default:
        return _reviewStep(key: key);
    }
  }

  Widget _sectionHeading(String eyebrow, String title, String subtitle) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              color: AppColors.darkBurgundy,
              fontSize: AppDimensions.accessoriesSectionEyebrowSize,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppDimensions.accessoriesSectionEyebrowGap),
          Text(
            title,
            style: TextStyle(
              fontSize: AppDimensions.accessoriesSectionTitleSize,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF292323),
            ),
          ),
          SizedBox(height: AppDimensions.accessoriesSectionTitleGap),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: AppDimensions.accessoriesSectionSubtitleSize,
              color: Colors.black54,
              height: AppDimensions.accessoriesSectionSubtitleLineHeight,
            ),
          ),
        ],
      );

  Widget _photosStep({Key? key}) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionHeading(
        'Step 01 · Visuals',
        'Make it irresistible.',
        'Add clear product photos from different angles. Your first image becomes the cover.',
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      InkWell(
        onTap: logic.photos.length < AddAccessoriesLogic.maxPhotos
            ? logic.pickPhotos
            : null,
        borderRadius: BorderRadius.circular(
          AppDimensions.accessoriesPhotoUploadRadius,
        ),
        child: Container(
          height: AppDimensions.accessoriesPhotoUploadHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.accessoriesPhotoUploadRadius,
            ),
            border: Border.all(color: AppColors.gold),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_a_photo_outlined,
                color: AppColors.darkBurgundy,
                size: AppDimensions.accessoriesPhotoUploadIconSize,
              ),
              SizedBox(height: 10),
              Text(
                'Upload accessory photos',
                style: TextStyle(
                  fontSize: AppDimensions.accessoriesPhotoUploadTitleSize,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Up to 5 images · JPG or PNG',
                style: TextStyle(
                  fontSize: AppDimensions.accessoriesPhotoUploadSubtitleSize,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
      if (logic.photos.isNotEmpty) ...[
        SizedBox(height: AppDimensions.accessoriesPhotoListTopGap),
        SizedBox(
          height: AppDimensions.accessoriesPhotoListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: logic.photos.length,
            separatorBuilder: (_, __) =>
                SizedBox(width: AppDimensions.accessoriesPhotoListGap),
            itemBuilder: (_, i) => Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.accessoriesPhotoThumbnailRadius,
                  ),
                  child: Image.file(
                    logic.photos[i],
                    width: AppDimensions.accessoriesPhotoThumbnailSize,
                    height: AppDimensions.accessoriesPhotoThumbnailSize,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: 2,
                  top: 2,
                  child: GestureDetector(
                    onTap: () => logic.removePhoto(i),
                    child: const CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.close, size: 12, color: Colors.white),
                    ),
                  ),
                ),
                if (i == 0)
                  const Positioned(
                    left: 4,
                    bottom: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.darkBurgundy,
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        child: Text(
                          'COVER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      _hintCard(
        Icons.lightbulb_outline,
        'Photo tip',
        'Use a clean background and show important details such as closures, texture, embellishments and scale.',
      ),
    ],
  );

  Widget _detailsStep({Key? key}) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionHeading(
        'Step 02 · Identity',
        'Tell its story.',
        'Add the details customers need to understand the piece.',
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      _label('Product name', required: true),
      _field(logic.nameController, 'E.g. Pearl embellished potli bag'),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Who is it for?', required: true),
      _choiceChips(
        logic.genders,
        logic.gender,
        (v) => setState(() => logic.gender = v),
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGroupGap),
      _label('Category', required: true),
      _dropdown(
        logic.category,
        'Choose accessory category',
        logic.categories,
        (v) => setState(() {
          logic.category = v;
          logic.subcategory = null;
        }),
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Accessory type', required: true),
      _dropdown(
        logic.subcategory,
        'Choose product type',
        logic.availableSubcategories,
        (v) => setState(() => logic.subcategory = v),
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Brand / Designer'),
      _field(logic.brandController, 'E.g. Attirely Studio'),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Description', required: true),
      _field(
        logic.descriptionController,
        'Describe the design, finish, details and how it can be styled...',
        maxLines: 4,
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Material'),
      _dropdown(
        logic.material,
        'Choose material',
        logic.materials,
        (v) => setState(() => logic.material = v),
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Primary colour'),
      _dropdown(
        logic.colour,
        'Choose colour',
        logic.colours,
        (v) => setState(() => logic.colour = v),
      ),
    ],
  );

  Widget _pricingStep({Key? key}) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionHeading(
        'Step 03 · Rental value',
        'Set your pricing.',
        'Keep the rental amount and refundable deposit clear.',
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      Row(
        children: [
          Expanded(
            child: _priceField(
              'Rental price (₹)',
              logic.rentalPriceController,
              '499',
              required: true,
            ),
          ),
          SizedBox(width: AppDimensions.accessoriesPriceFieldGap),
          Expanded(child: _priceField('MRP (₹)', logic.mrpController, '2499')),
        ],
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGroupGap),
      _label('Refundable security deposit (₹)', required: true),
      _field(
        logic.securityDepositController,
        'E.g. 1000',
        keyboard: TextInputType.number,
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      _hintCard(
        Icons.verified_user_outlined,
        'Deposit clarity',
        'The security deposit is separate from the rental price. You can configure refund and return policies during backend integration.',
      ),
    ],
  );

  Widget _variantsStep({Key? key}) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionHeading(
        'Step 04 · Availability',
        'Make the fit clear.',
        'Add available quantity and any useful size or variant information.',
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      _label('Available quantity', required: true),
      _field(logic.quantityController, '1', keyboard: TextInputType.number),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Size / variant'),
      _dropdown(
        logic.sizeOption,
        'Choose if applicable',
        const [
          'One Size',
          'Adjustable',
          'Small',
          'Medium',
          'Large',
          'Free Size',
          'Multiple Sizes',
          'Not Applicable',
        ],
        (v) => setState(() => logic.sizeOption = v),
      ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _label('Variant notes'),
      _field(
        logic.variantNotesController,
        'E.g. 18-inch strap, adjustable clasp, 6.5 shoe size...',
        maxLines: 3,
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      _hintCard(
        Icons.tune_rounded,
        'Flexible variants',
        'Use this field for shoe sizes, bag dimensions, bracelet length, watch strap size or other category-specific details.',
      ),
    ],
  );

  Widget _reviewStep({Key? key}) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _sectionHeading(
        'Step 05 · Final check',
        'Ready to review.',
        'Check the information below before connecting the publish workflow.',
      ),
      SizedBox(height: AppDimensions.accessoriesSectionContentGap),
      if (logic.photos.isNotEmpty)
        ClipRRect(
          borderRadius: BorderRadius.circular(
            AppDimensions.accessoriesReviewCardRadius,
          ),
          child: Image.file(
            logic.photos.first,
            height: 190,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      SizedBox(height: AppDimensions.accessoriesFieldGap),
      _reviewCard('Product', [
        _reviewRow('Name', _value(logic.nameController.text)),
        _reviewRow('Gender', _value(logic.gender)),
        _reviewRow('Category', _value(logic.category)),
        _reviewRow('Type', _value(logic.subcategory)),
        _reviewRow('Brand', _value(logic.brandController.text)),
        _reviewRow('Material', _value(logic.material)),
        _reviewRow('Colour', _value(logic.colour)),
      ]),
      SizedBox(height: AppDimensions.accessoriesReviewCardGap),
      _reviewCard('Rental pricing', [
        _reviewRow('Rental price', _rupees(logic.rentalPriceController.text)),
        _reviewRow('MRP', _rupees(logic.mrpController.text)),
        _reviewRow(
          'Security deposit',
          _rupees(logic.securityDepositController.text),
        ),
      ]),
      SizedBox(height: AppDimensions.accessoriesReviewCardGap),
      _reviewCard('Availability', [
        _reviewRow('Quantity', _value(logic.quantityController.text)),
        _reviewRow('Size / variant', _value(logic.sizeOption)),
        _reviewRow('Photos', '${logic.photos.length} added'),
      ]),
    ],
  );

  String _value(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Not added' : v.trim();

  String _rupees(String v) => v.trim().isEmpty ? 'Not added' : '₹${v.trim()}';

  Widget _reviewCard(String title, List<Widget> children) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(AppDimensions.accessoriesReviewCardPadding),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.gold),
      borderRadius: BorderRadius.circular(
        AppDimensions.accessoriesReviewCardRadius,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppDimensions.accessoriesPhotoUploadTitleSize,
            fontWeight: FontWeight.w800,
            color: AppColors.darkBurgundy,
          ),
        ),
        SizedBox(height: AppDimensions.accessoriesReviewCardInnerGap),
        ...children,
      ],
    ),
  );

  Widget _reviewRow(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: AppDimensions.accessoriesReviewRowVerticalPadding,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppDimensions.accessoriesReviewRowFontSize,
              color: Colors.black54,
            ),
          ),
        ),
        SizedBox(width: AppDimensions.accessoriesPriceFieldGap),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: AppDimensions.accessoriesChipFontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _navigationButtons() => Row(
    children: [
      if (logic.step > 0)
        Expanded(
          child: OutlinedButton(
            onPressed: logic.isPublishing ? null : logic.previousStep,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.darkBurgundy,
              side: const BorderSide(color: AppColors.darkBurgundy),
              minimumSize: Size(
                0,
                AppDimensions.accessoriesNavigationButtonHeight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppDimensions.accessoriesNavigationButtonRadius,
                ),
              ),
            ),
            child: const Text(
              'Back',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      if (logic.step > 0)
        SizedBox(width: AppDimensions.accessoriesNavigationButtonGap),
      Expanded(
        flex: 2,
        child: ElevatedButton(
          onPressed: logic.isPublishing ? null : _handleNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkBurgundy,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.darkBurgundy.withOpacity(0.6),
            elevation: 0,
            side: const BorderSide(color: AppColors.gold),
            minimumSize: Size(
              0,
              AppDimensions.accessoriesNavigationButtonHeight,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppDimensions.accessoriesNavigationButtonRadius,
              ),
            ),
          ),
          child: logic.isPublishing
              ? SizedBox(
                  height: AppDimensions.accessoriesLoaderSize,
                  width: AppDimensions.accessoriesLoaderSize,
                  child: CircularProgressIndicator(
                    strokeWidth: AppDimensions.accessoriesLoaderStrokeWidth,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      logic.step == 4 ? 'Publish Accessory' : 'Continue',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(width: AppDimensions.accessoriesNavigationIconGap),
                    Icon(
                      logic.step == 4
                          ? Icons.cloud_upload_outlined
                          : Icons.arrow_forward_rounded,
                      size: AppDimensions.accessoriesNavigationIconSize,
                    ),
                  ],
                ),
        ),
      ),
    ],
  );

  Future<void> _handleNext() async {
    if (logic.step == 4) {
      await _publishAccessory();
      return;
    }

    final error = logic.validateStep();

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    logic.nextStep();
  }

  Future<void> _publishAccessory() async {
    final accessToken = SessionManager.getToken();

    if (accessToken == null || accessToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please log in again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final success = await logic.publishAccessory(accessToken: accessToken);

    if (!mounted) return;

    if (success) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppDimensions.accessoriesDialogRadius,
            ),
          ),
          icon: Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: AppDimensions.accessoriesDialogIconSize,
          ),
          title: const Text('Accessory Published!'),
          content: const Text(
            'Your accessory has been successfully added.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, true);
              },
              child: const Text(
                'Done',
                style: TextStyle(
                  color: AppColors.darkBurgundy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(logic.errorMessage ?? 'Failed to publish accessory.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.darkBurgundy,
        ),
      );
    }
  }

  Widget _label(String text, {bool required = false}) => Padding(
    padding: EdgeInsets.only(bottom: AppDimensions.accessoriesLabelBottomGap),
    child: RichText(
      text: TextSpan(
        style: TextStyle(
          color: const Color(0xFF332D2D),
          fontSize: AppDimensions.accessoriesLabelFontSize,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(text: text),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.darkBurgundy),
            ),
        ],
      ),
    ),
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: Colors.black38,
      fontSize: AppDimensions.accessoriesInputHintFontSize,
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(
      horizontal: AppDimensions.accessoriesInputHorizontalPadding,
      vertical: AppDimensions.accessoriesInputVerticalPadding,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.accessoriesInputRadius),
      borderSide: const BorderSide(color: AppColors.gold),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.accessoriesInputRadius),
      borderSide: const BorderSide(color: AppColors.gold),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.accessoriesInputRadius),
      borderSide: BorderSide(
        color: AppColors.darkBurgundy,
        width: AppDimensions.accessoriesInputFocusedBorderWidth,
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType? keyboard,
  }) => TextField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboard,
    style: TextStyle(fontSize: AppDimensions.accessoriesInputFontSize),
    decoration: _decoration(hint),
  );

  Widget _dropdown(
    String? value,
    String hint,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    value: items.contains(value) ? value : null,
    isExpanded: true,
    menuMaxHeight: AppDimensions.accessoriesDropdownMaxHeight,
    decoration: _decoration(''),
    hint: Text(
      hint,
      style: TextStyle(
        fontSize: AppDimensions.accessoriesInputHintFontSize,
        color: Colors.black38,
      ),
    ),
    items: items
        .map(
          (e) => DropdownMenuItem(
            value: e,
            child: Text(
              e,
              style: TextStyle(
                fontSize: AppDimensions.accessoriesInputFontSize,
              ),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );

  Widget _choiceChips(
    List<String> values,
    String? selected,
    ValueChanged<String> onSelected,
  ) => Wrap(
    spacing: AppDimensions.accessoriesChipGap,
    runSpacing: AppDimensions.accessoriesChipRunGap,
    children: values.map((v) {
      final active = selected == v;

      return ChoiceChip(
        label: Text(v),
        selected: active,
        onSelected: (_) => onSelected(v),
        selectedColor: AppColors.darkBurgundy,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: active ? AppColors.darkBurgundy : AppColors.gold,
        ),
        labelStyle: TextStyle(
          color: active ? Colors.white : Colors.black87,
          fontSize: AppDimensions.accessoriesChipFontSize,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            AppDimensions.accessoriesChipRadius,
          ),
        ),
      );
    }).toList(),
  );

  Widget _priceField(
    String label,
    TextEditingController controller,
    String hint, {
    bool required = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label, required: required),
      _field(controller, hint, keyboard: TextInputType.number),
    ],
  );

  Widget _hintCard(IconData icon, String title, String message) => Container(
    padding: EdgeInsets.all(AppDimensions.accessoriesHintCardPadding),
    decoration: BoxDecoration(
      color: const Color(0xFFF3EAE6),
      borderRadius: BorderRadius.circular(
        AppDimensions.accessoriesHintCardRadius,
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.darkBurgundy,
          size: AppDimensions.accessoriesHintIconSize,
        ),
        SizedBox(width: AppDimensions.accessoriesHintIconTextGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: AppDimensions.accessoriesHintTitleSize,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: AppDimensions.accessoriesHintTextGap),
              Text(
                message,
                style: TextStyle(
                  fontSize: AppDimensions.accessoriesHintMessageSize,
                  color: Colors.black54,
                  height: AppDimensions.accessoriesHintMessageLineHeight,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
