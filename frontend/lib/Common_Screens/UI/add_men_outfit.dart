import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/add_men_outfit_logic.dart';

class AddMenOutfitPage extends StatefulWidget {
  const AddMenOutfitPage({super.key});

  @override
  State<AddMenOutfitPage> createState() => _AddMenOutfitPageState();
}

class _AddMenOutfitPageState extends State<AddMenOutfitPage> {
  late final AddMenOutfitLogic logic;

  @override
  void initState() {
    super.initState();
    logic = AddMenOutfitLogic();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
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
                    AppDimensions.kidsPageHorizontalPadding,
                    AppDimensions.kidsPageTopPadding,
                    AppDimensions.kidsPageHorizontalPadding,
                    AppDimensions.kidsPageBottomPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _intro(),
                      SizedBox(height: AppDimensions.h(24)),
                      _sectionTitle(
                        '01',
                        'Product photographs',
                        'Show the fit, fabric and finishing',
                      ),
                      SizedBox(height: AppDimensions.h(12)),
                      _photoPicker(),
                      SizedBox(height: AppDimensions.h(28)),
                      _sectionTitle(
                        '02',
                        'Outfit identity',
                        'Tell customers exactly what you are listing',
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Outfit name', required: true),
                      _field(
                        logic.nameController,
                        'E.g. Ivory embroidered groom sherwani',
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Description', required: true),
                      _field(
                        logic.descriptionController,
                        'Describe the silhouette, detailing, fabric and finish...',
                        maxLines: 4,
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Brand / Designer'),
                      _field(logic.brandController, 'E.g. Attirely Studio'),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Style category', required: true),
                      _dropdown(
                        logic.category,
                        'Choose a category',
                        logic.categories,
                        logic.setCategory,
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Outfit type', required: true),
                      _dropdown(
                        logic.outfitType,
                        'Choose an outfit type',
                        logic.availableOutfitTypes,
                        (v) => setState(() => logic.outfitType = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Occasion', required: true),
                      _dropdown(
                        logic.occasion,
                        'Where would this be worn?',
                        logic.occasions,
                        (v) => setState(() => logic.occasion = v),
                      ),
                      SizedBox(height: AppDimensions.h(28)),
                      _sectionTitle(
                        '03',
                        'The fit & finish',
                        'Details that help customers choose confidently',
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Fit'),
                      _choiceDropdown(
                        logic.fit,
                        'Select fit',
                        logic.fits,
                        (v) => setState(() => logic.fit = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Pattern / detailing'),
                      _choiceDropdown(
                        logic.pattern,
                        'Select pattern',
                        logic.patterns,
                        (v) => setState(() => logic.pattern = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Collar / neckline'),
                      _choiceDropdown(
                        logic.collar,
                        'Select collar style',
                        logic.collars,
                        (v) => setState(() => logic.collar = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Sleeve style'),
                      _choiceDropdown(
                        logic.sleeve,
                        'Select sleeve style',
                        logic.sleeves,
                        (v) => setState(() => logic.sleeve = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Fabric', required: true),
                      _choiceDropdown(
                        logic.material,
                        'Select fabric',
                        logic.materials,
                        (v) => setState(() => logic.material = v),
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Primary colour'),
                      _colorSelector(),
                      SizedBox(height: AppDimensions.h(28)),
                      _sectionTitle(
                        '04',
                        'Size & measurements',
                        'Choose standard sizing or add garment measurements',
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _segmentedSizeMode(),
                      SizedBox(height: AppDimensions.h(16)),
                      if (logic.sizeMode == 'Standard sizes')
                        _standardSizes()
                      else
                        _measurements(),
                      SizedBox(height: AppDimensions.h(28)),
                      _sectionTitle(
                        '05',
                        'Rental pricing',
                        'Keep the rental value and deposit transparent',
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      Row(
                        children: [
                          Expanded(
                            child: _priceField(
                              'Rental price (₹)',
                              logic.rentalPriceController,
                              '2500',
                              required: true,
                            ),
                          ),
                          SizedBox(width: AppDimensions.w(12)),
                          Expanded(
                            child: _priceField(
                              'MRP (₹)',
                              logic.mrpController,
                              '8000',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppDimensions.kidsFieldGap),
                      _label('Refundable security deposit (₹)', required: true),
                      _field(
                        logic.securityDepositController,
                        'E.g. 5000',
                        keyboard: TextInputType.number,
                      ),
                      SizedBox(height: AppDimensions.h(26)),
                      _publishButton(),
                      SizedBox(height: AppDimensions.h(10)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // TOP BAR
  // --------------------------------------------------

  Widget _topBar() => Padding(
    padding: EdgeInsets.fromLTRB(
      AppDimensions.kidsTopBarLeftPadding,
      AppDimensions.kidsTopBarVerticalPadding,
      AppDimensions.kidsTopBarRightPadding,
      AppDimensions.kidsTopBarVerticalPadding,
    ),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: AppDimensions.kidsTopBarIconSize,
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              'Add Men’s Outfit',
              style: TextStyle(
                fontSize: AppDimensions.kidsTopBarTitleSize,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(width: AppDimensions.kidsTopBarTrailingSpace),
      ],
    ),
  );

  // --------------------------------------------------
  // INTRO BANNER
  // --------------------------------------------------

  Widget _intro() => Container(
    width: double.infinity,
    padding: EdgeInsets.all(AppDimensions.kidsHeroPadding),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppDimensions.kidsHeroRadius),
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
                'THE GENTLEMEN’S EDIT',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: AppDimensions.kidsHeroEyebrowSize,
                  letterSpacing: AppDimensions.kidsHeroLetterSpacing,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: AppDimensions.kidsHeroTextGap),
              Text(
                'Make every detail\ncount.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppDimensions.kidsHeroTitleSize,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: AppDimensions.kidsHeroTextGap),
              Text(
                'List occasionwear, everyday essentials and statement looks.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppDimensions.kidsHeroSubtitleSize,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.checkroom_rounded,
          color: const Color(0xFFD9B86C),
          size: AppDimensions.kidsHeroIconSize,
        ),
      ],
    ),
  );

  // --------------------------------------------------
  // SECTION TITLE
  // --------------------------------------------------

  Widget _sectionTitle(String number, String title, String subtitle) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: AppDimensions.kidsSectionNumberSize,
        height: AppDimensions.kidsSectionNumberSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.darkBurgundy.withOpacity(.08),
          borderRadius: BorderRadius.circular(
            AppDimensions.kidsSectionNumberRadius,
          ),
        ),
        child: Text(
          number,
          style: TextStyle(
            color: AppColors.darkBurgundy,
            fontWeight: FontWeight.w800,
            fontSize: AppDimensions.kidsSectionNumberFontSize,
          ),
        ),
      ),
      SizedBox(width: AppDimensions.kidsSectionNumberTextGap),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: AppDimensions.kidsSectionTitleSize,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF292323),
              ),
            ),
            SizedBox(height: AppDimensions.kidsSectionSubtitleGap),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: AppDimensions.kidsSectionSubtitleSize,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // --------------------------------------------------
  // PHOTO PICKER
  // --------------------------------------------------

  Widget _photoPicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        onTap: logic.photos.length < AddMenOutfitLogic.maxPhotos
            ? logic.pickPhotos
            : null,
        borderRadius: BorderRadius.circular(
          AppDimensions.kidsPhotoUploadRadius,
        ),
        child: Container(
          height: AppDimensions.h(126),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.kidsPhotoUploadRadius,
            ),
            border: Border.all(color: AppColors.gold),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                color: AppColors.darkBurgundy,
                size: AppDimensions.kidsPhotoUploadIconSize,
              ),
              SizedBox(height: AppDimensions.kidsPhotoUploadIconGap),
              Text(
                'Add outfit photographs',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.kidsPhotoUploadTitleSize,
                ),
              ),
              SizedBox(height: AppDimensions.kidsPhotoUploadTextGap),
              Text(
                'Upload up to 5 images · JPG or PNG',
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: AppDimensions.kidsPhotoUploadSubtitleSize,
                ),
              ),
            ],
          ),
        ),
      ),
      if (logic.photos.isNotEmpty) ...[
        SizedBox(height: AppDimensions.h(10)),
        SizedBox(
          height: AppDimensions.kidsPhotoListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: logic.photos.length,
            separatorBuilder: (_, __) =>
                SizedBox(width: AppDimensions.kidsPhotoListGap),
            itemBuilder: (_, i) => Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.kidsPhotoThumbnailRadius,
                  ),
                  child: Image.file(
                    logic.photos[i],
                    width: AppDimensions.w(76),
                    height: AppDimensions.h(76),
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: AppDimensions.w(2),
                  top: AppDimensions.h(2),
                  child: GestureDetector(
                    onTap: () => logic.removePhoto(i),
                    child: CircleAvatar(
                      radius: AppDimensions.kidsPhotoRemoveRadius,
                      backgroundColor: Colors.black54,
                      child: Icon(
                        Icons.close,
                        size: AppDimensions.kidsPhotoRemoveIconSize,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (i == 0)
                  Positioned(
                    left: AppDimensions.w(4),
                    bottom: AppDimensions.h(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.darkBurgundy,
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppDimensions.kidsCoverRadius),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.kidsCoverHorizontalPadding,
                          vertical: AppDimensions.kidsCoverVerticalPadding,
                        ),
                        child: Text(
                          'COVER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppDimensions.kidsCoverFontSize,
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
    ],
  );

  // --------------------------------------------------
  // LABEL
  // --------------------------------------------------

  Widget _label(String text, {bool required = false}) => Padding(
    padding: EdgeInsets.only(bottom: AppDimensions.kidsLabelBottomGap),
    child: RichText(
      text: TextSpan(
        style: TextStyle(
          color: const Color(0xFF332D2D),
          fontSize: AppDimensions.kidsLabelFontSize,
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

  // --------------------------------------------------
  // TEXT FIELD
  // --------------------------------------------------

  Widget _field(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType? keyboard,
  }) => TextField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboard,
    style: TextStyle(fontSize: AppDimensions.kidsInputFontSize),
    decoration: _decoration(hint),
  );

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: Colors.black38,
      fontSize: AppDimensions.kidsHintFontSize,
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: EdgeInsets.symmetric(
      horizontal: AppDimensions.kidsInputHorizontalPadding,
      vertical: AppDimensions.kidsInputVerticalPadding,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.kidsInputRadius),
      borderSide: const BorderSide(color: AppColors.gold),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.kidsInputRadius),
      borderSide: const BorderSide(color: AppColors.gold),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimensions.kidsInputRadius),
      borderSide: BorderSide(
        color: AppColors.darkBurgundy,
        width: AppDimensions.kidsInputFocusedBorderWidth,
      ),
    ),
  );

  // --------------------------------------------------
  // DROPDOWN
  // --------------------------------------------------

  Widget _dropdown(
    String? value,
    String hint,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    value: items.contains(value) ? value : null,
    isExpanded: true,
    menuMaxHeight: AppDimensions.h(320),
    decoration: _decoration(''),
    hint: Text(
      hint,
      style: TextStyle(
        fontSize: AppDimensions.kidsHintFontSize,
        color: Colors.black38,
      ),
    ),
    items: items
        .map(
          (e) => DropdownMenuItem(
            value: e,
            child: Text(
              e,
              style: TextStyle(fontSize: AppDimensions.kidsInputFontSize),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );

  Widget _choiceDropdown(
    String? value,
    String hint,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) => _dropdown(value, hint, items, onChanged);

  // --------------------------------------------------
  // COLOUR SELECTOR
  // --------------------------------------------------

  Widget _colorSelector() => InkWell(
    onTap: _showColors,
    borderRadius: BorderRadius.circular(AppDimensions.kidsInputRadius),
    child: Container(
      padding: EdgeInsets.all(AppDimensions.w(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.gold),
        borderRadius: BorderRadius.circular(AppDimensions.kidsInputRadius),
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.w(29),
            height: AppDimensions.h(29),
            decoration: BoxDecoration(
              color: logic.selectedColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black12),
            ),
          ),
          SizedBox(width: AppDimensions.w(11)),
          Expanded(
            child: Text(
              logic.selectedColorName ?? 'Choose colour',
              style: TextStyle(
                fontSize: AppDimensions.kidsHintFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
        ],
      ),
    ),
  );

  // --------------------------------------------------
  // COLOUR PICKER BOTTOM SHEET
  // --------------------------------------------------

  void _showColors() => showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppDimensions.r(22)),
      ),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.w(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose the primary colour',
              style: TextStyle(
                fontSize: AppDimensions.r(17),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: AppDimensions.h(18)),
            Wrap(
              spacing: AppDimensions.w(17),
              runSpacing: AppDimensions.h(17),
              children: logic.colors.map((item) {
                final color = item['color'] as Color;
                final name = item['name'] as String;
                final selected = logic.selectedColorName == name;

                return GestureDetector(
                  onTap: () {
                    logic.setColor(name, color);
                    Navigator.pop(sheetContext);
                  },
                  child: SizedBox(
                    width: AppDimensions.w(64),
                    child: Column(
                      children: [
                        Container(
                          width: AppDimensions.w(38),
                          height: AppDimensions.h(38),
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? AppColors.darkBurgundy
                                  : Colors.black12,
                              width: selected ? 3 : 1,
                            ),
                          ),
                          child: selected
                              ? Icon(
                                  Icons.check,
                                  size: AppDimensions.r(18),
                                  color: color.computeLuminance() > .5
                                      ? Colors.black
                                      : Colors.white,
                                )
                              : null,
                        ),
                        SizedBox(height: AppDimensions.h(5)),
                        Text(
                          name,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: AppDimensions.r(9)),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: AppDimensions.h(10)),
          ],
        ),
      ),
    ),
  );

  // --------------------------------------------------
  // SIZE MODE
  // --------------------------------------------------

  Widget _segmentedSizeMode() => Container(
    padding: EdgeInsets.all(AppDimensions.r(4)),
    decoration: BoxDecoration(
      color: const Color(0xFFF0E9E5),
      borderRadius: BorderRadius.circular(AppDimensions.r(12)),
    ),
    child: Row(
      children: ['Standard sizes', 'Measurements'].map((mode) {
        final active = logic.sizeMode == mode;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => logic.sizeMode = mode),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: AppDimensions.h(11)),
              decoration: BoxDecoration(
                color: active ? AppColors.darkBurgundy : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimensions.r(9)),
              ),
              child: Text(
                mode,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: active ? Colors.white : Colors.black54,
                  fontSize: AppDimensions.r(11),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );

  // --------------------------------------------------
  // STANDARD SIZES
  // --------------------------------------------------

  Widget _standardSizes() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Available sizes',
        style: TextStyle(fontSize: AppDimensions.r(11), color: Colors.black54),
      ),
      SizedBox(height: AppDimensions.h(10)),
      Wrap(
        spacing: AppDimensions.w(9),
        runSpacing: AppDimensions.h(9),
        children: logic.sizes.map((size) {
          final selected = logic.selectedSizes.contains(size);

          return GestureDetector(
            onTap: () => logic.toggleSize(size),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: AppDimensions.w(49),
              height: AppDimensions.h(43),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.darkBurgundy : Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.r(9)),
                border: Border.all(
                  color: selected ? AppColors.darkBurgundy : AppColors.gold,
                ),
              ),
              child: Text(
                size,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontSize: AppDimensions.r(12),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ],
  );

  // --------------------------------------------------
  // MEASUREMENTS
  // --------------------------------------------------

  Widget _measurements() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Enter garment measurements (in inches)',
        style: TextStyle(fontSize: AppDimensions.r(11), color: Colors.black54),
      ),
      SizedBox(height: AppDimensions.h(10)),
      Row(
        children: [
          Expanded(
            child: _measurementField('Chest', logic.chestController, '40'),
          ),
          SizedBox(width: AppDimensions.w(10)),
          Expanded(
            child: _measurementField('Waist', logic.waistController, '34'),
          ),
        ],
      ),
      SizedBox(height: AppDimensions.h(10)),
      Row(
        children: [
          Expanded(
            child: _measurementField(
              'Shoulder',
              logic.shoulderController,
              '18',
            ),
          ),
          SizedBox(width: AppDimensions.w(10)),
          Expanded(
            child: _measurementField(
              'Sleeve length',
              logic.sleeveLengthController,
              '25',
            ),
          ),
        ],
      ),
      SizedBox(height: AppDimensions.h(10)),
      Row(
        children: [
          Expanded(
            child: _measurementField(
              'Garment length',
              logic.garmentLengthController,
              '30',
            ),
          ),
          SizedBox(width: AppDimensions.w(10)),
          Expanded(child: _measurementField('Hip', logic.hipController, '40')),
        ],
      ),
      SizedBox(height: AppDimensions.h(10)),
      _measurementField('Inseam', logic.inseamController, '30'),
    ],
  );

  Widget _measurementField(
    String label,
    TextEditingController c,
    String hint,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: AppDimensions.r(10),
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
      SizedBox(height: AppDimensions.h(6)),
      TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: TextStyle(fontSize: AppDimensions.r(12)),
        decoration: _decoration(hint),
      ),
    ],
  );

  // --------------------------------------------------
  // PRICE FIELD
  // --------------------------------------------------

  Widget _priceField(
    String label,
    TextEditingController c,
    String hint, {
    bool required = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label, required: required),
      _field(c, hint, keyboard: TextInputType.number),
    ],
  );

  // --------------------------------------------------
  // PUBLISH BUTTON
  // --------------------------------------------------

  Widget _publishButton() => SizedBox(
    width: double.infinity,
    height: AppDimensions.h(53),
    child: ElevatedButton(
      onPressed: logic.isPublishing
          ? null
          : () async {
              final error = logic.validate();

              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(error),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              try {
                await logic.publishOutfit();

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Men’s outfit published successfully!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );

                Navigator.pop(context, true);
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkBurgundy,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.darkBurgundy.withOpacity(0.6),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(12)),
        ),
        side: const BorderSide(color: AppColors.gold, width: 1),
      ),
      child: logic.isPublishing
          ? SizedBox(
              height: AppDimensions.kidsLoaderSize,
              width: AppDimensions.kidsLoaderSize,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: AppDimensions.kidsPublishIconSize,
                ),
                SizedBox(width: AppDimensions.kidsPublishIconTextGap),
                Text(
                  'Publish Outfit',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppDimensions.kidsPublishButtonFontSize,
                  ),
                ),
              ],
            ),
    ),
  );
}
