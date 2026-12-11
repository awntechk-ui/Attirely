import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../UI_Logic/outfit_details_logic.dart';
import 'add_outfit.dart';

class OutfitDetails extends StatefulWidget {
  const OutfitDetails({super.key, required this.outfitId});

  final String outfitId;

  @override
  State<OutfitDetails> createState() => _OutfitDetailsState();
}

class _OutfitDetailsState extends State<OutfitDetails> {
  late final OutfitDetailsLogic logic;

  @override
  void initState() {
    super.initState();
    logic = OutfitDetailsLogic(widget.outfitId);
    logic.load();
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.cream,
    body: SafeArea(
      child: AnimatedBuilder(
        animation: logic,
        builder: (context, _) {
          if (logic.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.darkBurgundy),
            );
          }

          if (logic.error != null || logic.outfit == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(AppDimensions.w(24)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: AppDimensions.r(48),
                      color: Colors.grey,
                    ),
                    SizedBox(height: AppDimensions.h(12)),
                    Text(
                      logic.error ?? 'Outfit not found.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: AppDimensions.w(14)),
                    ),
                    SizedBox(height: AppDimensions.h(14)),
                    ElevatedButton(
                      onPressed: logic.load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final o = logic.outfit!;
          final images = logic.images;
          final sizes = (o['sizes'] is List)
              ? (o['sizes'] as List).map((e) => e.toString()).toList()
              : <String>[];
          final measurements = o['measurements'] is Map
              ? Map<String, dynamic>.from(o['measurements'])
              : <String, dynamic>{};

          return Column(
            children: [
              // TOP BAR
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.w(8),
                  AppDimensions.h(4),
                  AppDimensions.w(12),
                  AppDimensions.h(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: AppDimensions.r(19),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Outfit Details',
                          style: TextStyle(
                            fontSize: AppDimensions.w(16),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final updated = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddOutfit(outfitId: widget.outfitId),
                          ),
                        );

                        if (updated == true && mounted) {
                          await logic.load();
                        }
                      },
                      icon: Icon(
                        Icons.edit_outlined,
                        size: AppDimensions.r(15),
                      ),
                      label: Text(
                        'Edit',
                        style: TextStyle(fontSize: AppDimensions.w(14)),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.darkBurgundy,
                      ),
                    ),
                  ],
                ),
              ),

              // DETAILS CONTENT
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppDimensions.w(12),
                    0,
                    AppDimensions.w(12),
                    AppDimensions.h(16),
                  ),
                  children: [
                    _gallery(images),
                    SizedBox(height: AppDimensions.h(12)),

                    // BASIC INFORMATION AND PRICING
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppDimensions.w(6),
                            runSpacing: AppDimensions.h(6),
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if ((o['brand'] ?? '')
                                  .toString()
                                  .trim()
                                  .isNotEmpty)
                                _pill(
                                  o['brand'].toString().toUpperCase(),
                                  background: const Color(0xFFF8EEE7),
                                ),
                              Text(
                                '•',
                                style: TextStyle(
                                  color: AppColors.darkBurgundy,
                                  fontSize: AppDimensions.w(14),
                                ),
                              ),
                              Text(
                                '${o['category'] ?? ''}',
                                style: TextStyle(fontSize: AppDimensions.w(12)),
                              ),
                              _pill(
                                '${o['gender'] ?? ''}',
                                background: const Color(0xFFF5ECE7),
                              ),
                            ],
                          ),
                          SizedBox(height: AppDimensions.h(8)),
                          Text(
                            '${o['name'] ?? 'Untitled outfit'}',
                            style: TextStyle(
                              fontSize: AppDimensions.w(23),
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: AppDimensions.h(14)),
                          Row(
                            children: [
                              Expanded(
                                child: _price(
                                  'RENTAL PRICE',
                                  '₹${_money(o['rental_price'])}',
                                  'per rental',
                                ),
                              ),
                              Expanded(
                                child: _price(
                                  'SECURITY DEPOSIT',
                                  '₹${_money(o['security_deposit'])}',
                                  'Refundable',
                                ),
                              ),
                              Expanded(
                                child: _price(
                                  'ESTIMATED MRP',
                                  o['mrp'] == null
                                      ? '—'
                                      : '₹${_money(o['mrp'])}',
                                  'Retail price',
                                  muted: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: AppDimensions.h(12)),

                    // AVAILABILITY
                    _card(
                      child: Row(
                        children: [
                          Container(
                            width: AppDimensions.w(38),
                            height: AppDimensions.h(38),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE6F7EC),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_outline,
                              color: const Color(0xFF17683A),
                              size: AppDimensions.r(22),
                            ),
                          ),
                          SizedBox(width: AppDimensions.w(10)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Active for Rental',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: AppDimensions.w(13),
                                  ),
                                ),
                                SizedBox(height: AppDimensions.h(3)),
                                Text(
                                  logic.isAvailable
                                      ? 'Listing appears in search and discovery feeds'
                                      : 'This outfit is currently unavailable',
                                  style: TextStyle(
                                    fontSize: AppDimensions.w(10),
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (logic.isUpdatingAvailability)
                            SizedBox(
                              width: AppDimensions.w(22),
                              height: AppDimensions.h(22),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.darkBurgundy,
                              ),
                            )
                          else
                            Switch(
                              value: logic.isAvailable,
                              activeColor: AppColors.darkBurgundy,
                              onChanged: (v) async {
                                try {
                                  await logic.setAvailability(v);
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: AppDimensions.h(12)),

                    // SPECIFICATIONS
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeading(
                            'Specifications',
                            trailing: 'Verified Schema',
                          ),
                          SizedBox(height: AppDimensions.h(12)),
                          Row(
                            children: [
                              Expanded(child: _spec('Occasion', o['occasion'])),
                              SizedBox(width: AppDimensions.w(8)),
                              Expanded(child: _spec('Material', o['material'])),
                            ],
                          ),
                          SizedBox(height: AppDimensions.h(8)),
                          Row(
                            children: [
                              Expanded(
                                child: _spec('Sleeve Style', o['sleeve']),
                              ),
                              SizedBox(width: AppDimensions.w(8)),
                              Expanded(
                                child: _colorSpec(
                                  o['color_name'],
                                  o['color_hex'],
                                ),
                              ),
                            ],
                          ),
                          if (sizes.isNotEmpty) ...[
                            SizedBox(height: AppDimensions.h(14)),
                            Text(
                              'Available Sizing Tags',
                              style: TextStyle(
                                fontSize: AppDimensions.w(11),
                                color: Colors.black54,
                              ),
                            ),
                            SizedBox(height: AppDimensions.h(8)),
                            Wrap(
                              spacing: AppDimensions.w(7),
                              runSpacing: AppDimensions.h(7),
                              children: sizes
                                  .map(
                                    (s) => _pill(
                                      '✓  $s',
                                      background: AppColors.darkBurgundy,
                                      foreground: Colors.white,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (o['size_type'] != null)
                            Padding(
                              padding: EdgeInsets.only(
                                top: AppDimensions.h(10),
                              ),
                              child: Text(
                                'Size type: ${o['size_type']}',
                                style: TextStyle(
                                  fontSize: AppDimensions.w(10),
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: AppDimensions.h(12)),

                    // MEASUREMENTS
                    if (measurements.isNotEmpty) ...[
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionHeading(
                              'Garment Measurements',
                              trailing: 'Size details',
                            ),
                            SizedBox(height: AppDimensions.h(12)),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final itemWidth =
                                    (constraints.maxWidth -
                                        AppDimensions.w(8)) /
                                    2;

                                return Wrap(
                                  spacing: AppDimensions.w(8),
                                  runSpacing: AppDimensions.h(8),
                                  children: measurements.entries
                                      .map(
                                        (e) => SizedBox(
                                          width: itemWidth,
                                          child: _measurement(e.key, e.value),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                            ),
                            SizedBox(height: AppDimensions.h(8)),
                            Text(
                              'Measurements are shown as saved for this outfit.',
                              style: TextStyle(
                                fontSize: AppDimensions.w(10),
                                color: Colors.black54,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppDimensions.h(12)),
                    ],

                    // DESCRIPTION
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeading('Description & Styling Story'),
                          SizedBox(height: AppDimensions.h(12)),
                          Text(
                            '${o['description'] ?? 'No description provided.'}',
                            style: TextStyle(
                              fontSize: AppDimensions.w(12),
                              height: 1.6,
                              color: const Color(0xFF5F5551),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: AppDimensions.h(12)),

                    // LISTING INFORMATION
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeading('Listing Information'),
                          SizedBox(height: AppDimensions.h(12)),
                          _infoRow('Status', '${o['status'] ?? '—'}'),
                          _infoRow('Uploaded by role', '${o['role'] ?? '—'}'),
                          _infoRow('Created', _date(o['created_at'])),
                          _infoRow('Last updated', _date(o['updated_at'])),
                        ],
                      ),
                    ),

                    SizedBox(height: AppDimensions.h(16)),
                  ],
                ),
              ),

              // BOTTOM EDIT BUTTON
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.w(14),
                  AppDimensions.h(10),
                  AppDimensions.w(14),
                  AppDimensions.h(12),
                ),
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  border: Border(top: BorderSide(color: AppColors.gold)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppDimensions.h(48),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final updated = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddOutfit(outfitId: widget.outfitId),
                              ),
                            );

                            if (updated == true && mounted) {
                              await logic.load();
                            }
                          },
                          icon: Icon(
                            Icons.edit_square,
                            size: AppDimensions.r(17),
                          ),
                          label: Text(
                            'Edit Outfit Details',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: AppDimensions.w(12),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.darkBurgundy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.r(12),
                              ),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  // --------------------------------------------------
  // IMAGE GALLERY
  // --------------------------------------------------

  Widget _gallery(List<Map<String, dynamic>> images) {
    final selected = images.isEmpty
        ? ''
        : (images[logic.selectedImageIndex]['image_url'] ?? '').toString();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.r(14)),
        border: Border.all(color: AppColors.gold),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: AppDimensions.h(330),
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                selected.isNotEmpty
                    ? Image.network(
                        selected,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
                Positioned(
                  top: AppDimensions.h(10),
                  left: AppDimensions.w(10),
                  child: _pill(
                    logic.isAvailable ? '● Available' : '● Unavailable',
                    background: Colors.white,
                    foreground: logic.isAvailable
                        ? const Color(0xFF267446)
                        : Colors.red,
                  ),
                ),
                Positioned(
                  top: AppDimensions.h(10),
                  right: AppDimensions.w(10),
                  child: _pill(
                    '▧ ${images.isEmpty ? 0 : logic.selectedImageIndex + 1}/${images.length}',
                    background: Colors.black54,
                    foreground: Colors.white,
                  ),
                ),
                if (images.length > 1)
                  Positioned(
                    bottom: AppDimensions.h(10),
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (i) => Container(
                          width: AppDimensions.w(6),
                          height: AppDimensions.h(6),
                          margin: EdgeInsets.symmetric(
                            horizontal: AppDimensions.w(3),
                          ),
                          decoration: BoxDecoration(
                            color: i == logic.selectedImageIndex
                                ? AppColors.darkBurgundy
                                : Colors.white70,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (images.isNotEmpty)
            SizedBox(
              height: AppDimensions.h(72),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.all(AppDimensions.w(8)),
                itemCount: images.length,
                separatorBuilder: (_, __) =>
                    SizedBox(width: AppDimensions.w(7)),
                itemBuilder: (_, i) {
                  final url = (images[i]['image_url'] ?? '').toString();

                  return GestureDetector(
                    onTap: () => logic.selectImage(i),
                    child: Container(
                      width: AppDimensions.w(54),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppDimensions.r(8)),
                        border: Border.all(
                          color: i == logic.selectedImageIndex
                              ? AppColors.darkBurgundy
                              : AppColors.gold,
                          width: i == logic.selectedImageIndex
                              ? AppDimensions.r(2)
                              : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: url.isEmpty
                          ? _placeholder()
                          : Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: const Color(0xFFF3EAE4),
    child: Center(
      child: Icon(
        Icons.checkroom_outlined,
        size: AppDimensions.r(48),
        color: const Color(0xFFB9A8A0),
      ),
    ),
  );

  // --------------------------------------------------
  // COMMON CARD
  // --------------------------------------------------

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(AppDimensions.w(14)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppDimensions.r(14)),
      border: Border.all(color: const Color(0xFFF5ECE7)),
    ),
    child: child,
  );

  // --------------------------------------------------
  // PILLS
  // --------------------------------------------------

  Widget _pill(
    String text, {
    required Color background,
    Color foreground = const Color(0xFF493B36),
  }) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: AppDimensions.w(8),
      vertical: AppDimensions.h(5),
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppDimensions.r(20)),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppDimensions.w(9),
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  // --------------------------------------------------
  // PRICING
  // --------------------------------------------------

  Widget _price(
    String label,
    String price,
    String subtitle, {
    bool muted = false,
  }) => Padding(
    padding: EdgeInsets.only(right: AppDimensions.w(6)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 2,
          style: TextStyle(
            fontSize: AppDimensions.w(8),
            color: Colors.black54,
            letterSpacing: .3,
          ),
        ),
        SizedBox(height: AppDimensions.h(5)),
        Text(
          price,
          style: TextStyle(
            fontSize: AppDimensions.w(14),
            fontWeight: FontWeight.w800,
            color: muted ? Colors.grey : AppColors.darkBurgundy,
            decoration: muted && price != '—'
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        SizedBox(height: AppDimensions.h(3)),
        Text(
          subtitle,
          style: TextStyle(fontSize: AppDimensions.w(9), color: Colors.black54),
        ),
      ],
    ),
  );

  // --------------------------------------------------
  // SECTION HEADING
  // --------------------------------------------------

  Widget _sectionHeading(String title, {String? trailing}) => Row(
    children: [
      Icon(
        Icons.tune,
        size: AppDimensions.r(15),
        color: AppColors.darkBurgundy,
      ),
      SizedBox(width: AppDimensions.w(7)),
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            fontSize: AppDimensions.w(13),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (trailing != null)
        Text(
          trailing,
          style: TextStyle(
            fontSize: AppDimensions.w(9),
            color: const Color(0xFF7A5B50),
          ),
        ),
    ],
  );

  // --------------------------------------------------
  // SPECIFICATION
  // --------------------------------------------------

  Widget _spec(String label, dynamic value) => Container(
    padding: EdgeInsets.all(AppDimensions.w(10)),
    decoration: BoxDecoration(
      color: const Color(0xFFFAF2EC),
      borderRadius: BorderRadius.circular(AppDimensions.r(10)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: AppDimensions.w(9), color: Colors.black54),
        ),
        SizedBox(height: AppDimensions.h(5)),
        Text(
          (value == null || value.toString().isEmpty) ? '—' : value.toString(),
          style: TextStyle(
            fontSize: AppDimensions.w(11),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  // --------------------------------------------------
  // COLOR SPECIFICATION
  // --------------------------------------------------

  Widget _colorSpec(dynamic name, dynamic hex) {
    Color swatch = const Color(0xFF7B5146);
    final raw = (hex ?? '').toString().replaceFirst('#', '');

    if (RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(raw)) {
      swatch = Color(int.parse('FF$raw', radix: 16));
    }

    return Container(
      padding: EdgeInsets.all(AppDimensions.w(10)),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF2EC),
        borderRadius: BorderRadius.circular(AppDimensions.r(10)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Color Swatch',
                  style: TextStyle(
                    fontSize: AppDimensions.w(9),
                    color: Colors.black54,
                  ),
                ),
                SizedBox(height: AppDimensions.h(5)),
                Text(
                  '${name ?? '—'}',
                  style: TextStyle(
                    fontSize: AppDimensions.w(11),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: AppDimensions.w(16),
            height: AppDimensions.h(16),
            decoration: BoxDecoration(
              color: swatch,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black12),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // MEASUREMENTS
  // --------------------------------------------------

  Widget _measurement(String label, dynamic value) => Container(
    padding: EdgeInsets.all(AppDimensions.w(11)),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8F4),
      borderRadius: BorderRadius.circular(AppDimensions.r(9)),
      border: Border.all(color: AppColors.gold),
    ),
    child: Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: AppDimensions.w(9), color: Colors.black54),
        ),
        SizedBox(height: AppDimensions.h(5)),
        Text(
          '$value${value.toString().trim().isEmpty ? '' : ' in'}',
          style: TextStyle(
            fontSize: AppDimensions.w(15),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  // --------------------------------------------------
  // LISTING INFORMATION
  // --------------------------------------------------

  Widget _infoRow(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(vertical: AppDimensions.h(5)),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppDimensions.w(11),
              color: Colors.black54,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: AppDimensions.w(11),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  // --------------------------------------------------
  // BOTTOM ICON - KEPT FOR FUTURE USE
  // --------------------------------------------------

  Widget _bottomIcon(IconData icon, VoidCallback onTap) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(AppDimensions.r(11)),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.r(11)),
      child: Container(
        width: AppDimensions.w(42),
        height: AppDimensions.h(46),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.r(11)),
          border: Border.all(color: AppColors.gold),
        ),
        child: Icon(
          icon,
          size: AppDimensions.r(19),
          color: AppColors.darkBurgundy,
        ),
      ),
    ),
  );

  // --------------------------------------------------
  // MONEY AND DATE HELPERS
  // --------------------------------------------------

  String _money(dynamic value) {
    final n = double.tryParse('$value');

    if (n == null) return value?.toString() ?? '0';

    return n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2);
  }

  String _date(dynamic value) {
    if (value == null) return '—';

    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();

    return '${parsed.day.toString().padLeft(2, '0')} '
        '${_month(parsed.month)} ${parsed.year}';
  }

  String _month(int n) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][n - 1];
}
