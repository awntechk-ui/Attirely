import 'package:flutter/material.dart';

// ════════════════════════════════════════════════════════
// 📦 AppNotification Model
// ════════════════════════════════════════════════════════
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // 'rental' | 'cart' | 'promo' | 'general'
  final DateTime time;
  final IconData icon;
  final Color iconColor;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.time,
    required this.icon,
    required this.iconColor,
    this.isRead = false,
  });
}

// ════════════════════════════════════════════════════════
// 🗄️ NotificationStore — Single Source of Truth
// ════════════════════════════════════════════════════════
class NotificationStore extends ChangeNotifier {
  // ── Singleton ──────────────────────────────────────────
  NotificationStore._();
  static final NotificationStore instance = NotificationStore._();

  // ── Internal list ──────────────────────────────────────
  final List<AppNotification> _notifications = [];

  // ── Public read-only list ──────────────────────────────
  List<AppNotification> get notifications =>
      List.unmodifiable(_notifications);

  // ── Unread count ───────────────────────────────────────
  int get unreadCount =>
      _notifications.where((n) => !n.isRead).length;

  // ── Add a new notification ─────────────────────────────
  void add({
    required String title,
    required String body,
    required String type,
    required IconData icon,
    required Color iconColor,
  }) {
    _notifications.insert(
      0, // ← Newest first
      AppNotification(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        time: DateTime.now(),
        icon: icon,
        iconColor: iconColor,
        isRead: false,
      ),
    );
    notifyListeners();
  }

  // ── Mark one as read ───────────────────────────────────
  void markRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  // ── Mark all as read ───────────────────────────────────
  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  // ── Delete one ─────────────────────────────────────────
  void delete(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  // ── Clear all ──────────────────────────────────────────
  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  // ── Filtered list ──────────────────────────────────────
  List<AppNotification> filtered(String filter) {
    if (filter == 'All') return notifications;

    final typeMap = {
      'Rentals': 'rental',
      'Cart': 'cart',
      'Promos': 'promo',
      'General': 'general',
    };

    final type = typeMap[filter];
    if (type == null) return notifications;

    return _notifications.where((n) => n.type == type).toList();
  }
}