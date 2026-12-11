import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/edit_listing_logic.dart';

class EditListingPage extends StatefulWidget {
  final String listingId;
  final String listingType;

  const EditListingPage({
    super.key,
    required this.listingId,
    required this.listingType,
  });

  @override
  State<EditListingPage> createState() => _EditListingPageState();
}

class _EditListingPageState extends State<EditListingPage> {
  late final EditListingLogic logic;

  bool get isOutfit => widget.listingType.toLowerCase() == 'outfit';

  @override
  void initState() {
    super.initState();

    logic = EditListingLogic(
      listingId: widget.listingId,
      listingType: widget.listingType,
    );

    logic.loadListing();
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
            if (logic.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.burgundy),
              );
            }

            if (logic.errorMessage != null &&
                logic.nameController.text.isEmpty) {
              return _errorView();
            }

            return Column(
              children: [
                _topBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppDimensions.w(18),
                      AppDimensions.h(12),
                      AppDimensions.w(18),
                      AppDimensions.h(30),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: AppDimensions.contentMaxWidth(context),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _introCard(),
                            SizedBox(height: AppDimensions.h(22)),

                            _sectionTitle('Listing photographs'),
                            SizedBox(height: AppDimensions.h(10)),
                            _photoSection(),

                            SizedBox(height: AppDimensions.h(26)),
                            _sectionTitle('Basic information'),
                            SizedBox(height: AppDimensions.h(14)),

                            _field(
                              'Listing name',
                              logic.nameController,
                              hint: 'Enter listing name',
                            ),
                            _field(
                              'Description',
                              logic.descriptionController,
                              hint: 'Describe your listing',
                              maxLines: 4,
                            ),
                            _field(
                              'Brand',
                              logic.brandController,
                              hint: 'Enter brand name',
                            ),

                            if (isOutfit) ...[
                              SizedBox(height: AppDimensions.h(22)),
                              _sectionTitle('Outfit details'),
                              SizedBox(height: AppDimensions.h(14)),
                              _dropdown(
                                'Gender',
                                logic.gender,
                                const ['men', 'women', 'kids', 'unisex'],
                                (v) => setState(() => logic.gender = v),
                              ),
                              _field(
                                'Category',
                                _controllerForValue(logic.category),
                                hint: 'Enter outfit category',
                                onChanged: (v) => logic.category = v,
                              ),
                              _field(
                                'Occasion',
                                _controllerForValue(logic.occasion),
                                hint: 'Enter occasion',
                                onChanged: (v) => logic.occasion = v,
                              ),
                              _field(
                                'Sleeve',
                                _controllerForValue(logic.sleeve),
                                hint: 'Enter sleeve style',
                                onChanged: (v) => logic.sleeve = v,
                              ),
                              _field(
                                'Material',
                                logic.materialController,
                                hint: 'Enter material',
                              ),
                              _dropdown(
                                'Size type',
                                logic.sizeType,
                                const ['standard', 'measurements'],
                                (v) => setState(() => logic.sizeType = v),
                              ),
                              if (logic.sizeType == 'standard') ...[
                                _sizeSelector(),
                              ] else ...[
                                _field('Bust', logic.bustController),
                                _field('Waist', logic.waistController),
                                _field('Hip', logic.hipController),
                                _field('Shoulder', logic.shoulderController),
                                _field('Length', logic.lengthController),
                              ],
                            ] else ...[
                              SizedBox(height: AppDimensions.h(22)),
                              _sectionTitle('Accessory details'),
                              SizedBox(height: AppDimensions.h(14)),
                              _field(
                                'Category',
                                _controllerForValue(logic.category),
                                hint: 'Enter category',
                                onChanged: (v) => logic.category = v,
                              ),
                              _field(
                                'Accessory type',
                                _controllerForValue(logic.accessoryType),
                                hint: 'Enter accessory type',
                                onChanged: (v) => logic.accessoryType = v,
                              ),
                              _dropdown(
                                'Collection',
                                logic.collection,
                                const ['men', 'women', 'all'],
                                (v) => setState(() => logic.collection = v),
                              ),
                              _field(
                                'Quantity',
                                logic.quantityController,
                                keyboardType: TextInputType.number,
                              ),
                              _field(
                                'Material',
                                logic.materialController,
                                hint: 'Enter material',
                              ),
                            ],

                            SizedBox(height: AppDimensions.h(22)),
                            _sectionTitle('Pricing'),
                            SizedBox(height: AppDimensions.h(14)),
                            _field(
                              'Rental price (₹)',
                              logic.rentalPriceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                            _field(
                              'MRP (₹)',
                              logic.mrpController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                            _field(
                              'Refundable security deposit (₹)',
                              logic.securityDepositController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),

                            SizedBox(height: AppDimensions.h(22)),
                            _sectionTitle('Appearance'),
                            SizedBox(height: AppDimensions.h(14)),
                            _field(
                              'Colour name',
                              _controllerForValue(logic.colorName),
                              hint: 'E.g. Burgundy',
                              onChanged: (v) => logic.colorName = v,
                            ),
                            _field(
                              'Colour hex code',
                              _controllerForValue(logic.colorHex),
                              hint: 'E.g. #800020',
                              onChanged: (v) => logic.colorHex = v,
                            ),

                            if (logic.errorMessage != null) ...[
                              SizedBox(height: AppDimensions.h(12)),
                              Text(
                                logic.errorMessage!,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: AppDimensions.w(12),
                                ),
                              ),
                            ],

                            SizedBox(height: AppDimensions.h(28)),
                            _saveButton(),
                            SizedBox(height: AppDimensions.h(14)),
                            _deleteButton(),
                          ],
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

  // --------------------------------------------------
  // TOP BAR
  // --------------------------------------------------

  Widget _topBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.w(8),
        AppDimensions.h(8),
        AppDimensions.w(18),
        AppDimensions.h(8),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_new, size: AppDimensions.r(19)),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Edit Listing',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkBurgundy,
                ),
              ),
            ),
          ),
          SizedBox(width: AppDimensions.w(48)),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // INTRO CARD
  // --------------------------------------------------

  Widget _introCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppDimensions.w(18)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.r(18)),
        gradient: const LinearGradient(
          colors: [AppColors.darkBurgundy, AppColors.burgundy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR LISTING, YOUR WAY',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: AppDimensions.w(10),
              letterSpacing: 1.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: AppDimensions.h(8)),
          Text(
            isOutfit ? 'Refine your outfit.' : 'Perfect your accessory.',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppDimensions.w(22),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppDimensions.h(5)),
          Text(
            'Update the details and keep your listing looking its best.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: AppDimensions.w(12),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PHOTOS
  // --------------------------------------------------

  Widget _photoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${logic.totalPhotos}/5 photos',
          style: TextStyle(
            color: Colors.black54,
            fontSize: AppDimensions.w(12),
          ),
        ),
        SizedBox(height: AppDimensions.h(12)),
        SizedBox(
          height: AppDimensions.h(112),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...logic.existingImages.asMap().entries.map((entry) {
                final image = entry.value;
                return _photoTile(
                  image['image_url']?.toString() ?? '',
                  onRemove: () => logic.removeExistingImage(entry.key),
                );
              }),
              ...logic.newPhotos.asMap().entries.map((entry) {
                return _photoTile(
                  entry.value.path,
                  isLocal: true,
                  onRemove: () => logic.removeNewPhoto(entry.key),
                );
              }),
              if (logic.canAddPhotos)
                GestureDetector(
                  onTap: logic.pickPhotos,
                  child: Container(
                    width: AppDimensions.w(100),
                    margin: EdgeInsets.only(right: AppDimensions.w(10)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EAE5),
                      borderRadius: BorderRadius.circular(AppDimensions.r(14)),
                      border: Border.all(color: AppColors.gold),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          color: AppColors.burgundy,
                          size: AppDimensions.r(25),
                        ),
                        SizedBox(height: AppDimensions.h(6)),
                        Text(
                          'Add photo',
                          style: TextStyle(
                            color: AppColors.burgundy,
                            fontSize: AppDimensions.w(11),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: AppDimensions.h(7)),
        Text(
          'You can keep, remove or add photos. At least one photo is required.',
          style: TextStyle(
            color: Colors.black45,
            fontSize: AppDimensions.w(10),
          ),
        ),
      ],
    );
  }

  Widget _photoTile(
    String path, {
    bool isLocal = false,
    required VoidCallback onRemove,
  }) {
    return Container(
      width: AppDimensions.w(100),
      height: AppDimensions.h(105),
      margin: EdgeInsets.only(right: AppDimensions.w(10)),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.r(14)),
        border: Border.all(color: AppColors.gold),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isLocal)
            Image.file(File(path), fit: BoxFit.cover)
          else
            Image.network(
              path,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFFF0E8E4),
                child: Icon(Icons.image_not_supported_outlined),
              ),
            ),
          Positioned(
            top: AppDimensions.h(5),
            right: AppDimensions.w(5),
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: EdgeInsets.all(AppDimensions.w(5)),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: AppDimensions.r(14),
                  color: AppColors.burgundy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // FORM COMPONENTS
  // --------------------------------------------------

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: AppDimensions.w(15),
        fontWeight: FontWeight.w800,
        color: AppColors.darkBurgundy,
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.h(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppDimensions.w(12),
              fontWeight: FontWeight.w700,
              color: AppColors.darkBurgundy,
            ),
          ),
          SizedBox(height: AppDimensions.h(7)),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint ?? 'Enter $label',
              hintStyle: TextStyle(
                fontSize: AppDimensions.w(12),
                color: Colors.black38,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppDimensions.w(14),
                vertical: AppDimensions.h(13),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                borderSide: const BorderSide(color: AppColors.gold),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                borderSide: const BorderSide(color: AppColors.gold),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                borderSide: BorderSide(
                  color: AppColors.burgundy,
                  width: AppDimensions.r(1.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    final safeValue = items.contains(value) ? value : null;

    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.h(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppDimensions.w(12),
              fontWeight: FontWeight.w700,
              color: AppColors.darkBurgundy,
            ),
          ),
          SizedBox(height: AppDimensions.h(7)),
          DropdownButtonFormField<String>(
            value: safeValue,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppDimensions.w(14),
                vertical: AppDimensions.h(5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                borderSide: const BorderSide(color: AppColors.gold),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                borderSide: const BorderSide(color: AppColors.gold),
              ),
            ),
            hint: Text(
              'Select $label',
              style: TextStyle(fontSize: AppDimensions.w(12)),
            ),
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      item,
                      style: TextStyle(fontSize: AppDimensions.w(12)),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _sizeSelector() {
    const sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.h(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Available sizes',
            style: TextStyle(
              fontSize: AppDimensions.w(12),
              fontWeight: FontWeight.w700,
              color: AppColors.darkBurgundy,
            ),
          ),
          SizedBox(height: AppDimensions.h(9)),
          Wrap(
            spacing: AppDimensions.w(8),
            runSpacing: AppDimensions.h(8),
            children: sizes.map((size) {
              final selected = logic.selectedSizes.contains(size);

              return ChoiceChip(
                label: Text(
                  size,
                  style: TextStyle(fontSize: AppDimensions.w(11)),
                ),
                selected: selected,
                selectedColor: AppColors.burgundy,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.darkBurgundy,
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.w(11),
                ),
                side: const BorderSide(color: AppColors.gold),
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      logic.selectedSizes.add(size);
                    } else {
                      logic.selectedSizes.remove(size);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SAVE BUTTON
  // --------------------------------------------------

  Widget _saveButton() {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.h(52),
      child: ElevatedButton(
        onPressed: (logic.isSaving || logic.isDeleting) ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.burgundy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.burgundy.withOpacity(0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(14)),
            side: const BorderSide(color: AppColors.gold, width: 1),
          ),
        ),
        child: logic.isSaving
            ? SizedBox(
                height: AppDimensions.h(20),
                width: AppDimensions.w(20),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                'Save Changes',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: AppDimensions.w(14),
                ),
              ),
      ),
    );
  }

  // --------------------------------------------------
  // DELETE BUTTON
  // --------------------------------------------------

  Widget _deleteButton() {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.h(52),
      child: OutlinedButton(
        onPressed: (logic.isSaving || logic.isDeleting) ? null : _confirmDelete,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red.shade700,
          side: BorderSide(
            color: Colors.red.shade300,
            width: AppDimensions.r(1.2),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(14)),
          ),
        ),
        child: logic.isDeleting
            ? SizedBox(
                height: AppDimensions.h(20),
                width: AppDimensions.w(20),
                child: CircularProgressIndicator(
                  color: Colors.red.shade700,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: AppDimensions.r(19)),
                  SizedBox(width: AppDimensions.w(8)),
                  Text(
                    'Delete Listing Permanently',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: AppDimensions.w(13),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // --------------------------------------------------
  // CONFIRM AND DELETE
  // --------------------------------------------------

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(18)),
          ),
          title: Text(
            'Delete Listing?',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.darkBurgundy,
              fontSize: AppDimensions.w(20),
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete this listing? '
            'All its uploaded photos will also be deleted. '
            'This action cannot be undone.',
            style: TextStyle(fontSize: AppDimensions.w(13)),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.darkBurgundy,
                  fontSize: AppDimensions.w(14),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Delete',
                style: TextStyle(fontSize: AppDimensions.w(14)),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await logic.deleteListing();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Listing deleted successfully.'),
          backgroundColor: AppColors.burgundy,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(logic.errorMessage ?? 'Unable to delete listing.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _save() async {
    final success = await logic.saveChanges();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Listing updated successfully.'),
          backgroundColor: AppColors.burgundy,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(logic.errorMessage ?? 'Unable to update listing.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // --------------------------------------------------
  // ERROR VIEW
  // --------------------------------------------------

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.w(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: AppColors.burgundy,
              size: AppDimensions.r(38),
            ),
            SizedBox(height: AppDimensions.h(12)),
            Text(
              logic.errorMessage ?? 'Unable to load listing.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: AppDimensions.w(14)),
            ),
            SizedBox(height: AppDimensions.h(16)),
            ElevatedButton(
              onPressed: logic.loadListing,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  TextEditingController _controllerForValue(String? value) {
    return TextEditingController(text: value ?? '');
  }
}
