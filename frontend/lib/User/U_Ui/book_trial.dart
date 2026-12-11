
import 'package:flutter/material.dart';

import '../../core/app_dimensions.dart';
import '../../Common_Screens/services/inapp_notification_service.dart';
import '../../Common_Screens/services/notification_service.dart';
import '../U_Ui_Logic/book_trial_logic.dart';
import '../U_Ui_Logic/trial_address_logic.dart';
import 'add_trial_address.dart';

class BookTrialPage extends StatefulWidget {
  final List<Map<String, dynamic>> outfits;

  const BookTrialPage({super.key, required this.outfits});

  @override
  State<BookTrialPage> createState() => _BookTrialPageState();
}

class _BookTrialPageState extends State<BookTrialPage> {
  static const Color burgundy = Color(0xFF087443);
  static const Color lightBurgundy = Color(0xFFEAF6EF);
  static const Color pageBackground = Color(0xFFF5F8F5);
  static const Color darkGreen = Color(0xFF075C36);
  static const Color borderGreen = Color(0xFFDCEBE1);

  late final BookTrialLogic logic;

  double w(double value) => AppDimensions.w(value);
  double h(double value) => AppDimensions.h(value);
  double r(double value) => AppDimensions.r(value);

  @override
  void initState() {
    super.initState();
    logic = BookTrialLogic(outfits: widget.outfits);
    logic.loadSavedAddresses();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(fontSize: w(14))),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _addAddress({Map<String, dynamic>? address}) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => AddTrialAddressPage(address: address)),
    );

    if (!mounted || result == null) return;
    logic.setAddress(result);
  }

  void _chooseSavedAddress() {
    final addressLogic = TrialAddressLogic.instance;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(r(20))),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: addressLogic,
          builder: (context, _) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.all(w(18)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select an Address',
                      style: TextStyle(
                        fontSize: w(18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: h(15)),
                    if (addressLogic.isLoading)
                      const Center(
                        child: CircularProgressIndicator(color: burgundy),
                      )
                    else if (addressLogic.addresses.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(w(18)),
                        child: Text(
                          'No saved addresses yet.',
                          style: TextStyle(fontSize: w(14)),
                        ),
                      )
                    else
                      ...addressLogic.addresses.map((address) {
                        final id = address['id']?.toString() ?? '';
                        final isDefault = address['is_default'] == true;
                        final isSelected =
                            logic.selectedAddress?['id']?.toString() == id;

                        return Card(
                          color: isSelected ? lightBurgundy : Colors.white,
                          elevation: 0,
                          margin: EdgeInsets.only(bottom: h(9)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(r(12)),
                            side: BorderSide(
                              color: isSelected
                                  ? burgundy
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: w(12),
                              vertical: h(3),
                            ),
                            onTap: () {
                              addressLogic.selectAddress(address);
                              logic.setAddress(address);
                              Navigator.pop(sheetContext);
                            },
                            leading: Icon(
                              Icons.location_on_outlined,
                              color: burgundy,
                              size: r(23),
                            ),
                            title: Text(
                              '${address['address_type'] ?? 'Address'}'
                                  ' - ${address['full_name'] ?? ''}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: w(14),
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  logic.addressText(address),
                                  style: TextStyle(fontSize: w(12)),
                                ),
                                if (isDefault)
                                  Text(
                                    'Default address',
                                    style: TextStyle(
                                      color: burgundy,
                                      fontWeight: FontWeight.w600,
                                      fontSize: w(11),
                                    ),
                                  ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                try {
                                  if (value == 'edit') {
                                    Navigator.pop(sheetContext);
                                    await _addAddress(address: address);
                                  } else if (value == 'default') {
                                    await addressLogic.setDefaultAddress(id);

                                    if (!mounted) return;

                                    logic.setAddress(
                                      addressLogic.selectedAddress!,
                                    );
                                    _message('Default address updated.');
                                  } else if (value == 'delete') {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (dialogContext) {
                                        return AlertDialog(
                                          title: Text(
                                            'Delete Address?',
                                            style: TextStyle(fontSize: w(18)),
                                          ),
                                          content: Text(
                                            'Are you sure you want to delete this address?',
                                            style: TextStyle(fontSize: w(14)),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(
                                                    dialogContext,
                                                    false,
                                                  ),
                                              child: Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  fontSize: w(14),
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(
                                                    dialogContext,
                                                    true,
                                                  ),
                                              child: Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: burgundy,
                                                  fontSize: w(14),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (confirmed == true) {
                                      await addressLogic.deleteAddress(id);

                                      if (!mounted) return;

                                      logic.setAddress(
                                        addressLogic.selectedAddress ?? {},
                                      );

                                      if (logic.selectedAddress!.isEmpty) {
                                        logic.clearAddress();
                                      }

                                      _message('Address deleted.');
                                    }
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    _message(
                                      e.toString().replaceFirst(
                                        'Exception: ',
                                        '',
                                      ),
                                    );
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(
                                    'Edit',
                                    style: TextStyle(fontSize: w(14)),
                                  ),
                                ),
                                if (!isDefault)
                                  PopupMenuItem(
                                    value: 'default',
                                    child: Text(
                                      'Set as default',
                                      style: TextStyle(fontSize: w(14)),
                                    ),
                                  ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(fontSize: w(14)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    SizedBox(height: h(10)),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _addAddress();
                        },
                        icon: Icon(Icons.add, size: r(20)),
                        label: Text(
                          'Add New Address',
                          style: TextStyle(fontSize: w(14)),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: burgundy,
                          side: const BorderSide(color: burgundy),
                          padding: EdgeInsets.symmetric(vertical: h(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _continuePayment() async {
    if (logic.isSubmitting) return;

    try {
      final response = await logic.submitBooking(
        onConfirming: () {
          if (mounted) setState(() {});
        },
      );

      if (!mounted) return;

      final bookingReference =
          response['booking_reference']?.toString() ?? '';
      final totalOutfits = response['total_outfits'] ?? logic.outfitCount;
      final amount = response['total_amount'] ?? logic.totalPayable;

      InAppNotificationService.instance.show(
        context,
        title: '🎉 Trial Booked Successfully!',
        body:
        '$totalOutfits ${totalOutfits == 1 ? 'outfit' : 'outfits'} '
            'booked for trial · ₹$amount paid',
        type: 'rental',
        icon: Icons.event_available_rounded,
        iconBgColor: const Color(0xFF087443),
        duration: const Duration(seconds: 5),
      );

      await NotificationService.generalNotification(
        title: '🎉 Trial Booked!',
        body:
        'Your trial for $totalOutfits '
            '${totalOutfits == 1 ? 'outfit' : 'outfits'} '
            'is confirmed. Ref: $bookingReference',
        payload: {
          'route': '/rentals',
          'bookingReference': bookingReference,
        },
      );

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(r(18)),
            ),
            icon: Icon(
              Icons.check_circle,
              color: Colors.green,
              size: r(55),
            ),
            title: Text(
              'Trial Booked Successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: w(18)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your trial requests have been sent to the respective vendors.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: w(14)),
                ),
                SizedBox(height: h(18)),
                Text(
                  'Outfits: $totalOutfits',
                  style: TextStyle(fontSize: w(14)),
                ),
                Text(
                  'Payment confirmed',
                  style: TextStyle(fontSize: w(14)),
                ),
                Text(
                  'Amount: ₹$amount',
                  style: TextStyle(fontSize: w(14)),
                ),
                SizedBox(height: h(12)),
                Text(
                  'Booking Reference',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: w(12),
                  ),
                ),
                SizedBox(height: h(5)),
                SelectableText(
                  bookingReference,
                  style: TextStyle(
                    fontSize: w(11),
                    color: darkGreen,
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    Navigator.pop(context, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: burgundy,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: h(12)),
                  ),
                  child: Text('Done', style: TextStyle(fontSize: w(14))),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      _message(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  String _displayDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Widget _outfitImage(String url) {
    if (url.isEmpty) {
      return Container(
        color: lightBurgundy,
        alignment: Alignment.center,
        child: Icon(
          Icons.checkroom_outlined,
          size: r(38),
          color: burgundy,
        ),
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: lightBurgundy,
        alignment: Alignment.center,
        child: Icon(
          Icons.broken_image_outlined,
          color: burgundy,
          size: r(25),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: h(12)),
      child: Text(
        title,
        style: TextStyle(
          fontSize: w(17),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _trialScheduleSection(Map<String, dynamic> outfit) {
    final outfitId = outfit['id']?.toString() ?? '';
    final selectedDate = logic.trialDateFor(outfitId);
    final selectedTime = logic.timeSlotFor(outfitId);

    return Container(
      margin: EdgeInsets.only(top: h(12)),
      padding: EdgeInsets.all(w(11)),
      decoration: BoxDecoration(
        color: lightBurgundy,
        borderRadius: BorderRadius.circular(r(11)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preferred Trial Schedule',
            style: TextStyle(
              fontSize: w(12),
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          SizedBox(height: h(10)),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();

                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? now,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: now.add(const Duration(days: 365)),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: burgundy,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );

                    if (picked != null) {
                      logic.setTrialDate(outfitId, picked);
                    }
                  },
                  icon: Icon(Icons.calendar_month, size: r(17)),
                  label: Text(
                    selectedDate == null
                        ? 'Select Date'
                        : _displayDate(selectedDate),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: w(12)),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: darkGreen,
                    side: const BorderSide(color: borderGreen),
                    padding: EdgeInsets.symmetric(
                      horizontal: w(8),
                      vertical: h(12),
                    ),
                  ),
                ),
              ),
              SizedBox(width: w(8)),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedTime,
                  isExpanded: true,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.access_time, size: r(17)),
                    hintText: 'Select Time',
                    hintStyle: TextStyle(fontSize: w(11)),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: w(8),
                      vertical: h(10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(r(9)),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: BookTrialLogic.trialTimeSlots.map((slot) {
                    return DropdownMenuItem<String>(
                      value: slot,
                      child: Text(
                        slot,
                        style: TextStyle(fontSize: w(11)),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      logic.setTrialTimeSlot(outfitId, value);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
      String label,
      String value, {
        bool bold = false,
        Color? valueColor,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: h(7)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: w(13),
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(width: w(8)),
          Text(
            value,
            style: TextStyle(
              fontSize: w(bold ? 17 : 14),
              fontWeight: FontWeight.bold,
              color: valueColor ?? (bold ? burgundy : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressSection() {
    final address = logic.selectedAddress;

    return Container(
      padding: EdgeInsets.all(w(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r(14)),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: burgundy,
                size: r(22),
              ),
              SizedBox(width: w(9)),
              Expanded(
                child: Text(
                  'Trial Address',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: w(15),
                  ),
                ),
              ),
              TextButton(
                onPressed: address == null ? _addAddress : _chooseSavedAddress,
                child: Text(
                  address == null ? 'Add' : 'Change',
                  style: TextStyle(
                    color: burgundy,
                    fontWeight: FontWeight.bold,
                    fontSize: w(13),
                  ),
                ),
              ),
            ],
          ),
          if (address == null) ...[
            Text(
              'Add your address to continue with the trial booking.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: w(12),
              ),
            ),
            SizedBox(height: h(12)),
            OutlinedButton.icon(
              onPressed: _addAddress,
              icon: Icon(Icons.add_location_alt_outlined, size: r(20)),
              label: Text(
                'Add New Address',
                style: TextStyle(fontSize: w(13)),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: burgundy,
                side: const BorderSide(color: burgundy),
              ),
            ),
            TextButton.icon(
              onPressed: () =>
                  _message('Current location feature is coming soon.'),
              icon: Icon(Icons.my_location, size: r(17)),
              label: Text(
                'Use Current Location',
                style: TextStyle(fontSize: w(13)),
              ),
              style: TextButton.styleFrom(foregroundColor: burgundy),
            ),
          ] else ...[
            Text(
              '${address['address_type'] ?? 'Address'} · '
                  '${address['full_name'] ?? ''}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: w(14),
              ),
            ),
            SizedBox(height: h(5)),
            Text(
              logic.addressText(address),
              style: TextStyle(
                color: Colors.black54,
                fontSize: w(12),
                height: 1.5,
              ),
            ),
            SizedBox(height: h(5)),
            Text(
              'Mobile: ${address['mobile'] ?? ''}',
              style: TextStyle(
                color: Colors.black54,
                fontSize: w(12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentSection() {
    return Container(
      padding: EdgeInsets.all(w(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r(14)),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Payment Method'),
          Container(
            padding: EdgeInsets.all(w(13)),
            decoration: BoxDecoration(
              color: lightBurgundy,
              borderRadius: BorderRadius.circular(r(12)),
              border: Border.all(color: burgundy),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.radio_button_checked,
                  color: burgundy,
                  size: r(21),
                ),
                SizedBox(width: w(12)),
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: burgundy,
                  size: r(28),
                ),
                SizedBox(width: w(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Razorpay',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: w(14),
                        ),
                      ),
                      SizedBox(height: h(3)),
                      Text(
                        'UPI, Cards, Net Banking and more',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: w(11),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Test mode',
                  style: TextStyle(
                    color: burgundy,
                    fontWeight: FontWeight.w600,
                    fontSize: w(10),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (logic.selectedOutfits.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(w(28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.checkroom_outlined,
                size: r(65),
                color: burgundy,
              ),
              SizedBox(height: h(15)),
              Text(
                'No outfits selected',
                style: TextStyle(
                  fontSize: w(19),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: h(8)),
              Text(
                'Go back to your cart and select available outfits '
                    'for your trial.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: w(14),
                ),
              ),
              SizedBox(height: h(18)),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: burgundy,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  'Back to Cart',
                  style: TextStyle(fontSize: w(14)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(w(15), h(15), w(15), h(125)),
      children: [
        Container(
          padding: EdgeInsets.all(w(15)),
          decoration: BoxDecoration(
            color: lightBurgundy,
            borderRadius: BorderRadius.circular(r(14)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.event_available_outlined,
                color: burgundy,
                size: r(28),
              ),
              SizedBox(width: w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Try before you decide',
                      style: TextStyle(
                        fontSize: w(16),
                        fontWeight: FontWeight.bold,
                        color: burgundy,
                      ),
                    ),
                    SizedBox(height: h(4)),
                    Text(
                      '${logic.outfitCount} '
                          '${logic.outfitCount == 1 ? 'outfit' : 'outfits'} '
                          'selected for trial',
                      style: TextStyle(
                        fontSize: w(12),
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: h(22)),
        _sectionTitle('Selected Outfits'),
        ...logic.selectedOutfits.map((outfit) {
          final id = outfit['id']?.toString() ?? '';
          final name = outfit['name']?.toString() ?? 'Outfit';
          final image = logic.imageUrl(outfit);

          return Container(
            margin: EdgeInsets.only(bottom: h(12)),
            padding: EdgeInsets.all(w(10)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(r(13)),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(r(9)),
                  child: SizedBox(
                    width: w(82),
                    height: h(105),
                    child: _outfitImage(image),
                  ),
                ),
                SizedBox(width: w(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: w(14),
                        ),
                      ),
                      SizedBox(height: h(6)),
                      Text(
                        'Total trial amount: ${logic.money(BookTrialLogic.trialChargePerOutfit + BookTrialLogic.platformFeePerOutfit)}',
                        style: TextStyle(
                          color: burgundy,
                          fontWeight: FontWeight.bold,
                          fontSize: w(13),
                        ),
                      ),
                      SizedBox(height: h(9)),
                      _trialScheduleSection(outfit),
                      TextButton.icon(
                        onPressed: () => logic.removeOutfit(id),
                        style: TextButton.styleFrom(
                          foregroundColor: burgundy,
                          padding: EdgeInsets.zero,
                        ),
                        icon: Icon(Icons.delete_outline, size: r(17)),
                        label: Text(
                          'Remove from trial',
                          style: TextStyle(fontSize: w(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        SizedBox(height: h(12)),
        _sectionTitle('Trial Address'),
        _addressSection(),
        SizedBox(height: h(22)),
        _sectionTitle('Payment Summary'),
        Container(
          padding: EdgeInsets.all(w(16)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(r(14)),
            border: Border.all(color: borderGreen),
          ),
          child: Column(
            children: [
              _priceRow(
                'Trial charge (${logic.outfitCount} × ₹150)',
                logic.money(logic.totalTrialCharge),
              ),
              _priceRow(
                'Platform fee (${logic.outfitCount} × ₹50)',
                logic.money(logic.totalPlatformFee),
              ),
              Divider(height: h(22)),
              _priceRow(
                'Total payable (${logic.outfitCount} × ₹200)',
                logic.money(logic.totalPayable),
                bold: true,
                valueColor: darkGreen,
              ),
              SizedBox(height: h(5)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(w(12)),
                decoration: BoxDecoration(
                  color: lightBurgundy,
                  borderRadius: BorderRadius.circular(r(10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _priceRow(
                      'Refundable amount',
                      logic.money(logic.refundableAmount),
                      bold: true,
                      valueColor: darkGreen,
                    ),
                    Text(
                      'Refundable amount = total payable − total platform fee. '
                          '₹150 is refundable for each outfit.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: w(10),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: h(22)),
        _paymentSection(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: pageBackground,
          appBar: AppBar(
            backgroundColor: pageBackground,
            foregroundColor: burgundy,
            elevation: 0,
            title: Text(
              'Book a Trial',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: w(18),
              ),
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/app_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: _buildContent(),
          ),
          bottomNavigationBar: logic.selectedOutfits.isEmpty
              ? null
              : SafeArea(
            top: false,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                w(15),
                h(12),
                w(15),
                h(12),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: r(12),
                    offset: Offset(0, -h(3)),
                  ),
                ],
              ),
              child: SizedBox(
                height: h(50),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: burgundy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(r(12)),
                    ),
                  ),
                  onPressed:
                  logic.isSubmitting ? null : _continuePayment,
                  child: logic.isSubmitting
                      ? logic.hasPendingPayment
                      ? Text(
                    'Confirming payment…',
                    style: TextStyle(fontSize: w(14)),
                  )
                      : SizedBox(
                    height: r(22),
                    width: r(22),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          logic.hasPendingPayment
                              ? 'Check booking status'
                              : 'Pay with Razorpay',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: w(14),
                          ),
                        ),
                      ),
                      SizedBox(width: w(10)),
                      Text(
                        logic.money(logic.totalPayable),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: w(14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
