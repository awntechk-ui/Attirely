
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../Common_Screens/UI/location_picker_page.dart';
import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../U_Ui_Logic/trial_address_logic.dart';

class AddTrialAddressPage extends StatefulWidget {
  final Map<String, dynamic>? address;

  const AddTrialAddressPage({super.key, this.address});

  @override
  State<AddTrialAddressPage> createState() => _AddTrialAddressPageState();
}

class _AddTrialAddressPageState extends State<AddTrialAddressPage> {
  double? _latitude;
  double? _longitude;
  String? _selectedLocationText;

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _houseController = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  String addressType = 'Home';
  bool isSaving = false;

  bool get isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();

    final address = widget.address;

    if (address != null) {
      _nameController.text = address['full_name']?.toString() ?? '';
      _mobileController.text = address['mobile']?.toString() ?? '';
      _houseController.text = address['house']?.toString() ?? '';
      _streetController.text = address['street']?.toString() ?? '';
      _landmarkController.text = address['landmark']?.toString() ?? '';
      _cityController.text = address['city']?.toString() ?? '';
      _stateController.text = address['state']?.toString() ?? '';
      _pincodeController.text = address['pincode']?.toString() ?? '';

      addressType = address['address_type']?.toString() ?? 'Home';
      _latitude = (address['latitude'] as num?)?.toDouble();
      _longitude = (address['longitude'] as num?)?.toDouble();

      if (_latitude != null && _longitude != null) {
        _selectedLocationText =
        '${_latitude!.toStringAsFixed(6)}, '
            '${_longitude!.toStringAsFixed(6)}';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // SAVE ADDRESS THROUGH BACKEND
  // ---------------------------------------------------------

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    final address = <String, dynamic>{
      'full_name': _nameController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'house': _houseController.text.trim(),
      'street': _streetController.text.trim(),
      'landmark': _landmarkController.text.trim().isEmpty
          ? null
          : _landmarkController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'address_type': addressType,
      'latitude': _latitude,
      'longitude': _longitude,
    };

    setState(() => isSaving = true);

    try {
      final logic = TrialAddressLogic.instance;

      final Map<String, dynamic> savedAddress;

      if (isEditing) {
        final id = widget.address!['id']?.toString();

        if (id == null || id.isEmpty) {
          throw Exception('Address ID is missing.');
        }

        savedAddress = await logic.updateAddress(id, address);
      } else {
        savedAddress = await logic.addAddress(address);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Address updated successfully.'
                : 'Address saved successfully.',
            style: TextStyle(fontSize: AppDimensions.w(14)),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, savedAddress);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
            style: TextStyle(fontSize: AppDimensions.w(14)),
          ),
          backgroundColor: AppColors.darkBurgundy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // ---------------------------------------------------------
  // CHOOSE LOCATION
  // ---------------------------------------------------------

  Future<void> _chooseLocation() async {
    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => const LocationPickerPage(returnLocationOnly: true),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _latitude = result.latitude;
      _longitude = result.longitude;
      _selectedLocationText =
      '${result.latitude.toStringAsFixed(6)}, '
          '${result.longitude.toStringAsFixed(6)}';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Address location selected successfully.',
          style: TextStyle(fontSize: AppDimensions.w(14)),
        ),
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  // ---------------------------------------------------------
  // REUSABLE FORM FIELD
  // ---------------------------------------------------------

  Widget _field(
      String label,
      TextEditingController controller, {
        TextInputType keyboardType = TextInputType.text,
        String? Function(String?)? validator,
        int maxLength = 100,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.h(14)),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator ?? _required,
        style: TextStyle(fontSize: AppDimensions.w(14)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: AppDimensions.w(14)),
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(12)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(12)),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.r(12)),
            borderSide: BorderSide(
              color: AppColors.darkBurgundy,
              width: AppDimensions.w(1.5),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkBurgundy,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Address' : 'Add Address',
          style: TextStyle(
            fontSize: AppDimensions.w(18),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.w(18),
            vertical: AppDimensions.h(18),
          ),
          children: [
            Container(
              padding: EdgeInsets.all(AppDimensions.w(15)),
              decoration: BoxDecoration(
                color: const Color(0xFFF8EDF1),
                borderRadius: BorderRadius.circular(AppDimensions.r(13)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.darkBurgundy,
                    size: AppDimensions.r(23),
                  ),
                  SizedBox(width: AppDimensions.w(10)),
                  Expanded(
                    child: Text(
                      'Where should we arrange your outfit trial?',
                      style: TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: AppDimensions.w(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: AppDimensions.h(18)),

            OutlinedButton.icon(
              onPressed: _chooseLocation,
              icon: Icon(
                Icons.my_location,
                size: AppDimensions.r(20),
              ),
              label: Text(
                _latitude == null
                    ? 'Choose Location on Map'
                    : 'Change Selected Location',
                style: TextStyle(fontSize: AppDimensions.w(14)),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkBurgundy,
                side: BorderSide(
                  color: AppColors.darkBurgundy,
                  width: AppDimensions.w(1),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: AppDimensions.h(14),
                  horizontal: AppDimensions.w(12),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                ),
              ),
            ),

            if (_latitude != null && _longitude != null)
              Padding(
                padding: EdgeInsets.only(top: AppDimensions.h(10)),
                child: Text(
                  'Selected location: $_selectedLocationText',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: AppDimensions.w(13),
                  ),
                ),
              ),

            SizedBox(height: AppDimensions.h(22)),

            Text(
              'Contact Details',
              style: TextStyle(
                fontSize: AppDimensions.w(16),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: AppDimensions.h(14)),

            _field('Full Name', _nameController),

            _field(
              'Mobile Number',
              _mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                  return 'Enter a valid 10-digit mobile number';
                }
                return null;
              },
            ),

            SizedBox(height: AppDimensions.h(8)),

            Text(
              'Address Details',
              style: TextStyle(
                fontSize: AppDimensions.w(16),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: AppDimensions.h(14)),

            _field('House / Flat / Building', _houseController),
            _field('Street / Area', _streetController),

            _field(
              'Landmark (Optional)',
              _landmarkController,
              validator: (_) => null,
            ),

            _field('City', _cityController),
            _field('State', _stateController),

            _field(
              'Pincode',
              _pincodeController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{6}$').hasMatch(value.trim())) {
                  return 'Enter a valid 6-digit pincode';
                }
                return null;
              },
            ),

            SizedBox(height: AppDimensions.h(8)),

            Text(
              'Save address as',
              style: TextStyle(
                fontSize: AppDimensions.w(15),
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: AppDimensions.h(10)),

            Wrap(
              spacing: AppDimensions.w(9),
              runSpacing: AppDimensions.h(8),
              children: ['Home', 'Work', 'Other'].map((type) {
                final selected = addressType == type;

                return ChoiceChip(
                  label: Text(
                    type,
                    style: TextStyle(fontSize: AppDimensions.w(13)),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFFF8EDF1),
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.darkBurgundy
                        : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: selected
                        ? AppColors.darkBurgundy
                        : Colors.grey.shade300,
                  ),
                  onSelected: (_) {
                    setState(() => addressType = type);
                  },
                );
              }).toList(),
            ),

            SizedBox(height: AppDimensions.h(28)),

            SizedBox(
              height: AppDimensions.h(50),
              child: ElevatedButton(
                onPressed: isSaving ? null : _saveAddress,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBurgundy,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  AppColors.darkBurgundy.withValues(alpha: 0.5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                  ),
                ),
                child: isSaving
                    ? SizedBox(
                  height: AppDimensions.r(21),
                  width: AppDimensions.r(21),
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : Text(
                  isEditing ? 'Update Address' : 'Save and Continue',
                  style: TextStyle(
                    fontSize: AppDimensions.w(15),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: AppDimensions.h(20)),
          ],
        ),
      ),
    );
  }
}
