
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../Common_Screens/session_manager.dart';
import '../Vendor_API_Routes/vendor_outfits_api_routes.dart';

class VMenOutfitLogic  extends ChangeNotifier {
  // Form controllers
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final brandController = TextEditingController();

  final mrpController = TextEditingController();

  int rentalPercentage = 15;
  int securityDepositPercentage = 40;

  VMenOutfitLogic () {
    mrpController.addListener(_handlePricingChanged);
  }

  void _handlePricingChanged() {
    notifyListeners();
  }

  double? get mrpValue =>
      double.tryParse(mrpController.text.trim());

  double get calculatedRentalPrice =>
      (mrpValue ?? 0) * rentalPercentage / 100;

  double get calculatedSecurityDeposit =>
      (mrpValue ?? 0) * securityDepositPercentage / 100;

  void setRentalPercentage(int? value) {
    if (value == null) return;
    rentalPercentage = value;
    notifyListeners();
  }

  void setSecurityDepositPercentage(int? value) {
    if (value == null) return;
    securityDepositPercentage = value;
    notifyListeners();
  }

  // Measurement controllers
  final chestController = TextEditingController();
  final waistController = TextEditingController();
  final shoulderController = TextEditingController();
  final sleeveLengthController = TextEditingController();
  final garmentLengthController = TextEditingController();
  final hipController = TextEditingController();
  final inseamController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  final List<File> photos = [];

  // Backend enforces the actual subscription image limit.
  // This is only the local picker ceiling.
  static const int maxPhotos = 5;

  bool isPublishing = false;

  String? category;
  String? outfitType;
  String? occasion;
  String? fit;
  String? pattern;
  String? collar;
  String? sleeve;
  String? material;

  String? sizeMode = 'Standard sizes';

  String? selectedColorName = 'Navy Blue';
  Color selectedColor = const Color(0xFF172B4D);

  final Set<String> selectedSizes = {};

  final List<String> categories = const [
    'Traditional',
    'Ethnic',
    'Indo-Western',
    'Formal',
    'Western',
    'Casual',
    'Party Wear',
    'Wedding Wear',
  ];

  final Map<String, List<String>> outfitTypes = const {
    'Traditional': [
      'Sherwani',
      'Kurta Set',
      'Nehru Jacket',
      'Dhoti Set',
      'Pathani Suit',
    ],
    'Ethnic': [
      'Kurta',
      'Kurta Pyjama',
      'Angavastram Set',
      'Veshti Set',
    ],
    'Indo-Western': [
      'Indo-Western Sherwani',
      'Jacket Kurta Set',
      'Asymmetric Kurta',
    ],
    'Formal': [
      'Two-Piece Suit',
      'Three-Piece Suit',
      'Blazer',
      'Tuxedo',
      'Formal Shirt & Trouser',
    ],
    'Western': [
      'Shirt',
      'T-Shirt',
      'Jeans',
      'Trousers',
      'Jacket',
    ],
    'Casual': [
      'Casual Shirt',
      'Polo T-Shirt',
      'Casual Trousers',
      'Shorts',
      'Co-ord Set',
    ],
    'Party Wear': [
      'Party Shirt',
      'Cocktail Suit',
      'Statement Blazer',
      'Designer Kurta',
    ],
    'Wedding Wear': [
      'Groom Sherwani',
      'Reception Suit',
      'Wedding Achkan',
      'Wedding Kurta Set',
    ],
  };

  final List<String> occasions = const [
    'Wedding',
    'Reception',
    'Marriage',
    'Engagement',
    'Groom Wear',
    'Sangeet',
    'Haldi',
    'Mehendi',
    'Party',
    'Birthday',
    'Festival',
    'Formal Event',
    'Office',
    'Casual',
    'Date Night',
    'Other',
  ];

  final List<String> fits = const [
    'Slim Fit',
    'Regular Fit',
    'Relaxed Fit',
    'Tailored Fit',
    'Oversized',
  ];

  final List<String> patterns = const [
    'Solid',
    'Printed',
    'Striped',
    'Checked',
    'Embroidered',
    'Textured',
    'Self-Design',
  ];

  final List<String> collars = const [
    'Mandarin / Chinese',
    'Bandhgala',
    'Spread',
    'Button-Down',
    'Notched Lapel',
    'Peak Lapel',
    'Shawl Lapel',
    'Round Neck',
    'V-Neck',
    'Hooded',
    'No Collar',
  ];

  final List<String> sleeves = const [
    'Sleeveless',
    'Half Sleeve',
    '3/4 Sleeve',
    'Full Sleeve',
    'Roll-Up Sleeve',
  ];

  final List<String> materials = const [
    'Cotton',
    'Linen',
    'Silk',
    'Raw Silk',
    'Velvet',
    'Wool',
    'Wool Blend',
    'Rayon',
    'Viscose',
    'Polyester',
    'Denim',
    'Satin',
    'Chanderi',
    'Brocade',
    'Jacquard',
    'Georgette',
    'Khadi',
    'Other',
  ];

  final List<String> sizes = const [
    'XS',
    'S',
    'M',
    'L',
    'XL',
    'XXL',
    'XXXL',
  ];

