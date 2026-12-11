
import 'package:attirely/Common_Screens/API_Routes/auth_api_routes.dart';
import 'package:attirely/User/U_Ui/user_bottom_navigation.dart';
import 'package:attirely/User/U_Ui/user_cart.dart';
import 'package:attirely/User/U_Ui/user_rentals.dart';
import 'package:attirely/User/U_Ui/outfits.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../Common_Screens/UI/notification_screen.dart';
import '../../Common_Screens/controllers/notification_controller.dart';
import '../../Common_Screens/services/device_location_service.dart';
import '../../Common_Screens/services/notification_store.dart';
import '../../app_routes.dart';
import '../../Common_Screens/session_manager.dart';

import '../U_Ui_Logic/home_logic.dart';
import '../WIdgets/Home/categories_section.dart';
import '../WIdgets/Home/featured_accessories.dart';
import '../WIdgets/Home/featured_outfits_section.dart';
import '../WIdgets/Home/home_promo_slider.dart';
import '../WIdgets/Home/why_rent_section.dart';
import 'attirely_search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeLogic logic;

  int get _unreadNotifCount => NotificationStore.instance.unreadCount;

  String _currentLocation = 'Getting current location...';
  String _userName = 'Attirely Member';

  double w(double value) => AppDimensions.w(value);
  double h(double value) => AppDimensions.h(value);
  double r(double value) => AppDimensions.r(value);

  static const LinearGradient topGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4C1026),
      Color(0xFF64172F),
      Color(0xFF4C1026),
    ],
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final media = MediaQuery.of(context);

      debugPrint('========== ATTIRELY DEVICE INFO ==========');
      debugPrint('Screen size: ${media.size}');
      debugPrint('Device pixel ratio: ${media.devicePixelRatio}');
      debugPrint(
        'Physical width: ${media.size.width * media.devicePixelRatio}',
      );
      debugPrint(
        'Physical height: ${media.size.height * media.devicePixelRatio}',
      );
      debugPrint('Safe area: ${media.padding}');
      debugPrint('==========================================');
    });

    logic = HomeLogic();

    logic.loadCatalogue();

    _loadUserName();
    _loadCurrentLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NotificationController.requestPermissions(context);
    });
  }

  Future<void> _loadCurrentLocation() async {
    final location = await DeviceLocationService.getCurrentLocationLabel();

    if (!mounted) return;

    setState(() {
      _currentLocation = location;
    });
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  // ==================================================
  // LOAD LOGGED-IN USER NAME
  // ==================================================

  Future<void> _loadUserName() async {
    try {
      String? token = SessionManager.getToken();
      token ??= await SessionManager.loadToken();

      if (token == null || token.isEmpty) {
        debugPrint('HOME: Access token not found');
        return;
      }

      final role = await SessionManager.loadRole();

      if (role == null || role.isEmpty) {
        debugPrint('HOME: Saved role not found');
        return;
      }

      final response = await AuthApiRoutes.validateSession(
        accessToken: token,
        role: role,
      );

      if (!mounted) return;

      if (response['valid'] == true && role == 'user') {
        final name = response['full_name']?.toString().trim();

        if (name != null && name.isNotEmpty) {
          setState(() {
            _userName = name;
          });
        }
      }
    } catch (e) {
      debugPrint('HOME USER NAME ERROR: $e');
    }
  }

  @override
  void dispose() {
    logic.dispose();
    super.dispose();
  }

  // ==================================================
  // NAVIGATION
  // ==================================================

  void _openTab(int index) {
    if (index == 0) {
      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }

    final Widget page;

    switch (index) {
      case 1:
        page = const Outfits();
        break;

      case 2:
        page = UserRentals(
          onBackToHome: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
        );
        break;

      case 3:
        page = const UserCartPage();
        break;

      default:
        return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
          (route) => route.isFirst,
    );
  }

  void _openRentals() => _openTab(2);

  void _openMyOutfits() => _openTab(1);

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AttirelySearchPage(logic: logic),
      ),
    );
  }

  void _openAddresses() {
    Navigator.pushNamed(context, AppRoutes.addressList);
  }

  // ==================================================
  // HOME PAGE
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.burgundy,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            image: DecorationImage(
              image: AssetImage('assets/background/app_bg.png'),
              fit: BoxFit.cover,
              onError: null,
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: false,
            child: Column(
              children: [
                _buildHeader(),

                Expanded(
                  child: AnimatedBuilder(
                    animation: logic,
                    builder: (context, _) {
                      return RefreshIndicator(
                        color: AppColors.burgundy,
                        onRefresh: logic.loadCatalogue,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeroZone(),

                              SizedBox(height: h(25)),

                              const CategoriesSection(),

                              SizedBox(height: h(28)),

                              FeaturedOutfitsSection(
                                outfits: logic.featuredOutfits,
                                isLoading: logic.isLoadingCatalogue,
                                error: logic.catalogueError,
                                onRetry: logic.loadCatalogue,
                                onViewMore: _openRentals,
                              ),

                              SizedBox(height: h(28)),

                              FeaturedAccessories(
                                accessories: logic.featuredAccessories,
                                isLoading: logic.isLoadingAccessories,
                                error: logic.accessoriesError,
                                onRetry: logic.loadCatalogue,
                              ),

                              SizedBox(height: h(30)),

                              const WhyRentSection(),

                              SizedBox(height: h(30)),

                              _buildManageOutfitsBanner(),

                              SizedBox(height: h(24)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: UserBottomNavigation(
          currentIndex: 0,
          onTap: _openTab,
        ),
      ),
    );
  }

  // ==================================================
  // GRADIENT HEADER
  // ==================================================

  Widget _buildHeader() {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        w(20),
        statusBarHeight + h(10),
        w(12),
        h(10),
      ),
      decoration: const BoxDecoration(
        gradient: topGradient,
      ),
      child: Row(
        children: [
          Container(
            height: r(42),
            width: r(42),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.gold.withOpacity(0.75),
              ),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.gold,
              size: r(22),
            ),
          ),

          SizedBox(width: w(11)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: w(17),
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: h(5)),

                GestureDetector(
                  onTap: _openAddresses,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: r(13),
                      ),

                      SizedBox(width: w(4)),

                      Flexible(
                        child: Text(
                          _currentLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: w(11),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      SizedBox(width: w(3)),

                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white70,
                        size: r(16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          ListenableBuilder(
            listenable: NotificationStore.instance,
            builder: (context, _) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: _openNotifications,
                    constraints: BoxConstraints(
                      minWidth: r(44),
                      minHeight: r(44),
                    ),
                    padding: EdgeInsets.all(w(8)),
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: r(26),
                    ),
                  ),

                  if (_unreadNotifCount > 0)
                    Positioned(
                      top: h(6),
                      right: w(6),
                      child: Container(
                        height: r(17),
                        width: r(17),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.darkBurgundy,
                            width: r(1.5),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _unreadNotifCount > 9
                              ? '9+'
                              : '$_unreadNotifCount',
                          style: TextStyle(
                            color: AppColors.darkBurgundy,
                            fontSize: w(9),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          Container(
            height: h(25),
            width: w(1),
            color: Colors.white.withOpacity(0.25),
          ),

          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
            constraints: BoxConstraints(
              minWidth: r(44),
              minHeight: r(44),
            ),
            padding: EdgeInsets.all(w(8)),
            icon: Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: r(26),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // SEARCH LAUNCHER + PROMOTIONAL SLIDER
  // ==================================================

  Widget _buildHeroZone() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        w(19),
        h(9),
        w(19),
        h(24),
      ),
      decoration: BoxDecoration(
        gradient: topGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(r(28)),
        ),
      ),
      child: Column(
        children: [
          Material(
            color: AppColors.cream,
            borderRadius: BorderRadius.circular(r(30)),
            child: InkWell(
              onTap: _openSearch,
              borderRadius: BorderRadius.circular(r(30)),
              child: Container(
                height: h(49),
                padding: EdgeInsets.symmetric(horizontal: w(17)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(r(30)),
                  border: Border.all(
                    color: AppColors.gold,
                    width: w(1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkBurgundy.withOpacity(0.10),
                      blurRadius: r(10),
                      offset: Offset(0, h(3)),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: AppColors.burgundy,
                      size: r(23),
                    ),

                    SizedBox(width: w(13)),

                    Expanded(
                      child: Text(
                        'Search dresses, styles and more...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.burgundy.withOpacity(0.55),
                          fontSize: w(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: h(19)),

          HomePromoSlider(
            onExploreRentals: _openRentals,
          ),
        ],
      ),
    );
  }

  // ==================================================
  // MANAGE YOUR OUTFITS
  // ==================================================

  Widget _buildManageOutfitsBanner() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: w(20)),
      child: Material(
        color: AppColors.burgundy,
        borderRadius: BorderRadius.circular(r(22)),
        child: InkWell(
          onTap: _openMyOutfits,
          borderRadius: BorderRadius.circular(r(22)),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(w(19)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r(22)),
              gradient: topGradient,
              border: Border.all(
                color: AppColors.gold,
                width: w(1.2),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Have outfits to share?',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: w(18),
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      SizedBox(height: h(8)),

                      Text(
                        'List your outfits, earn effortlessly, '
                            'and give them a new occasion.',
                        style: TextStyle(
                          color: const Color(0xE6FFFFFF),
                          fontSize: w(11),
                          height: 1.4,
                        ),
                      ),

                      SizedBox(height: h(15)),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: w(15),
                          vertical: h(9),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(r(25)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'My Outfits',
                              style: TextStyle(
                                color: AppColors.burgundy,
                                fontSize: w(12),
                                fontWeight: FontWeight.w900,
                              ),
                            ),

                            SizedBox(width: w(7)),

                            Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.burgundy,
                              size: r(15),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(width: w(10)),

                Container(
                  height: h(75),
                  width: w(65),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(r(17)),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(0.6),
                    ),
                  ),
                  child: Icon(
                    Icons.checkroom_rounded,
                    color: AppColors.gold,
                    size: r(39),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
