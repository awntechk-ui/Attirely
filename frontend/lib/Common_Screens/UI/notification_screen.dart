import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:attirely/core/app_dimensions.dart';

import '../../Common_Screens/services/notification_store.dart';
import '../../Common_Screens/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color burgundy = Color(0xFF8E2945);
  static const Color darkBurgundy = Color(0xFF4C1026);
  static const Color gold = Color(0xFFE9D8B0);
  static const Color cream = Color(0xFFFFFCF8);

  static const LinearGradient topGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C1026), Color(0xFF64172F), Color(0xFF4C1026)],
  );

  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Rentals', 'Cart', 'Promos', 'General'];

  NotificationStore get _store => NotificationStore.instance;

  // --------------------------------------------------
  // CLEAR ALL
  // --------------------------------------------------

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r(16)),
        ),
        title: Text(
          'Clear All?',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: darkBurgundy,
            fontSize: AppDimensions.w(20),
          ),
        ),
        content: Text(
          'This will remove all your notifications.',
          style: TextStyle(fontSize: AppDimensions.w(13)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey,
                fontSize: AppDimensions.w(14),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: burgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.r(10)),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Clear All',
              style: TextStyle(fontSize: AppDimensions.w(14)),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _store.clearAll();
      await NotificationService.cancelAll();
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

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
                // HEADER
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    AppDimensions.w(16),
                    statusBarHeight + AppDimensions.h(10),
                    AppDimensions.w(16),
                    AppDimensions.h(16),
                  ),
                  decoration: BoxDecoration(
                    gradient: topGradient,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(AppDimensions.r(24)),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TITLE ROW
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: AppDimensions.r(20),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Notifications',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: AppDimensions.w(20),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (unreadCount > 0)
                            TextButton(
                              onPressed: _store.markAllRead,
                              child: Text(
                                'Mark all read',
                                style: TextStyle(
                                  color: gold,
                                  fontSize: AppDimensions.w(12),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (hasAny)
                            IconButton(
                              tooltip: 'Clear all',
                              onPressed: _clearAll,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white70,
                                size: AppDimensions.r(22),
                              ),
                            ),
                        ],
                      ),

                      // UNREAD BADGE
                      if (unreadCount > 0)
                        Padding(
                          padding: EdgeInsets.only(
                            left: AppDimensions.w(16),
                            bottom: AppDimensions.h(4),
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppDimensions.w(10),
                              vertical: AppDimensions.h(4),
                            ),
                            decoration: BoxDecoration(
                              color: gold.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(
                                AppDimensions.r(20),
                              ),
                              border: Border.all(color: gold.withOpacity(0.5)),
                            ),
                            child: Text(
                              '$unreadCount unread',
                              style: TextStyle(
                                color: gold,
                                fontSize: AppDimensions.w(11),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: AppDimensions.h(10)),

                      // FILTER CHIPS
                      SizedBox(
                        height: AppDimensions.h(36),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.w(4),
                          ),
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(width: AppDimensions.w(8)),
                          itemBuilder: (ctx, i) {
                            final filter = _filters[i];
                            final isActive = _selectedFilter == filter;

                            return GestureDetector(
                              onTap: () {
                                setState(() => _selectedFilter = filter);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppDimensions.w(16),
                                  vertical: AppDimensions.h(8),
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? gold
                                      : Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.r(20),
                                  ),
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
                                    fontSize: AppDimensions.w(12),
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

                // NOTIFICATION LIST
                Expanded(
                  child: filtered.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: EdgeInsets.symmetric(
                            vertical: AppDimensions.h(12),
                            horizontal: AppDimensions.w(16),
                          ),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: AppDimensions.h(10)),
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

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: AppDimensions.h(90),
            width: AppDimensions.w(90),
            decoration: BoxDecoration(
              color: burgundy.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              color: burgundy,
              size: AppDimensions.r(44),
            ),
          ),
          SizedBox(height: AppDimensions.h(20)),
          Text(
            'No Notifications',
            style: TextStyle(
              color: darkBurgundy,
              fontSize: AppDimensions.w(18),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppDimensions.h(8)),
          Text(
            'You\'re all caught up! 🎉\nCheck back later for updates.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: AppDimensions.w(13),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// NOTIFICATION CARD
// --------------------------------------------------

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
        padding: EdgeInsets.only(right: AppDimensions.w(20)),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(AppDimensions.r(16)),
        ),
        child: Icon(
          Icons.delete_rounded,
          color: Colors.white,
          size: AppDimensions.r(26),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(AppDimensions.w(14)),
          decoration: BoxDecoration(
            color: notification.isRead
                ? Colors.white
                : burgundy.withOpacity(0.04),
            borderRadius: BorderRadius.circular(AppDimensions.r(16)),
            border: Border.all(
              color: notification.isRead
                  ? Colors.grey.shade200
                  : burgundy.withOpacity(0.25),
              width: notification.isRead ? 1 : AppDimensions.r(1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: AppDimensions.r(8),
                offset: Offset(0, AppDimensions.h(2)),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ICON
              Container(
                height: AppDimensions.h(44),
                width: AppDimensions.w(44),
                decoration: BoxDecoration(
                  color: notification.iconColor,
                  borderRadius: BorderRadius.circular(AppDimensions.r(12)),
                ),
                child: Icon(
                  notification.icon,
                  color: Colors.white,
                  size: AppDimensions.r(22),
                ),
              ),

              SizedBox(width: AppDimensions.w(12)),

              // CONTENT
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
                              fontSize: AppDimensions.w(13.5),
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            height: AppDimensions.h(8),
                            width: AppDimensions.w(8),
                            margin: EdgeInsets.only(
                              left: AppDimensions.w(6),
                              top: AppDimensions.h(3),
                            ),
                            decoration: const BoxDecoration(
                              color: burgundy,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: AppDimensions.h(4)),
                    Text(
                      notification.body,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: AppDimensions.w(12),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: AppDimensions.h(6)),
                    Text(
                      _timeAgo,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: AppDimensions.w(11),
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
