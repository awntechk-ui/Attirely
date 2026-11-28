
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../Common_Screens/session_manager.dart';
import '../Vendor_API_Routes/vendor_outfits_api_routes.dart';

class VAddKidsOutfitLogic extends ChangeNotifier {
  VAddKidsOutfitLogic() {
    mrpController.addListener(_onMrpChanged);
  }

  // --------------------------------------------------
  // CONTROLLERS
  // --------------------------------------------------

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final brandController = TextEditingController();
  final mrpController = TextEditingController();

  // --------------------------------------------------
  // PRICING
  // --------------------------------------------------

  int rentalPercentage = 15;
  int securityDepositPercentage = 40;

  double? get mrpValue {
    return double.tryParse(mrpController.text.trim());
  }

  double get calculatedRentalPrice {
    return (mrpValue ?? 0) * rentalPercentage / 100;
  }

  double get calculatedSecurityDeposit {
    return (mrpValue ?? 0) * securityDepositPercentage / 100;
  }

  void _onMrpChanged() {
    notifyListeners();
  }

  void setRentalPercentage(int value) {
    if (![15, 20, 25].contains(value)) return;

    rentalPercentage = value;
    notifyListeners();
  }

  void setSecurityDepositPercentage(int value) {
    if (![40, 45, 50].contains(value)) return;

    securityDepositPercentage = value;
    notifyListeners();
  }

  // --------------------------------------------------
  // PHOTOS
  // --------------------------------------------------

  final ImagePicker _picker = ImagePicker();

  final List<File> photos = [];

  static const int maxPhotos = 5;

  Future<void> pickPhotos() async {
    if (photos.length >= maxPhotos) return;

    final remaining = maxPhotos - photos.length;

    final List<XFile> selectedImages =
    await _picker.pickMultiImage(
      imageQuality: 85,
      limit: remaining,
    );

    if (selectedImages.isEmpty) return;

    for (final image in selectedImages) {
      if (photos.length >= maxPhotos) break;

      photos.add(File(image.path));
    }

    notifyListeners();
  }

  void removePhoto(int index) {
    if (index < 0 || index >= photos.length) return;

    photos.removeAt(index);
    notifyListeners();
  }

  // --------------------------------------------------
  // DROPDOWN OPTIONS
  // --------------------------------------------------

  String? selectedGender;
  String? selectedAge;
  String? selectedCategory;
  String? selectedOccasion;
  String? selectedSize;
  String? selectedMaterial;

  final List<String> genders = [
    'Girls',
    'Boys',
    'Unisex',
  ];

  final List<String> ages = [
    '0–1 Years',
    '1–3 Years',
    '3–5 Years',
    '5–8 Years',
    '8–12 Years',
    '12–16 Years',
  ];

  final List<String> categories = [
    'Traditional',
    'Western',
    'Ethnic',
    'Indo Western',
    'Party Wear',
    'Casual',
    'Festive Wear',
    'Formal',
  ];

  final List<String> occasions = [
    'Birthday',
    'Wedding',
    'Reception',
    'Festival',
    'Family Function',
    'Photoshoot',
    'Casual',
    'Other',
  ];

  final List<String> sizes = [
    '1–2Y',
    '2–3Y',
    '3–4Y',
    '4–5Y',
    '5–6Y',
    '6–7Y',
    '7–8Y',
    '8–10Y',
    '10–12Y',
    '12–14Y',
    '14–16Y',
  ];

  final List<String> materials = [
    'Cotton',
    'Silk',
    'Net',
    'Georgette',
    'Velvet',
    'Satin',
    'Organza',
    'Linen',
    'Other',
  ];

  // --------------------------------------------------
  // DROPDOWN SETTERS
  // --------------------------------------------------

  void setGender(String? value) {
    selectedGender = value;
    notifyListeners();
  }

  void setAge(String? value) {
    selectedAge = value;
    notifyListeners();
  }

  void setCategory(String? value) {
    selectedCategory = value;
    notifyListeners();
  }

  void setOccasion(String? value) {
    selectedOccasion = value;
    notifyListeners();
  }

  void setSize(String? value) {
    selectedSize = value;
    notifyListeners();
  }

  void setMaterial(String? value) {
    selectedMaterial = value;
    notifyListeners();
  }

  // --------------------------------------------------
  // PUBLISHING STATE
  // --------------------------------------------------

  bool isPublishing = false;

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  String? validate() {
    if (photos.isEmpty) {
      return 'Please upload at least one outfit photo.';
    }

    if (nameController.text.trim().isEmpty) {
      return 'Please enter the outfit name.';
    }

    if (descriptionController.text.trim().isEmpty) {
      return 'Please enter the outfit description.';
    }

    if (selectedGender == null) {
      return 'Please select the collection for.';
    }

    if (selectedAge == null) {
      return 'Please select the age group.';
    }

    if (selectedCategory == null) {
      return 'Please select the outfit category.';
    }

    if (selectedOccasion == null) {
      return 'Please select the occasion.';
    }

    if (selectedSize == null) {
      return 'Please select the available size.';
    }

    final mrp = mrpValue;

    if (mrp == null || mrp <= 0) {
      return 'Please enter a valid MRP.';
    }

    if (![15, 20, 25].contains(rentalPercentage)) {
      return 'Please select a valid rental percentage.';
    }

    if (![40, 45, 50].contains(securityDepositPercentage)) {
      return 'Please select a valid security deposit percentage.';
    }

    return null;
  }

  // --------------------------------------------------
  // PUBLISH OUTFIT
  // --------------------------------------------------

  Future<void> publishOutfit() async {
    if (isPublishing) return;

    isPublishing = true;
    notifyListeners();

    try {
      final token = SessionManager.getToken();

      if (token == null || token.isEmpty) {
        throw Exception('Session expired. Please login again.');
      }

      final genderMap = {
        'Girls': 'girl_kid',
        'Boys': 'boy_kid',
        'Unisex': 'unisex_kid',
      };

      final mrp = mrpValue;

      if (mrp == null || mrp <= 0) {
        throw Exception('Please enter a valid MRP.');
      }

      await VendorOutfitApiRoutes.createOutfit(
        accessToken: token,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        gender: genderMap[selectedGender]!,
        brand: brandController.text.trim().isEmpty
            ? null
            : brandController.text.trim(),
        occasion: selectedOccasion!,
        category: selectedCategory!,
        outfitType: null,
        fit: null,
        pattern: null,
        collar: null,
        ageGroup: selectedAge!,
        mrp: mrp,
        rentalPercentage: rentalPercentage,
        securityDepositPercentage: securityDepositPercentage,
        colorName: 'Not specified',
        colorHex: '#FFFFFF',
        sizeType: 'standard',
        sizes: [selectedSize!],
        measurements: {},
        material: selectedMaterial,
        sleeve: null,
        photos: photos,
      );
    } finally {
      isPublishing = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // DISPOSE
  // --------------------------------------------------

  @override
  void dispose() {
    mrpController.removeListener(_onMrpChanged);

    nameController.dispose();
    descriptionController.dispose();
    brandController.dispose();
    mrpController.dispose();

    super.dispose();
  }
}
