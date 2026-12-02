import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';

class NotificationService {
  static int _id() =>
      DateTime.now().millisecondsSinceEpoch.remainder(100000);

  // ════════════════════════════════════════════════
  // 🛍️ RENTAL NOTIFICATIONS (Core for Attirely)
  // ════════════════════════════════════════════════

  /// Notify user their rental request was approved
  static Future<void> rentalApproved({
    required String outfitName,
    required String rentalId,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'rental_channel',
        actionType: ActionType.Default,
        title: '🎉 Rental Approved!',
        body: 'Your rental for "$outfitName" has been approved.',
        payload: {'route': '/rentals', 'rentalId': rentalId},
        notificationLayout: NotificationLayout.Default,
        color: const Color(0xFF8E2945),
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'VIEW_RENTAL',
          label: '👗 View Rental',
          actionType: ActionType.Default,
        ),
      ],
    );
  }

  /// Notify user their rental request was rejected
  static Future<void> rentalRejected({
    required String outfitName,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'rental_channel',
        actionType: ActionType.Default,
        title: '❌ Rental Unavailable',
        body:
        '"$outfitName" is currently unavailable. Browse similar styles!',
        payload: {'route': '/rentals'},
        notificationLayout: NotificationLayout.Default,
        color: const Color(0xFF8E2945),
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'BROWSE',
          label: '🔍 Browse More',
          actionType: ActionType.Default,
        ),
      ],
    );
  }

  /// Notify lender of a new rental request on their outfit
  static Future<void> newRentalRequest({
    required String requesterName,
    required String outfitName,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'rental_channel',
        actionType: ActionType.Default,
        title: '📩 New Rental Request!',
        body: '$requesterName wants to rent your "$outfitName".',
        payload: {'route': '/outfits'},
        notificationLayout: NotificationLayout.Default,
        color: const Color(0xFF8E2945),
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'APPROVE',
          label: '✅ Approve',
          actionType: ActionType.SilentAction,
        ),
        NotificationActionButton(
          key: 'REJECT',
          label: '❌ Reject',
          actionType: ActionType.SilentAction,
          isDangerousOption: true,
        ),
      ],
    );
  }

  /// Rental return reminder
  static Future<void> returnReminder({
    required String outfitName,
    required DateTime returnDate,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'rental_channel',
        actionType: ActionType.Default,
        title: '⏰ Return Reminder',
        body:
        'Please return "$outfitName" by ${_formatDate(returnDate)}.',
        payload: {'route': '/rentals'},
        notificationLayout: NotificationLayout.Default,
        color: const Color(0xFF8E2945),
      ),
    );
  }

  // ════════════════════════════════════════════════
  // 🛒 CART NOTIFICATIONS
  // ════════════════════════════════════════════════

  static Future<void> itemAddedToCart({
    required String outfitName,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'general_channel',
        actionType: ActionType.Default,
        title: '🛍️ Added to Cart!',
        body: '"$outfitName" is in your cart. Complete your rental!',
        payload: {'route': '/cart'},
        notificationLayout: NotificationLayout.Default,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'VIEW_CART',
          label: '🛒 View Cart',
          actionType: ActionType.Default,
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════
  // 🎁 PROMOTIONAL NOTIFICATIONS
  // ════════════════════════════════════════════════

  static Future<void> promoNotification({
    required String title,
    required String body,
    String? imageUrl,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'promo_channel',
        actionType: ActionType.Default,
        title: title,
        body: body,
        bigPicture: imageUrl,
        notificationLayout: imageUrl != null
            ? NotificationLayout.BigPicture
            : NotificationLayout.Default,
        hideLargeIconOnExpand: true,
      ),
    );
  }

  // ════════════════════════════════════════════════
  // 🔔 GENERAL NOTIFICATIONS
  // ════════════════════════════════════════════════

  static Future<void> generalNotification({
    required String title,
    required String body,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: _id(),
        channelKey: 'general_channel',
        actionType: ActionType.Default,
        title: title,
        body: body,
        payload: payload,
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  // ════════════════════════════════════════════════
  // ❌ CANCEL
  // ════════════════════════════════════════════════
  static Future<void> cancelAll() async =>
      AwesomeNotifications().cancelAll();

  static Future<void> cancelById(int id) async =>
      AwesomeNotifications().cancel(id);

  // ─── Helper ──────────────────────────────────────
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}