
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_colors.dart';
import '../../app_routes.dart';
import '../../core/app_dimensions.dart';
import '../U_Ui_Logic/home_logic.dart';

class AttirelySearchPage extends StatefulWidget {
  final HomeLogic logic;

  const AttirelySearchPage({super.key, required this.logic});

  @override
  State<AttirelySearchPage> createState() => _AttirelySearchPageState();
}

class _AttirelySearchPageState extends State<AttirelySearchPage> {
  static const Color pale = Color(0xFFF2E5E8);

  final TextEditingController _controller = TextEditingController();

  final List<String> _recentSearches = [];

  final List<String> _popularSearches = [
    'Lehenga',
    'Saree',
    'Wedding',
    'Party wear',
    'Anarkali',
    'Western',
  ];

  final List<String> _categories = [
    'All',
    'Ethnic',
    'Lehenga',
    'Saree',
    'Western',
    'Men',
  ];

  String _query = '';
  String _selectedCategory = 'All';
  String _sort = 'Recommended';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _value(
      Map<String, dynamic> outfit,
      List<String> keys, {
        String fallback = '',
      }) {
    for (final key in keys) {
      final value = outfit[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }

  double? _price(Map<String, dynamic> outfit) {
    for (final key in ['rental_price', 'rentalPrice', 'price']) {
      final value = outfit[key];
      if (value != null) {
        return double.tryParse(
          value.toString().replaceAll(',', '').replaceAll('₹', '').trim(),
        );
      }
    }
    return null;
  }

  String? _image(Map<String, dynamic> outfit) {
    final cover = outfit['cover_image_url'];

    if (cover != null && cover.toString().trim().isNotEmpty) {
      return cover.toString();
    }

    final images = outfit['images'];

    if (images is List && images.isNotEmpty && images.first is Map) {
      final url = images.first['image_url'];
      if (url != null && url.toString().trim().isNotEmpty) {
        return url.toString();
      }
    }

    return null;
  }

  List<Map<String, dynamic>> get _results {
    final all = widget.logic.featuredOutfits;
    final query = _query.toLowerCase().trim();

    final filtered = all.where((outfit) {
      final fields = [
        outfit['name'],
        outfit['title'],
        outfit['outfit_name'],
        outfit['category'],
        outfit['subcategory'],
        outfit['occasion'],
        outfit['description'],
        outfit['brand_name'],
      ];

      final matchesQuery =
          query.isEmpty ||
              fields.any(
                    (value) =>
                value != null && value.toString().toLowerCase().contains(query),
              );

      final category = _selectedCategory.toLowerCase();

      final matchesCategory =
          category == 'all' ||
              [outfit['category'], outfit['subcategory']].any(
                    (value) =>
                value != null &&
                    value.toString().toLowerCase().contains(category),
              );

      return matchesQuery && matchesCategory;
    }).toList();

    if (_sort == 'Price: Low to High') {
      filtered.sort(
            (a, b) => (_price(a) ?? double.infinity).compareTo(
          _price(b) ?? double.infinity,
        ),
      );
    } else if (_sort == 'Price: High to Low') {
      filtered.sort((a, b) => (_price(b) ?? 0).compareTo(_price(a) ?? 0));
    }

    return filtered;
  }

  void _search(String value) {
    setState(() {
      _query = value;
    });
  }

  void _selectSearch(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);

    setState(() {
      _query = value;

      if (value.trim().isNotEmpty && !_recentSearches.contains(value)) {
        _recentSearches.insert(0, value);
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      }
    });
  }

  void _openPreview(Map<String, dynamic> outfit) {
    final id = outfit['id'] ?? outfit['outfit_id'];

    if (id == null || id.toString().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Outfit ID is missing. Unable to open details.'),
          backgroundColor: AppColors.burgundy,
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.outfitDetails,
      arguments: {'outfitId': id.toString(), 'initialOutfit': outfit},
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.burgundy,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              // SEARCH HEADER
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  AppDimensions.w(16),
                  AppDimensions.h(16),
                  AppDimensions.w(16),
                  AppDimensions.h(20),
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.burgundy,
                      Color(0xFF64172F),
                      AppColors.darkBurgundy,
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppDimensions.r(25)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: AppDimensions.r(24),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Find your perfect look',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: AppDimensions.w(19),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppDimensions.h(12)),
                    Container(
                      height: AppDimensions.h(51),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius:
                        BorderRadius.circular(AppDimensions.r(16)),
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        onChanged: _search,
                        style: TextStyle(
                          color: AppColors.burgundy,
                          fontSize: AppDimensions.w(14),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search outfits, occasions, styles...',
                          hintStyle: TextStyle(
                            color: AppColors.burgundy.withOpacity(0.55),
                            fontSize: AppDimensions.w(12),
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: AppColors.burgundy,
                            size: AppDimensions.r(22),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              _controller.clear();
                              _search('');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: AppColors.burgundy,
                              size: AppDimensions.r(20),
                            ),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: AnimatedBuilder(
                  animation: widget.logic,
                  builder: (context, _) {
                    if (widget.logic.isLoadingCatalogue &&
                        widget.logic.featuredOutfits.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.burgundy,
                        ),
                      );
                    }

                    if (widget.logic.catalogueError != null &&
                        widget.logic.featuredOutfits.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppDimensions.w(24)),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                color: AppColors.burgundy,
                                size: AppDimensions.r(42),
                              ),
                              SizedBox(height: AppDimensions.h(12)),
                              Text(
                                widget.logic.catalogueError!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: AppDimensions.w(14),
                                ),
                              ),
                              SizedBox(height: AppDimensions.h(12)),
                              ElevatedButton(
                                onPressed: widget.logic.loadCatalogue,
                                child: Text(
                                  'Try Again',
                                  style: TextStyle(
                                    fontSize: AppDimensions.w(14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView(
                      padding: EdgeInsets.only(
                        top: AppDimensions.h(20),
                        bottom: AppDimensions.h(30),
                      ),
                      children: [
                        // RECENT SEARCHES
                        if (_query.isEmpty && _recentSearches.isNotEmpty) ...[
                          _sectionTitle('Recent Searches'),
                          SizedBox(height: AppDimensions.h(10)),
                          ..._recentSearches.map(
                                (item) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: AppDimensions.w(20),
                              ),
                              leading: Icon(
                                Icons.history_rounded,
                                color: AppColors.burgundy,
                                size: AppDimensions.r(22),
                              ),
                              title: Text(
                                item,
                                style: TextStyle(
                                  color: AppColors.darkBurgundy,
                                  fontSize: AppDimensions.w(14),
                                ),
                              ),
                              trailing: Icon(
                                Icons.north_west_rounded,
                                size: AppDimensions.r(17),
                                color: AppColors.burgundy,
                              ),
                              onTap: () => _selectSearch(item),
                            ),
                          ),
                          SizedBox(height: AppDimensions.h(16)),
                        ],

                        // POPULAR SEARCHES
                        if (_query.isEmpty) ...[
                          _sectionTitle('Popular Searches'),
                          SizedBox(height: AppDimensions.h(12)),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimensions.w(20),
                            ),
                            child: Wrap(
                              spacing: AppDimensions.w(9),
                              runSpacing: AppDimensions.h(9),
                              children: _popularSearches.map((item) {
                                return ActionChip(
                                  label: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: AppDimensions.w(12),
                                    ),
                                  ),
                                  avatar: Icon(
                                    Icons.trending_up_rounded,
                                    size: AppDimensions.r(16),
                                    color: AppColors.burgundy,
                                  ),
                                  backgroundColor: pale,
                                  side: BorderSide(
                                    color: AppColors.gold.withOpacity(0.8),
                                  ),
                                  labelStyle: TextStyle(
                                    color: AppColors.burgundy,
                                    fontSize: AppDimensions.w(12),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onPressed: () => _selectSearch(item),
                                );
                              }).toList(),
                            ),
                          ),
                          SizedBox(height: AppDimensions.h(24)),
                        ],

                        // CATEGORY FILTERS
                        _sectionTitle(
                          _query.isEmpty
                              ? 'Explore by Category'
                              : 'Categories',
                        ),
                        SizedBox(height: AppDimensions.h(12)),
                        SizedBox(
                          height: AppDimensions.h(39),
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimensions.w(20),
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: _categories.length,
                            separatorBuilder: (_, __) =>
                                SizedBox(width: AppDimensions.w(9)),
                            itemBuilder: (context, index) {
                              final item = _categories[index];
                              final selected = _selectedCategory == item;

                              return ChoiceChip(
                                label: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: AppDimensions.w(11),
                                  ),
                                ),
                                selected: selected,
                                selectedColor: AppColors.burgundy,
                                backgroundColor: pale,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.burgundy
                                      : AppColors.gold,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.burgundy,
                                  fontSize: AppDimensions.w(11),
                                  fontWeight: FontWeight.w700,
                                ),
                                onSelected: (_) {
                                  setState(() {
                                    _selectedCategory = item;
                                  });
                                },
                              );
                            },
                          ),
                        ),

