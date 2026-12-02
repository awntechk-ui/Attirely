import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../Common_Screens/services/notification_store.dart';
import '../../Common_Screens/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // ── Theme ───────────────────────────────────────────────
  static const Color burgundy = Color(0xFF8E2945);
  static const Color darkBurgundy = Color(0xFF4C1026);
  static const Color gold = Color(0xFFE9D8B0);
  static const Color cream = Color(0xFFFFFCF8);

  static const LinearGradient topGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4C1026),
      Color(0xFF64172F),
      Color(0xFF4C1026),
    ],
  );

  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Rentals', 'Cart', 'Promos', 'General'];

  // ── Store shorthand ─────────────────────────────────────
  NotificationStore get _store => NotificationStore.instance;

  // ── Clear all ───────────────────────────────────────────
  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Clear All?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: darkBurgundy,
          ),
        ),
        content: const Text(
          'This will remove all your notifications.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: burgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _store.clearAll();
      await NotificationService.cancelAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    // ✅ ListenableBuilder rebuilds whenever NotificationStore changes
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final filtered = _store.filtered(_selectedFilter);
        final unreadCount = _store.unreadCount;
        final hasAny = _store.notifications.isNotEmpty;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: darkBurgundy,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: cream,
            body: Column(
              children: [

                // ── Header ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    statusBarHeight + 10,
                    16,
                    16,
                  ),
                  decoration: const BoxDecoration(
                    gradient: topGradient,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Title Row ────────────────────────
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Notifications',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (unreadCount > 0)
                            TextButton(
                              onPressed: _store.markAllRead,
                              child: const Text(
                                'Mark all read',
                                style: TextStyle(
                                  color: gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (hasAny)
                            IconButton(
                              tooltip: 'Clear all',
                              onPressed: _clearAll,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white70,
                                size: 22,
                              ),
                            ),
                        ],
                      ),

                      // ── Unread Badge ─────────────────────
                      if (unreadCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            bottom: 4,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: gold.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: gold.withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              '$unreadCount unread',
                              style: const TextStyle(
                                color: gold,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // ── Filter Chips ─────────────────────
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 8),
                          itemBuilder: (ctx, i) {
                            final filter = _filters[i];
                            final isActive = _selectedFilter == filter;

                            return GestureDetector(
                              onTap: () => setState(
                                    () => _selectedFilter = filter,
                              ),
                              child: AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? gold
                                      : Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isActive
                                        ? gold
                                        : Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    color: isActive
                                        ? darkBurgundy
                                        : Colors.white,
                                    fontSize: 12,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Notification List ──────────────────────
                Expanded(
                  child: filtered.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (ctx, index) {
                      final notif = filtered[index];
                      return _NotificationCard(
                        notification: notif,
                        onTap: () => _store.markRead(notif.id),
                        onDelete: () => _store.delete(notif.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Empty State ───────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 90,
            width: 90,
            decoration: BoxDecoration(
              color: burgundy.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              color: burgundy,
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Notifications',
            style: TextStyle(
              color: darkBurgundy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up! 🎉\nCheck back later for updates.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════
// 🃏 Notification Card Widget
// ════════════════════════════════════════════════════════
class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  static const Color burgundy = Color(0xFF8E2945);
  static const Color darkBurgundy = Color(0xFF4C1026);

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  String get _timeAgo {
    final diff = DateTime.now().difference(notification.time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Colors.white,
          size: 26,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: notification.isRead
                ? Colors.white
                : burgundy.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: notification.isRead
                  ? Colors.grey.shade200
                  : burgundy.withOpacity(0.25),
              width: notification.isRead ? 1 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Icon ────────────────────────────────────
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: notification.iconColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  notification.icon,
                  color: Colors.white,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // ── Content ─────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              color: darkBurgundy,
                              fontSize: 13.5,
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            height: 8,
                            width: 8,
                            margin: const EdgeInsets.only(
                              left: 6,
                              top: 3,
                            ),
                            decoration: const BoxDecoration(
                              color: burgundy,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _timeAgo,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../../Common_Screens/services/notification_service.dart';
//
// // ── Notification model to hold local in-app history ──
// class AppNotification {
//   final String id;
//   final String title;
//   final String body;
//   final String type; // 'rental' | 'cart' | 'promo' | 'general'
//   final DateTime time;
//   bool isRead;
//
//   AppNotification({
//     required this.id,
//     required this.title,
//     required this.body,
//     required this.type,
//     required this.time,
//     this.isRead = false,
//   });
// }
//
// class NotificationsScreen extends StatefulWidget {
//   const NotificationsScreen({super.key});
//
//   @override
//   State<NotificationsScreen> createState() => _NotificationsScreenState();
// }
//
// class _NotificationsScreenState extends State<NotificationsScreen> {
//   // ── Theme ───────────────────────────────────────────
//   static const Color burgundy = Color(0xFF8E2945);
//   static const Color darkBurgundy = Color(0xFF4C1026);
//   static const Color gold = Color(0xFFE9D8B0);
//   static const Color cream = Color(0xFFFFFCF8);
//
//   static const LinearGradient topGradient = LinearGradient(
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//     colors: [
//       Color(0xFF4C1026),
//       Color(0xFF64172F),
//       Color(0xFF4C1026),
//     ],
//   );
//
//   // ── Dummy notification list (replace with your DB/state) ──
//   final List<AppNotification> _notifications = [
//     AppNotification(
//       id: '1',
//       title: '🎉 Rental Approved!',
//       body: 'Your rental for "Red Velvet Gown" has been approved.',
//       type: 'rental',
//       time: DateTime.now().subtract(const Duration(minutes: 5)),
//     ),
//     AppNotification(
//       id: '2',
//       title: '📩 New Rental Request!',
//       body: 'Priya S. wants to rent your "Silk Saree".',
//       type: 'rental',
//       time: DateTime.now().subtract(const Duration(hours: 1)),
//       isRead: true,
//     ),
//     AppNotification(
//       id: '3',
//       title: '🛍️ Added to Cart!',
//       body: '"Golden Lehenga" is in your cart.',
//       type: 'cart',
//       time: DateTime.now().subtract(const Duration(hours: 3)),
//       isRead: true,
//     ),
//     AppNotification(
//       id: '4',
//       title: '✨ Exclusive Offer!',
//       body: 'Get 20% off your first rental this weekend only!',
//       type: 'promo',
//       time: DateTime.now().subtract(const Duration(days: 1)),
//       isRead: true,
//     ),
//   ];
//
//   String _selectedFilter = 'All';
//   final List<String> _filters = ['All', 'Rentals', 'Cart', 'Promos'];
//
//   // ── Computed ─────────────────────────────────────────
//   List<AppNotification> get _filtered {
//     if (_selectedFilter == 'All') return _notifications;
//     if (_selectedFilter == 'Rentals') {
//       return _notifications
//           .where((n) => n.type == 'rental')
//           .toList();
//     }
//     if (_selectedFilter == 'Cart') {
//       return _notifications
//           .where((n) => n.type == 'cart')
//           .toList();
//     }
//     if (_selectedFilter == 'Promos') {
//       return _notifications
//           .where((n) => n.type == 'promo')
//           .toList();
//     }
//     return _notifications;
//   }
//
//   int get _unreadCount =>
//       _notifications.where((n) => !n.isRead).length;
//
//   // ── Mark all as read ──────────────────────────────────
//   void _markAllRead() {
//     setState(() {
//       for (var n in _notifications) {
//         n.isRead = true;
//       }
//     });
//   }
//
//   // ── Mark single as read ───────────────────────────────
//   void _markRead(String id) {
//     setState(() {
//       final notif = _notifications.firstWhere((n) => n.id == id);
//       notif.isRead = true;
//     });
//   }
//
//   // ── Delete a notification ─────────────────────────────
//   void _delete(String id) {
//     setState(() {
//       _notifications.removeWhere((n) => n.id == id);
//     });
//   }
//
//   // ── Clear all ─────────────────────────────────────────
//   void _clearAll() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//         title: const Text(
//           'Clear All?',
//           style: TextStyle(
//             fontWeight: FontWeight.w700,
//             color: darkBurgundy,
//           ),
//         ),
//         content: const Text(
//           'This will remove all your notifications.',
//           style: TextStyle(fontSize: 13),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: burgundy,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Clear All'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm == true) {
//       setState(() => _notifications.clear());
//       await NotificationService.cancelAll();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final statusBarHeight = MediaQuery.of(context).padding.top;
//
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: const SystemUiOverlayStyle(
//         statusBarColor: darkBurgundy,
//         statusBarIconBrightness: Brightness.light,
//         statusBarBrightness: Brightness.dark,
//       ),
//       child: Scaffold(
//         backgroundColor: cream,
//         body: Column(
//           children: [
//             // ── Header ────────────────────────────────────
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.fromLTRB(
//                 16,
//                 statusBarHeight + 10,
//                 16,
//                 16,
//               ),
//               decoration: const BoxDecoration(
//                 gradient: topGradient,
//                 borderRadius: BorderRadius.vertical(
//                   bottom: Radius.circular(24),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // ── Title Row ──────────────────────────
//                   Row(
//                     children: [
//                       IconButton(
//                         onPressed: () => Navigator.pop(context),
//                         icon: const Icon(
//                           Icons.arrow_back_ios_new_rounded,
//                           color: Colors.white,
//                           size: 20,
//                         ),
//                       ),
//                       const Expanded(
//                         child: Text(
//                           'Notifications',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ),
//                       if (_unreadCount > 0)
//                         TextButton(
//                           onPressed: _markAllRead,
//                           child: const Text(
//                             'Mark all read',
//                             style: TextStyle(
//                               color: gold,
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       if (_notifications.isNotEmpty)
//                         IconButton(
//                           tooltip: 'Clear all',
//                           onPressed: _clearAll,
//                           icon: const Icon(
//                             Icons.delete_outline_rounded,
//                             color: Colors.white70,
//                             size: 22,
//                           ),
//                         ),
//                     ],
//                   ),
//
//                   // ── Unread badge ───────────────────────
//                   if (_unreadCount > 0)
//                     Padding(
//                       padding: const EdgeInsets.only(left: 16, bottom: 4),
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: gold.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(
//                             color: gold.withOpacity(0.5),
//                           ),
//                         ),
//                         child: Text(
//                           '$_unreadCount unread',
//                           style: const TextStyle(
//                             color: gold,
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                   const SizedBox(height: 10),
//
//                   // ── Filter Chips ───────────────────────
//                   SizedBox(
//                     height: 36,
//                     child: ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       padding: const EdgeInsets.symmetric(horizontal: 4),
//                       itemCount: _filters.length,
//                       separatorBuilder: (_, __) =>
//                       const SizedBox(width: 8),
//                       itemBuilder: (ctx, i) {
//                         final filter = _filters[i];
//                         final isActive = _selectedFilter == filter;
//                         return GestureDetector(
//                           onTap: () =>
//                               setState(() => _selectedFilter = filter),
//                           child: AnimatedContainer(
//                             duration: const Duration(milliseconds: 200),
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 8,
//                             ),
//                             decoration: BoxDecoration(
//                               color: isActive
//                                   ? gold
//                                   : Colors.white.withOpacity(0.12),
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(
//                                 color: isActive
//                                     ? gold
//                                     : Colors.white.withOpacity(0.3),
//                               ),
//                             ),
//                             child: Text(
//                               filter,
//                               style: TextStyle(
//                                 color: isActive
//                                     ? darkBurgundy
//                                     : Colors.white,
//                                 fontSize: 12,
//                                 fontWeight: isActive
//                                     ? FontWeight.w700
//                                     : FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // ── Notification List ──────────────────────────
//             Expanded(
//               child: _filtered.isEmpty
//                   ? _buildEmptyState()
//                   : ListView.separated(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 12,
//                   horizontal: 16,
//                 ),
//                 itemCount: _filtered.length,
//                 separatorBuilder: (_, __) =>
//                 const SizedBox(height: 10),
//                 itemBuilder: (ctx, index) {
//                   final notif = _filtered[index];
//                   return _NotificationCard(
//                     notification: notif,
//                     onTap: () => _markRead(notif.id),
//                     onDelete: () => _delete(notif.id),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ── Empty State ─────────────────────────────────────────
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             height: 90,
//             width: 90,
//             decoration: BoxDecoration(
//               color: burgundy.withOpacity(0.08),
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(
//               Icons.notifications_off_outlined,
//               color: burgundy,
//               size: 44,
//             ),
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             'No Notifications',
//             style: TextStyle(
//               color: darkBurgundy,
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'You\'re all caught up! 🎉\nCheck back later for updates.',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.grey.shade500,
//               fontSize: 13,
//               height: 1.5,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════
// // 🃏 Notification Card Widget
// // ════════════════════════════════════════════════════════
// class _NotificationCard extends StatelessWidget {
//   final AppNotification notification;
//   final VoidCallback onTap;
//   final VoidCallback onDelete;
//
//   static const Color burgundy = Color(0xFF8E2945);
//   static const Color darkBurgundy = Color(0xFF4C1026);
//   static const Color gold = Color(0xFFE9D8B0);
//
//   const _NotificationCard({
//     required this.notification,
//     required this.onTap,
//     required this.onDelete,
//   });
//
//   // ── Type icon & color ────────────────────────────────
//   IconData get _icon {
//     switch (notification.type) {
//       case 'rental':
//         return Icons.checkroom_rounded;
//       case 'cart':
//         return Icons.shopping_bag_outlined;
//       case 'promo':
//         return Icons.local_offer_outlined;
//       default:
//         return Icons.notifications_outlined;
//     }
//   }
//
//   Color get _iconBg {
//     switch (notification.type) {
//       case 'rental':
//         return burgundy;
//       case 'cart':
//         return const Color(0xFF059669);
//       case 'promo':
//         return const Color(0xFFD97706);
//       default:
//         return Colors.blueGrey;
//     }
//   }
//
//   String get _timeAgo {
//     final diff = DateTime.now().difference(notification.time);
//     if (diff.inMinutes < 1) return 'Just now';
//     if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
//     if (diff.inHours < 24) return '${diff.inHours}h ago';
//     return '${diff.inDays}d ago';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dismissible(
//       key: Key(notification.id),
//       direction: DismissDirection.endToStart,
//       background: Container(
//         alignment: Alignment.centerRight,
//         padding: const EdgeInsets.only(right: 20),
//         decoration: BoxDecoration(
//           color: Colors.red.shade400,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: const Icon(
//           Icons.delete_rounded,
//           color: Colors.white,
//           size: 26,
//         ),
//       ),
//       onDismissed: (_) => onDelete(),
//       child: GestureDetector(
//         onTap: onTap,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.all(14),
//           decoration: BoxDecoration(
//             color: notification.isRead
//                 ? Colors.white
//                 : burgundy.withOpacity(0.04),
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(
//               color: notification.isRead
//                   ? Colors.grey.shade200
//                   : burgundy.withOpacity(0.25),
//               width: notification.isRead ? 1 : 1.5,
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.04),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ── Icon ──────────────────────────────────
//               Container(
//                 height: 44,
//                 width: 44,
//                 decoration: BoxDecoration(
//                   color: _iconBg,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   _icon,
//                   color: Colors.white,
//                   size: 22,
//                 ),
//               ),
//
//               const SizedBox(width: 12),
//
//               // ── Content ───────────────────────────────
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             notification.title,
//                             style: TextStyle(
//                               color: darkBurgundy,
//                               fontSize: 13.5,
//                               fontWeight: notification.isRead
//                                   ? FontWeight.w600
//                                   : FontWeight.w800,
//                             ),
//                           ),
//                         ),
//                         // Unread dot
//                         if (!notification.isRead)
//                           Container(
//                             height: 8,
//                             width: 8,
//                             margin: const EdgeInsets.only(left: 6, top: 3),
//                             decoration: const BoxDecoration(
//                               color: burgundy,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       notification.body,
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: 12,
//                         height: 1.4,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       _timeAgo,
//                       style: TextStyle(
//                         color: Colors.grey.shade400,
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }