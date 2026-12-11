import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/add_outfit_logic.dart';

class AddOutfit extends StatefulWidget {
  final String? outfitId;

  const AddOutfit({super.key, this.outfitId});

  bool get isEditMode => outfitId != null;

  @override
  State<AddOutfit> createState() => _AddOutfitState();
}

class _AddOutfitState extends State<AddOutfit> {
  late final AddOutfitLogic logic;

  static const Color softBorder = Color(0xFFE5DCD7);

  @override
  void initState() {
    super.initState();
    logic = AddOutfitLogic();

    if (widget.isEditMode) {
      logic.loadOutfitForEditing(widget.outfitId!);
    }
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
            if (logic.isLoadingOutfit) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.darkBurgundy),
              );
            }

            if (logic.loadingError != null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppDimensions.w(24)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(logic.loadingError!, textAlign: TextAlign.center),
                      SizedBox(height: AppDimensions.h(16)),
                      ElevatedButton(
                        onPressed: () {
                          logic.loadOutfitForEditing(widget.outfitId!);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppDimensions.contentMaxWidth(context),
                      ),
                      child: Form(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            AppDimensions.pagePadding(context),
                            AppDimensions.h(8),
                            AppDimensions.pagePadding(context),
                            AppDimensions.h(30),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle('1. Add Photos'),
                              SizedBox(height: AppDimensions.h(10)),
                              _buildPhotoSection(),

                              SizedBox(height: AppDimensions.h(28)),

                              _sectionTitle('2. Outfit Information'),
                              SizedBox(height: AppDimensions.h(12)),

                              _buildLabel('Outfit Name', required: true),
                              _buildTextField(
                                controller: logic.nameController,
                                hint: 'E.g. Rose Embroidered Lehenga',
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Description', required: true),
                              _buildTextField(
                                controller: logic.descriptionController,
                                hint:
                                    'Describe the outfit, design and details...',
                                maxLines: 4,
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Outfit Gender', required: true),
                              _buildDropdown(
                                value: logic.selectedGender,
                                hint: 'Select Gender',
                                items: logic.genders,
                                onChanged: (value) {
                                  logic.selectedGender = value;
                                  logic.notifyListeners();
                                },
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Brand'),
                              _buildTextField(
                                controller: logic.brandController,
                                hint: 'E.g. Attirely Studio',
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Category', required: true),
                              _buildDropdown(
                                value: logic.selectedCategory,
                                hint: 'Select Category',
                                items: logic.categories,
                                onChanged: (value) {
                                  logic.selectedCategory = value;
                                  logic.notifyListeners();
                                },
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Occasion', required: true),
                              _buildDropdown(
                                value: logic.selectedOccasion,
                                hint: 'Select Occasion',
                                items: logic.occasions,
                                onChanged: (value) {
                                  logic.selectedOccasion = value;
                                  logic.notifyListeners();
                                },
                              ),

                              SizedBox(height: AppDimensions.h(28)),

                              _sectionTitle('3. Pricing'),
                              SizedBox(height: AppDimensions.h(12)),

                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel(
                                          'Rental Price (₹)',
                                          required: true,
                                        ),
                                        _buildTextField(
                                          controller:
                                              logic.rentalPriceController,
                                          hint: '2500',
                                          keyboardType: TextInputType.number,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: AppDimensions.w(12)),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel('MRP (₹)'),
                                        _buildTextField(
                                          controller: logic.mrpController,
                                          hint: '8000',
                                          keyboardType: TextInputType.number,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel(
                                'Security Deposit (₹)',
                                required: true,
                              ),
                              _buildTextField(
                                controller: logic.securityDepositController,
                                hint: '5000',
                                keyboardType: TextInputType.number,
                              ),

                              SizedBox(height: AppDimensions.h(28)),

                              _sectionTitle('4. Color'),
                              SizedBox(height: AppDimensions.h(12)),
                              _buildColorSelector(),

                              SizedBox(height: AppDimensions.h(28)),

                              _sectionTitle('5. Size'),
                              SizedBox(height: AppDimensions.h(12)),
                              _buildSizeSection(),

                              SizedBox(height: AppDimensions.h(28)),

                              _sectionTitle('6. Material & Sleeve'),
                              SizedBox(height: AppDimensions.h(12)),

                              _buildLabel('Material', required: true),
                              _buildDropdown(
                                value: logic.materialController.text.isEmpty
                                    ? null
                                    : logic.materialController.text,
                                hint: 'Select Material',
                                items: logic.materials,
                                onChanged: (value) {
                                  logic.materialController.text = value ?? '';
                                  logic.notifyListeners();
                                },
                              ),

                              SizedBox(height: AppDimensions.h(16)),

                              _buildLabel('Sleeve'),
                              _buildDropdown(
                                value: logic.selectedSleeve,
                                hint: 'Select Sleeve',
                                items: logic.sleeves,
                                onChanged: (value) {
                                  logic.selectedSleeve = value;
                                  logic.notifyListeners();
                                },
                              ),

                              SizedBox(height: AppDimensions.h(30)),

                              _buildPublishButton(),
                            ],
                          ),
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
    );
  }

  // =========================================================
  // TOP BAR
  // =========================================================

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.w(8),
        AppDimensions.h(8),
        AppDimensions.w(20),
        AppDimensions.h(8),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_new, size: AppDimensions.r(19)),
          ),
          Expanded(
            child: Center(
              child: Text(
                widget.isEditMode ? 'Edit Outfit' : 'Add New Outfit',
                style: TextStyle(
                  fontSize: AppDimensions.r(17),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: AppDimensions.w(48)),
        ],
      ),
    );
  }

  // =========================================================
  // SECTION TITLE
  // =========================================================

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: AppDimensions.r(16),
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }

  // =========================================================
  // LABEL
  // =========================================================

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.h(7)),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.black87,
            fontSize: AppDimensions.r(13),
            fontWeight: FontWeight.w600,
          ),
          children: required
              ? [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontSize: AppDimensions.r(13),
                    ),
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  // =========================================================
  // TEXT FIELD
  // =========================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(fontSize: AppDimensions.r(13)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey.shade500,
          fontSize: AppDimensions.r(13),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.w(14),
          vertical: AppDimensions.h(13),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          borderSide: const BorderSide(color: softBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          borderSide: const BorderSide(color: softBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          borderSide: BorderSide(
            color: AppColors.darkBurgundy,
            width: AppDimensions.r(1.3),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // DROPDOWN
  // =========================================================

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ButtonTheme(
      alignedDropdown: true,
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppDimensions.w(14),
            vertical: AppDimensions.h(2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(10)),
            borderSide: const BorderSide(color: softBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(10)),
            borderSide: const BorderSide(color: softBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(10)),
            borderSide: BorderSide(
              color: AppColors.darkBurgundy,
              width: AppDimensions.r(1.3),
            ),
          ),
        ),
        hint: Text(
          hint,
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: AppDimensions.r(13),
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, style: TextStyle(fontSize: AppDimensions.r(13))),
          );
        }).toList(),
        onChanged: onChanged,
        menuMaxHeight: AppDimensions.h(300),
        dropdownColor: Colors.white,
      ),
    );
  }

  // =========================================================
  // PHOTO SECTION
  // =========================================================

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: logic.canAddMorePhotos ? logic.pickPhotos : null,
          child: Container(
            width: double.infinity,
            height: AppDimensions.h(125),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.r(12)),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: AppDimensions.r(30),
                  color: Colors.grey.shade700,
                ),
                SizedBox(height: AppDimensions.h(8)),
                Text(
                  'Upload Photos',
                  style: TextStyle(
                    fontSize: AppDimensions.r(13),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: AppDimensions.h(3)),
                Text(
                  'Add up to 5 images',
                  style: TextStyle(
                    fontSize: AppDimensions.r(11),
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  'JPG, PNG (Max 5MB each)',
                  style: TextStyle(
                    fontSize: AppDimensions.r(10),
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (logic.totalImageCount > 0) ...[
          SizedBox(height: AppDimensions.h(12)),
          SizedBox(
            height: AppDimensions.h(85),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: logic.totalImageCount,
              separatorBuilder: (_, __) => SizedBox(width: AppDimensions.w(8)),
              itemBuilder: (context, index) {
                final isExisting = index < logic.existingImages.length;

                final imageUrl = isExisting
                    ? logic.existingImages[index]['image_url']?.toString() ?? ''
                    : '';

                final newPhotoIndex = index - logic.existingImages.length;

                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.r(8)),
                      child: isExisting
                          ? Image.network(
                              imageUrl,
                              width: AppDimensions.w(76),
                              height: AppDimensions.h(76),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            )
                          : Image.file(
                              logic.selectedPhotos[newPhotoIndex],
                              width: AppDimensions.w(76),
                              height: AppDimensions.h(76),
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      right: AppDimensions.w(2),
                      top: AppDimensions.h(2),
                      child: GestureDetector(
                        onTap: () {
                          if (isExisting) {
                            logic.removeExistingImage(index);
                          } else {
                            logic.removePhoto(newPhotoIndex);
                          }
                        },
                        child: Container(
                          width: AppDimensions.w(20),
                          height: AppDimensions.h(20),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            size: AppDimensions.r(13),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (index == 0)
                      Positioned(
                        left: AppDimensions.w(3),
                        bottom: AppDimensions.h(3),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.w(5),
                            vertical: AppDimensions.h(2),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.darkBurgundy,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.r(4),
                            ),
                          ),
                          child: Text(
                            'Cover',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: AppDimensions.r(8),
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

  // =========================================================
  // COLOR SELECTOR
  // =========================================================

  Widget _buildColorSelector() {
    return GestureDetector(
      onTap: _showColorPicker,
      child: Container(
        padding: EdgeInsets.all(AppDimensions.w(14)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.r(12)),
          border: Border.all(color: softBorder),
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.w(38),
              height: AppDimensions.h(38),
              decoration: BoxDecoration(
                color: logic.selectedColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300),
              ),
            ),
            SizedBox(width: AppDimensions.w(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected Color',
                    style: TextStyle(
                      fontSize: AppDimensions.r(11),
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: AppDimensions.h(2)),
                  Text(
                    logic.selectedColorName,
                    style: TextStyle(
                      fontSize: AppDimensions.r(14),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // COLOR PICKER
  // =========================================================

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.r(24)),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppDimensions.w(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Outfit Color',
                  style: TextStyle(
                    fontSize: AppDimensions.r(18),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppDimensions.h(6)),
                Text(
                  'Choose the color that best matches the outfit.',
                  style: TextStyle(
                    fontSize: AppDimensions.r(12),
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: AppDimensions.h(20)),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logic.colorOptions.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: AppDimensions.h(14),
                    crossAxisSpacing: AppDimensions.w(14),
                  ),
                  itemBuilder: (context, index) {
                    final option = logic.colorOptions[index];
                    final color = option['color'] as Color;
                    final name = option['name'] as String;

                    final isSelected = logic.selectedColor == color;

                    return GestureDetector(
                      onTap: () {
                        logic.setColor(color: color, name: name);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.darkBurgundy
                                : Colors.grey.shade300,
                            width: isSelected
                                ? AppDimensions.r(3)
                                : AppDimensions.r(1),
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                size: AppDimensions.r(18),
                                color: color.computeLuminance() > 0.55
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                    );
                  },
                ),
                SizedBox(height: AppDimensions.h(10)),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // SIZE SECTION
  // =========================================================

  Widget _buildSizeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _sizeTypeButton(
                title: 'Standard Sizes',
                value: 'standard',
              ),
            ),
            SizedBox(width: AppDimensions.w(10)),
            Expanded(
              child: _sizeTypeButton(
                title: 'Measurements',
                value: 'measurements',
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.h(16)),
        if (logic.sizeType == 'standard')
          _buildStandardSizes()
        else
          _buildMeasurements(),
      ],
    );
  }

  Widget _sizeTypeButton({required String title, required String value}) {
    final selected = logic.sizeType == value;

    return GestureDetector(
      onTap: () => logic.setSizeType(value),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: AppDimensions.h(12)),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkBurgundy : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          border: Border.all(
            color: selected ? AppColors.darkBurgundy : softBorder,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontSize: AppDimensions.r(12),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // STANDARD SIZES
  // =========================================================

  Widget _buildStandardSizes() {
    return Wrap(
      spacing: AppDimensions.w(10),
      runSpacing: AppDimensions.h(10),
      children: logic.sizes.map((size) {
        final selected = logic.selectedSizes.contains(size);

        return GestureDetector(
          onTap: () => logic.toggleSize(size),
          child: Container(
            width: AppDimensions.w(52),
            height: AppDimensions.h(42),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.darkBurgundy : Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.r(9)),
              border: Border.all(
                color: selected ? AppColors.darkBurgundy : softBorder,
              ),
            ),
            child: Text(
              size,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontSize: AppDimensions.r(12),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // =========================================================
  // MEASUREMENTS
  // =========================================================

  Widget _buildMeasurements() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _measurementField(
                controller: logic.bustController,
                label: 'Bust',
                hint: '36',
              ),
            ),
            SizedBox(width: AppDimensions.w(10)),
            Expanded(
              child: _measurementField(
                controller: logic.waistController,
                label: 'Waist',
                hint: '30',
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.h(12)),
        Row(
          children: [
            Expanded(
              child: _measurementField(
                controller: logic.hipController,
                label: 'Hip',
                hint: '38',
              ),
            ),
            SizedBox(width: AppDimensions.w(10)),
            Expanded(
              child: _measurementField(
                controller: logic.shoulderController,
                label: 'Shoulder',
                hint: '15',
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.h(12)),
        _measurementField(
          controller: logic.lengthController,
          label: 'Length',
          hint: '52',
        ),
      ],
    );
  }

  Widget _measurementField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(fontSize: AppDimensions.r(12)),
        hintStyle: TextStyle(fontSize: AppDimensions.r(12)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.w(12),
          vertical: AppDimensions.h(12),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          borderSide: const BorderSide(color: softBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          borderSide: const BorderSide(color: softBorder),
        ),
      ),
    );
  }

  // =========================================================
  // PUBLISH BUTTON
  // =========================================================

  Widget _buildPublishButton() {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.h(54),
      child: ElevatedButton(
        onPressed: logic.isPublishing
            ? null
            : () async {
                final error = logic.validateForm();

                if (error != null) {
                  _showMessage(error);
                  return;
                }

                try {
                  final success = await logic.publishOutfit(
                    outfitId: widget.outfitId,
                  );

                  if (!mounted) return;

                  if (success) {
                    _showMessage(
                      widget.isEditMode
                          ? 'Outfit updated successfully.'
                          : 'Outfit published successfully.',
                    );
                    Navigator.pop(context, true);
                  }
                } catch (e) {
                  if (!mounted) return;

                  _showMessage(e.toString().replaceFirst('Exception: ', ''));
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkBurgundy,
          disabledBackgroundColor: AppColors.darkBurgundy.withOpacity(0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(10)),
          ),
          elevation: 0,
        ),
        child: logic.isPublishing
            ? SizedBox(
                width: AppDimensions.r(23),
                height: AppDimensions.r(23),
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                widget.isEditMode ? 'Save Changes' : 'Publish Outfit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppDimensions.r(15),
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
