import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/add_kid_outfit_logic.dart';

class AddKidsOutfitPage extends StatefulWidget {
  const AddKidsOutfitPage({super.key});

  @override
  State<AddKidsOutfitPage> createState() => _AddKidsOutfitPageState();
}

class _AddKidsOutfitPageState extends State<AddKidsOutfitPage> {
  late final AddKidsOutfitLogic logic;

  @override
  void initState() {
    super.initState();
    logic = AddKidsOutfitLogic();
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
          builder: (context, _) {
            return Column(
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
                        _hero(),

                        SizedBox(height: AppDimensions.kidsHeroSectionGap),

                        _sectionTitle(
                          '01',
                          'Little looks, lovely memories.',
                          'Upload clear pictures of the outfit',
                        ),

                        SizedBox(height: AppDimensions.kidsSectionContentGap),
                        _photoPicker(),

                        SizedBox(height: AppDimensions.kidsSectionGap),

                        _sectionTitle(
                          '02',
                          'Outfit identity',
                          'Tell us about this little look',
                        ),

                        SizedBox(height: AppDimensions.kidsSectionContentGap),

                        _label('Outfit name', required: true),
                        _field(
                          logic.nameController,
                          'E.g. Floral princess frock',
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Description', required: true),
                        _field(
                          logic.descriptionController,
                          'Describe the outfit, fabric and detailing...',
                          maxLines: 4,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Brand / Designer'),
                        _field(logic.brandController, 'E.g. Attirely Kids'),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Collection for', required: true),
                        _dropdown(
                          logic.selectedGender,
                          'Select collection',
                          logic.genders,
                          logic.setGender,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Age group', required: true),
                        _dropdown(
                          logic.selectedAge,
                          'Select age group',
                          logic.ages,
                          logic.setAge,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Style category', required: true),
                        _dropdown(
                          logic.selectedCategory,
                          'Select category',
                          logic.categories,
                          logic.setCategory,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Occasion', required: true),
                        _dropdown(
                          logic.selectedOccasion,
                          'Select occasion',
                          logic.occasions,
                          logic.setOccasion,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Material'),
                        _dropdown(
                          logic.selectedMaterial,
                          'Select material',
                          logic.materials,
                          logic.setMaterial,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('Available size', required: true),
                        _dropdown(
                          logic.selectedSize,
                          'Select size',
                          logic.sizes,
                          logic.setSize,
                        ),

                        SizedBox(height: AppDimensions.kidsSectionGap),

                        _sectionTitle(
                          '03',
                          'Rental & pricing',
                          'Set the rental price and refundable deposit',
                        ),

                        SizedBox(height: AppDimensions.kidsSectionContentGap),

                        _label('Rental price (₹)', required: true),
                        _field(
                          logic.rentalController,
                          'E.g. 750',
                          keyboard: TextInputType.number,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label('MRP (₹)'),
                        _field(
                          logic.mrpController,
                          'E.g. 3500',
                          keyboard: TextInputType.number,
                        ),

                        SizedBox(height: AppDimensions.kidsFieldGap),

                        _label(
                          'Refundable security deposit (₹)',
                          required: true,
                        ),
                        _field(
                          logic.depositController,
                          'E.g. 1500',
                          keyboard: TextInputType.number,
                        ),

                        SizedBox(height: AppDimensions.kidsPublishTopGap),

                        _publishButton(),

                        SizedBox(height: AppDimensions.kidsFooterTopGap),

                        Center(
                          child: Text(
                            'Attirely Kids Collection',
                            style: TextStyle(
                              color: Colors.black45,
                              fontSize: AppDimensions.kidsFooterFontSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Top navigation
  Widget _topBar() {
    return Padding(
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
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: AppDimensions.kidsTopBarIconButtonSize,
              minHeight: AppDimensions.kidsTopBarIconButtonSize,
            ),
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.darkBurgundy,
              size: AppDimensions.kidsTopBarIconSize,
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Add Kids Outfit',
                style: TextStyle(
                  color: AppColors.darkBurgundy,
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
  }

  // Hero banner
  Widget _hero() {
    return Container(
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
                  'THE LITTLE EDIT',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: AppDimensions.kidsHeroEyebrowSize,
                    letterSpacing: AppDimensions.kidsHeroLetterSpacing,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: AppDimensions.kidsHeroTextGap),
                Text(
                  'Little outfits.\nBig memories.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: AppDimensions.kidsHeroTitleSize,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppDimensions.kidsHeroSubtitleGap),
                Text(
                  'Beautiful looks for every little celebration.',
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
            Icons.child_care_outlined,
            color: AppColors.gold,
            size: AppDimensions.kidsHeroIconSize,
          ),
        ],
      ),
    );
  }

  // Section heading
  Widget _sectionTitle(String number, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppDimensions.kidsSectionNumberSize,
          height: AppDimensions.kidsSectionNumberSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.darkBurgundy.withValues(alpha: 0.08),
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
  }

  // Photo upload
  Widget _photoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: logic.photos.length < AddKidsOutfitLogic.maxPhotos
              ? logic.pickPhotos
              : null,
          borderRadius: BorderRadius.circular(
            AppDimensions.kidsPhotoUploadRadius,
          ),
          child: Container(
            height: AppDimensions.kidsPhotoUploadHeight,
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
                  'Upload kids outfit photos',
                  style: TextStyle(
                    fontSize: AppDimensions.kidsPhotoUploadTitleSize,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: AppDimensions.kidsPhotoUploadTextGap),
                Text(
                  'Up to 5 images · JPG or PNG',
                  style: TextStyle(
                    fontSize: AppDimensions.kidsPhotoUploadSubtitleSize,
                    color: Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (logic.photos.isNotEmpty) ...[
          SizedBox(height: AppDimensions.kidsPhotoListTopGap),
          SizedBox(
            height: AppDimensions.kidsPhotoListHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: logic.photos.length,
              separatorBuilder: (_, __) =>
                  SizedBox(width: AppDimensions.kidsPhotoListGap),
              itemBuilder: (_, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.kidsPhotoThumbnailRadius,
                      ),
                      child: Image.file(
                        logic.photos[index],
                        width: AppDimensions.kidsPhotoThumbnailSize,
                        height: AppDimensions.kidsPhotoThumbnailSize,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: AppDimensions.kidsPhotoRemoveOffset,
                      top: AppDimensions.kidsPhotoRemoveOffset,
                      child: GestureDetector(
                        onTap: () => logic.removePhoto(index),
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
                    if (index == 0)
                      Positioned(
                        left: AppDimensions.kidsCoverLeftOffset,
                        bottom: AppDimensions.kidsCoverBottomOffset,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.darkBurgundy,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.kidsCoverRadius,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal:
                                  AppDimensions.kidsCoverHorizontalPadding,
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
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // Field label
  Widget _label(String value, {bool required = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.kidsLabelBottomGap),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              color: const Color(0xFF292323),
              fontSize: AppDimensions.kidsLabelFontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (required)
            Text(
              ' *',
              style: TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: AppDimensions.kidsRequiredMarkFontSize,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }

  // Text input
  Widget _field(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: TextStyle(fontSize: AppDimensions.kidsInputFontSize),
      decoration: _decoration(hint),
    );
  }

  // Dropdown
  Widget _dropdown(
    String? value,
    String hint,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: items.contains(value) ? value : null,
      isExpanded: true,
      decoration: _decoration(hint),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: TextStyle(fontSize: AppDimensions.kidsInputFontSize),
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // Common decoration
  InputDecoration _decoration(String hint) {
    return InputDecoration(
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
  }

  // Publish button
  Widget _publishButton() {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.kidsPublishButtonHeight,
      child: ElevatedButton(
        onPressed: logic.isPublishing ? null : _publish,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkBurgundy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.darkBurgundy.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppDimensions.kidsPublishButtonRadius,
            ),
            side: BorderSide(
              color: AppColors.gold,
              width: AppDimensions.kidsPublishButtonBorderWidth,
            ),
          ),
        ),
        child: logic.isPublishing
            ? SizedBox(
                height: AppDimensions.kidsLoaderSize,
                width: AppDimensions.kidsLoaderSize,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: AppDimensions.kidsLoaderStrokeWidth,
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
                    'Publish Kids Outfit',
                    style: TextStyle(
                      fontSize: AppDimensions.kidsPublishButtonFontSize,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // Publish action
  Future<void> _publish() async {
    final error = logic.validate();

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    try {
      await logic.publishOutfit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kids outfit published successfully!'),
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
  }
}
