import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../User/U_API_Routes/u_address_api_routes.dart';
import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import 'location_picker_page.dart';

class AddAddressPage extends StatefulWidget {
  final Map<String, dynamic>? address;

  const AddAddressPage({super.key, this.address});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _houseController = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  String _addressType = 'Home';

  double? _latitude;
  double? _longitude;

  bool _isSaving = false;

  bool get _isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();

    final address = widget.address;

    if (address != null) {
      _fullNameController.text = address['full_name']?.toString() ?? '';
      _mobileController.text = address['mobile']?.toString() ?? '';
      _houseController.text = address['house']?.toString() ?? '';
      _streetController.text = address['street']?.toString() ?? '';
      _landmarkController.text = address['landmark']?.toString() ?? '';
      _cityController.text = address['city']?.toString() ?? '';
      _stateController.text = address['state']?.toString() ?? '';
      _pincodeController.text = address['pincode']?.toString() ?? '';

      _addressType = address['address_type']?.toString() ?? 'Home';

      _latitude = (address['latitude'] as num?)?.toDouble();
      _longitude = (address['longitude'] as num?)?.toDouble();
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose();
    _houseController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();

    super.dispose();
  }

  Future<void> _chooseLocation() async {
    // The map picker must return a LatLng object.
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
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Map location selected successfully.')),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool requiredField = true,
    int maxLines = 1,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppDimensions.addressFieldBottomGap),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyle(fontSize: AppDimensions.addressInputFontSize),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: AppDimensions.addressLabelFontSize),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              AppDimensions.addressFieldRadius,
            ),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppDimensions.addressInputHorizontalPadding,
            vertical: AppDimensions.addressInputVerticalPadding,
          ),
        ),
        validator: (value) {
          if (requiredField && (value == null || value.trim().isEmpty)) {
            return 'Please enter $label';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _saveAddress() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose your location on the map.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final addressData = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'house': _houseController.text.trim(),
        'street': _streetController.text.trim(),
        'landmark': _landmarkController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'address_type': _addressType,
        'latitude': _latitude,
        'longitude': _longitude,
      };

      if (_isEditing) {
        final addressId = widget.address!['id'].toString();

        await UserAddressApiRoutes.updateAddress(
          addressId: addressId,
          address: addressData,
        );
      } else {
        await UserAddressApiRoutes.addAddress(address: addressData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Address updated successfully.'
                : 'Address added successfully.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: AppDimensions.addressSectionTitleSize,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F7),
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Address' : 'Add Address'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(AppDimensions.addressPagePadding),
            children: [
              _sectionTitle('Contact Details'),

              SizedBox(height: AppDimensions.addressSectionTitleBottomGap),

              _buildTextField(
                label: 'Full Name',
                controller: _fullNameController,
              ),

              _buildTextField(
                label: 'Mobile Number',
                controller: _mobileController,
                keyboardType: TextInputType.phone,
              ),

              SizedBox(height: AppDimensions.addressSectionGap),

              _sectionTitle('Address Details'),

              SizedBox(height: AppDimensions.addressSectionTitleBottomGap),

              _buildTextField(
                label: 'House / Flat / Building',
                controller: _houseController,
              ),

              _buildTextField(
                label: 'Street / Area',
                controller: _streetController,
              ),

              _buildTextField(
                label: 'Landmark (Optional)',
                controller: _landmarkController,
                requiredField: false,
              ),

              _buildTextField(label: 'City', controller: _cityController),

              _buildTextField(label: 'State', controller: _stateController),

              _buildTextField(
                label: 'Pincode',
                controller: _pincodeController,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: AppDimensions.addressSectionGap),

              _sectionTitle('Address Type'),

              SizedBox(height: AppDimensions.addressTypeTitleBottomGap),

              Wrap(
                spacing: AppDimensions.addressTypeChipGap,
                runSpacing: AppDimensions.addressTypeChipRunGap,
                children: ['Home', 'Work', 'Other'].map((type) {
                  final selected = _addressType == type;

                  return ChoiceChip(
                    label: Text(
                      type,
                      style: TextStyle(
                        fontSize: AppDimensions.addressChipFontSize,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.darkBurgundy.withValues(
                      alpha: 0.15,
                    ),
                    onSelected: (_) {
                      setState(() => _addressType = type);
                    },
                  );
                }).toList(),
              ),

              SizedBox(height: AppDimensions.addressMapSectionTopGap),

              _sectionTitle('Pin Your Address'),

              SizedBox(height: AppDimensions.addressMapTitleBottomGap),

              Text(
                'Choose the exact location of this address on the map.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: AppDimensions.addressDescriptionFontSize,
                ),
              ),

              SizedBox(height: AppDimensions.addressMapDescriptionBottomGap),

              OutlinedButton.icon(
                onPressed: _chooseLocation,
                icon: Icon(
                  Icons.location_on,
                  size: AppDimensions.addressMapButtonIconSize,
                ),
                label: Text(
                  _latitude == null
                      ? 'Choose Location on Map'
                      : 'Change Selected Location',
                  style: TextStyle(
                    fontSize: AppDimensions.addressMapButtonFontSize,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.darkBurgundy,
                  minimumSize: Size(
                    double.infinity,
                    AppDimensions.addressMapButtonHeight,
                  ),
                  side: const BorderSide(color: AppColors.darkBurgundy),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.addressMapButtonRadius,
                    ),
                  ),
                ),
              ),

              if (_latitude != null && _longitude != null) ...[
                SizedBox(height: AppDimensions.addressLocationCardTopGap),
                Container(
                  padding: EdgeInsets.all(
                    AppDimensions.addressLocationCardPadding,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.addressLocationCardRadius,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: AppDimensions.addressLocationIconSize,
                      ),
                      SizedBox(width: AppDimensions.addressLocationIconTextGap),
                      Expanded(
                        child: Text(
                          'Location selected\n'
                          'Lat: ${_latitude!.toStringAsFixed(6)}\n'
                          'Lng: ${_longitude!.toStringAsFixed(6)}',
                          style: TextStyle(
                            fontSize: AppDimensions.addressLocationTextSize,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: AppDimensions.addressSaveButtonTopGap),

              ElevatedButton(
                onPressed: _isSaving ? null : _saveAddress,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBurgundy,
                  foregroundColor: Colors.white,
                  minimumSize: Size(
                    double.infinity,
                    AppDimensions.addressSaveButtonHeight,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.addressSaveButtonRadius,
                    ),
                  ),
                ),
                child: _isSaving
                    ? SizedBox(
                        height: AppDimensions.addressLoaderSize,
                        width: AppDimensions.addressLoaderSize,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Update Address' : 'Save Address',
                        style: TextStyle(
                          fontSize: AppDimensions.addressSaveButtonFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