  final List<Map<String, dynamic>> colors = const [
    {'name': 'Black', 'color': Color(0xFF171717)},
    {'name': 'White', 'color': Color(0xFFF8F7F2)},
    {'name': 'Navy Blue', 'color': Color(0xFF172B4D)},
    {'name': 'Royal Blue', 'color': Color(0xFF3155A6)},
    {'name': 'Maroon', 'color': Color(0xFF800020)},
    {'name': 'Wine', 'color': Color(0xFF722F37)},
    {'name': 'Beige', 'color': Color(0xFFE7D8C5)},
    {'name': 'Ivory', 'color': Color(0xFFFFF8E7)},
    {'name': 'Olive', 'color': Color(0xFF66734A)},
    {'name': 'Emerald', 'color': Color(0xFF176B50)},
    {'name': 'Grey', 'color': Color(0xFF858585)},
    {'name': 'Brown', 'color': Color(0xFF795548)},
    {'name': 'Gold', 'color': Color(0xFFD4AF37)},
    {'name': 'Pastel Pink', 'color': Color(0xFFE8BFC5)},
  ];

  List<String> get availableOutfitTypes {
    if (category == null) return [];
    return outfitTypes[category] ?? [];
  }

  // Photo selection
  Future<void> pickPhotos() async {
    final remaining = maxPhotos - photos.length;
    if (remaining <= 0) return;

    final picked = await _picker.pickMultiImage(
      imageQuality: 85,
    );

    for (final image in picked.take(remaining)) {
      photos.add(File(image.path));
    }

    notifyListeners();
  }

  void removePhoto(int index) {
    if (index < 0 || index >= photos.length) return;

    photos.removeAt(index);
    notifyListeners();
  }

  // Selection handlers
  void toggleSize(String value) {
    if (selectedSizes.contains(value)) {
      selectedSizes.remove(value);
    } else {
      selectedSizes.add(value);
    }

    notifyListeners();
  }

  void setCategory(String? value) {
    category = value;
    outfitType = null;
    notifyListeners();
  }

  void setColor(String name, Color color) {
    selectedColorName = name;
    selectedColor = color;
    notifyListeners();
  }

  void setSizeMode(String? value) {
    sizeMode = value;
    notifyListeners();
  }

  // Validation
  String? validate() {
    if (photos.isEmpty) {
      return 'Please add at least one product photo.';
    }

    if (nameController.text.trim().isEmpty) {
      return 'Please enter the outfit name.';
    }

    if (descriptionController.text.trim().isEmpty) {
      return 'Please enter a description.';
    }

    if (category == null || outfitType == null) {
      return 'Please select a category and outfit type.';
    }

    if (occasion == null) {
      return 'Please select an occasion.';
    }

    if (material == null) {
      return 'Please select a fabric.';
    }

    if (sizeMode == 'Standard sizes' && selectedSizes.isEmpty) {
      return 'Please select at least one size.';
    }

    if (sizeMode == 'Measurements' &&
        [
          chestController,
          waistController,
          garmentLengthController,
        ].any((controller) => controller.text.trim().isEmpty)) {
      return 'Please enter chest, waist and garment length.';
    }

    final mrp = double.tryParse(
      mrpController.text.trim(),
    );

    if (mrp == null || mrp <= 0) {
      return 'Enter a valid MRP greater than zero.';
    }

    if (![15, 20, 25].contains(rentalPercentage)) {
      return 'Select a valid rental percentage.';
    }

    if (![40, 45, 50].contains(securityDepositPercentage)) {
      return 'Select a valid security deposit percentage.';
    }

    return null;
  }

  // Publish through vendor-only API
  Future<Map<String, dynamic>> publishOutfit() async {
    final error = validate();

    if (error != null) {
      throw Exception(error);
    }

    if (isPublishing) {
      throw Exception('Publishing is already in progress.');
    }

    final accessToken = SessionManager.getToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    isPublishing = true;
    notifyListeners();

    try {
      final measurements = <String, String>{};

      if (sizeMode == 'Measurements') {
        final fields = {
          'chest': chestController,
          'waist': waistController,
          'shoulder': shoulderController,
          'sleeve_length': sleeveLengthController,
          'garment_length': garmentLengthController,
          'hip': hipController,
          'inseam': inseamController,
        };

        for (final entry in fields.entries) {
          final value = entry.value.text.trim();

          if (value.isNotEmpty) {
            measurements[entry.key] = value;
          }
        }
      }

      final colorHex = selectedColor.value
          .toRadixString(16)
          .padLeft(8, '0')
          .substring(2)
          .toUpperCase();

      final result = await VendorOutfitApiRoutes.createOutfit(
        accessToken: accessToken,
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        gender: 'men',
        brand: brandController.text.trim().isEmpty
            ? null
            : brandController.text.trim(),
        occasion: occasion!,
        category: category!,
        outfitType: outfitType,
        fit: fit,
        pattern: pattern,
        collar: collar,
        mrp: double.parse(mrpController.text.trim()),
        rentalPercentage: rentalPercentage,
        securityDepositPercentage: securityDepositPercentage,
        colorName: selectedColorName ?? '',
        colorHex: '#$colorHex',
        sizeType: sizeMode == 'Standard sizes'
            ? 'standard'
            : 'measurements',
        sizes: sizeMode == 'Standard sizes'
            ? selectedSizes.toList()
            : <String>[],
        measurements: measurements,
        material: material,
        sleeve: sleeve,
        photos: photos,
      );

      return result;
    } finally {
      isPublishing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    mrpController.removeListener(_handlePricingChanged);

    for (final controller in [
      nameController,
      descriptionController,
      brandController,
      mrpController,
      chestController,
      waistController,
      shoulderController,
      sleeveLengthController,
      garmentLengthController,
      hipController,
      inseamController,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }
}
