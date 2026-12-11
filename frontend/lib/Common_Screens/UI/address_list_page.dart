import 'package:flutter/material.dart';

import '../../User/U_Ui_Logic/trial_address_logic.dart';
import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import 'add_address_page.dart';

class AddressListPage extends StatefulWidget {
  final bool selectionMode;

  const AddressListPage({super.key, this.selectionMode = false});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  final logic = TrialAddressLogic.instance;

  @override
  void initState() {
    super.initState();
    logic.loadAddresses(refresh: true);
    logic.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _selectAddress(Map<String, dynamic> address) {
    logic.selectAddress(address);
    Navigator.pop(context, address);
  }

  @override
  void dispose() {
    logic.removeListener(_refresh);
    super.dispose();
  }

  // =========================================================
  // ADD ADDRESS
  // =========================================================

  Future<void> _openAddAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddAddressPage()),
    );

    if (result != null && mounted) {
      await logic.loadAddresses(refresh: true);
    }
  }

  // =========================================================
  // EDIT ADDRESS
  // =========================================================

  Future<void> _openEditAddress(Map<String, dynamic> address) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddAddressPage(address: address)),
    );

    if (result != null && mounted) {
      await logic.loadAddresses(refresh: true);
    }
  }

  // =========================================================
  // SET DEFAULT ADDRESS
  // =========================================================

  Future<void> _setDefault(String id) async {
    try {
      await logic.setDefaultAddress(id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Default address updated.')));
    } catch (e) {
      _showError(e);
    }
  }

  // =========================================================
  // DELETE ADDRESS
  // =========================================================

  Future<void> _deleteAddress(Map<String, dynamic> address) async {
    final id = address['id']?.toString();

    if (id == null || id.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address?'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await logic.deleteAddress(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address deleted successfully.')),
      );
    } catch (e) {
      _showError(e);
    }
  }

  // =========================================================
  // ERROR MESSAGE
  // =========================================================

  void _showError(Object error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
  }

  // =========================================================
  // ADDRESS TEXT
  // =========================================================

  String _addressText(Map<String, dynamic> address) {
    final parts = [
      address['house'],
      address['street'],
      address['landmark'],
      address['city'],
      address['state'],
      address['pincode'],
    ];

    return parts
        .where((part) => part != null && part.toString().trim().isNotEmpty)
        .join(', ');
  }

  // =========================================================
  // ADDRESS CARD
  // =========================================================

  Widget _buildAddressCard(Map<String, dynamic> address) {
    final id = address['id']?.toString() ?? '';
    final isDefault = address['is_default'] == true;
    final type = address['address_type']?.toString() ?? 'Home';

    return Container(
      margin: EdgeInsets.only(bottom: AppDimensions.h(14)),
      padding: EdgeInsets.all(AppDimensions.w(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.r(14)),
        border: Border.all(
          color: isDefault ? AppColors.darkBurgundy : Colors.grey.shade300,
          width: isDefault ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.selectionMode)
                TextButton.icon(
                  onPressed: () => _selectAddress(address),
                  icon: Icon(
                    Icons.check_circle_outline,
                    size: AppDimensions.r(19),
                  ),
                  label: Text(
                    'Select',
                    style: TextStyle(fontSize: AppDimensions.r(13)),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.darkBurgundy,
                  ),
                ),

              Icon(
                type == 'Work'
                    ? Icons.work_outline
                    : type == 'Home'
                    ? Icons.home_outlined
                    : Icons.location_on_outlined,
                color: AppColors.darkBurgundy,
                size: AppDimensions.r(22),
              ),

              SizedBox(width: AppDimensions.w(9)),

              Text(
                type,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppDimensions.r(16),
                ),
              ),

              const Spacer(),

              if (isDefault)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.w(9),
                    vertical: AppDimensions.h(5),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8EDF1),
                    borderRadius: BorderRadius.circular(AppDimensions.r(20)),
                  ),
                  child: Text(
                    'DEFAULT',
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontSize: AppDimensions.r(10),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: AppDimensions.h(12)),

          Text(
            address['full_name']?.toString() ?? '',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.r(15),
            ),
          ),

          SizedBox(height: AppDimensions.h(5)),

          Text(
            address['mobile']?.toString() ?? '',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: AppDimensions.r(13),
            ),
          ),

          SizedBox(height: AppDimensions.h(8)),

          Text(
            _addressText(address),
            style: TextStyle(
              color: Colors.grey.shade800,
              fontSize: AppDimensions.r(13),
              height: 1.5,
            ),
          ),

          if (address['latitude'] != null && address['longitude'] != null) ...[
            SizedBox(height: AppDimensions.h(7)),
            Row(
              children: [
                Icon(
                  Icons.location_pin,
                  color: Colors.green,
                  size: AppDimensions.r(16),
                ),
                SizedBox(width: AppDimensions.w(5)),
                Text(
                  'Map location saved',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: AppDimensions.r(12),
                  ),
                ),
              ],
            ),
          ],

          Divider(height: AppDimensions.h(25)),

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppDimensions.w(8),
            runSpacing: AppDimensions.h(8),
            children: [
              if (!isDefault)
                TextButton(
                  onPressed: id.isEmpty ? null : () => _setDefault(id),
                  child: Text(
                    'Set as Default',
                    style: TextStyle(
                      color: AppColors.darkBurgundy,
                      fontSize: AppDimensions.r(12),
                    ),
                  ),
                ),

              TextButton.icon(
                onPressed: () => _openEditAddress(address),
                icon: Icon(Icons.edit_outlined, size: AppDimensions.r(17)),
                label: Text(
                  'Edit',
                  style: TextStyle(fontSize: AppDimensions.r(12)),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.darkBurgundy,
                ),
              ),

              TextButton.icon(
                onPressed: () => _deleteAddress(address),
                icon: Icon(Icons.delete_outline, size: AppDimensions.r(17)),
                label: Text(
                  'Delete',
                  style: TextStyle(fontSize: AppDimensions.r(12)),
                ),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EMPTY ADDRESS STATE
  // =========================================================

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: AppDimensions.h(110)),
        Icon(
          Icons.location_off_outlined,
          size: AppDimensions.r(65),
          color: Colors.grey,
        ),
        SizedBox(height: AppDimensions.h(16)),
        Center(
          child: Text(
            'No saved addresses yet.',
            style: TextStyle(
              fontSize: AppDimensions.r(16),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: AppDimensions.h(8)),
        Center(
          child: Text(
            'Add an address to get started.',
            style: TextStyle(color: Colors.grey, fontSize: AppDimensions.r(13)),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // LOADING ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.w(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: AppColors.darkBurgundy,
              size: AppDimensions.r(45),
            ),
            SizedBox(height: AppDimensions.h(12)),
            Text(
              logic.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: AppDimensions.r(13)),
            ),
            SizedBox(height: AppDimensions.h(12)),
            ElevatedButton(
              onPressed: () => logic.loadAddresses(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ADDRESS LIST
  // =========================================================

  Widget _buildAddressList() {
    return RefreshIndicator(
      color: AppColors.darkBurgundy,
      onRefresh: () => logic.loadAddresses(refresh: true),
      child: logic.addresses.isEmpty
          ? _buildEmptyState()
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppDimensions.pagePadding(context),
                AppDimensions.h(18),
                AppDimensions.pagePadding(context),
                AppDimensions.h(100),
              ),
              children: [
                Text(
                  '${logic.addresses.length} Saved Address${logic.addresses.length == 1 ? '' : 'es'}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppDimensions.r(16),
                  ),
                ),
                SizedBox(height: AppDimensions.h(16)),
                ...logic.addresses.map(_buildAddressCard),
              ],
            ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F8),

      appBar: AppBar(
        title: Text(
          'My Addresses',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: AppDimensions.r(18),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkBurgundy,
        elevation: 0,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddAddress,
        backgroundColor: AppColors.darkBurgundy,
        foregroundColor: Colors.white,
        icon: Icon(Icons.add_location_alt_outlined, size: AppDimensions.r(22)),
        label: Text(
          'Add Address',
          style: TextStyle(
            fontSize: AppDimensions.r(14),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppDimensions.contentMaxWidth(context),
          ),
          child: logic.isLoading && logic.addresses.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.darkBurgundy,
                  ),
                )
              : logic.errorMessage != null && logic.addresses.isEmpty
              ? _buildErrorState()
              : _buildAddressList(),
        ),
      ),
    );
  }
}