                        SizedBox(height: AppDimensions.h(24)),

                        // RESULTS TITLE + SORT
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.w(20),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _query.isEmpty
                                      ? 'Discover Outfits'
                                      : 'Search Results (${_results.length})',
                                  style: TextStyle(
                                    color: AppColors.darkBurgundy,
                                    fontSize: AppDimensions.w(18),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                initialValue: _sort,
                                icon: Icon(
                                  Icons.tune_rounded,
                                  color: AppColors.burgundy,
                                  size: AppDimensions.r(24),
                                ),
                                onSelected: (value) {
                                  setState(() {
                                    _sort = value;
                                  });
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'Recommended',
                                    child: Text('Recommended'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Price: Low to High',
                                    child: Text('Price: Low to High'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Price: High to Low',
                                    child: Text('Price: High to Low'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: AppDimensions.h(14)),

                        if (_results.isEmpty)
                          Padding(
                            padding: EdgeInsets.all(AppDimensions.w(35)),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: AppDimensions.r(55),
                                  color: AppColors.burgundy,
                                ),
                                SizedBox(height: AppDimensions.h(12)),
                                Text(
                                  'No outfits found',
                                  style: TextStyle(
                                    color: AppColors.darkBurgundy,
                                    fontSize: AppDimensions.w(17),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: AppDimensions.h(6)),
                                Text(
                                  'Try another style, category or occasion.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF92717A),
                                    fontSize: AppDimensions.w(12),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimensions.w(20),
                            ),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _results.length,
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.64,
                              ),
                              itemBuilder: (context, index) {
                                final outfit = _results[index];
                                return _buildOutfitCard(outfit);
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.w(20)),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.darkBurgundy,
          fontSize: AppDimensions.w(16),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildOutfitCard(Map<String, dynamic> outfit) {
    final name = _value(
      outfit,
      ['name', 'title', 'outfit_name'],
      fallback: 'Rental Outfit',
    );

    final brand = _value(
      outfit,
      ['brand_name', 'store_name', 'vendor_name'],
      fallback: 'Attirely Collection',
    );

    final image = _image(outfit);
    final price = _price(outfit);

    final discount = _value(
      outfit,
      ['discount_percentage', 'discount_percent'],
    );

    return GestureDetector(
      onTap: () => _openPreview(outfit),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.r(17)),
          border: Border.all(color: AppColors.gold.withOpacity(0.8)),
          boxShadow: [
            BoxShadow(
              color: AppColors.burgundy.withOpacity(0.06),
              blurRadius: AppDimensions.r(8),
              offset: Offset(0, AppDimensions.h(3)),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  image == null
                      ? Container(
                    color: pale,
                    child: Icon(
                      Icons.checkroom_rounded,
                      color: AppColors.burgundy,
                      size: AppDimensions.r(45),
                    ),
                  )
                      : Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: pale,
                      child: Icon(
                        Icons.checkroom_rounded,
                        color: AppColors.burgundy,
                        size: AppDimensions.r(45),
                      ),
                    ),
                  ),
                  if (discount.isNotEmpty)
                    Positioned(
                      top: AppDimensions.h(8),
                      left: AppDimensions.w(7),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.w(7),
                          vertical: AppDimensions.h(4),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.burgundy,
                          borderRadius:
                          BorderRadius.circular(AppDimensions.r(6)),
                        ),
                        child: Text(
                          '$discount% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppDimensions.w(9),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: AppDimensions.h(7),
                    right: AppDimensions.w(7),
                    child: CircleAvatar(
                      radius: AppDimensions.r(14),
                      backgroundColor: const Color(0xCCFFFFFE),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.burgundy,
                        size: AppDimensions.r(17),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: EdgeInsets.all(AppDimensions.w(9)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: AppDimensions.w(12),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: AppDimensions.h(3)),
                    Text(
                      brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF92717A),
                        fontSize: AppDimensions.w(10),
                      ),
                    ),
                    const Spacer(),
                    if (price != null)
                      Text(
                        '₹${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)} / rental',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.burgundy,
                          fontSize: AppDimensions.w(12),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
