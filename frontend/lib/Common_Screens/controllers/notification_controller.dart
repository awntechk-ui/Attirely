import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

class NotificationController {
  // ─── App Theme Colors ──────────────────────────────────
  static const Color burgundy = Color(0xFF8E2945);
  static const Color darkBurgundy = Color(0xFF4C1026);
  static const Color gold = Color(0xFFE9D8B0);

  // ─── Initialize ───────────────────────────────────────
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      null, // Uses default app launcher icon
      [
        NotificationChannel(
          channelGroupKey: 'attirely_group',
          channelKey: 'general_channel',
          channelName: 'General Notifications',
          channelDescription: 'General Attirely notifications',
          defaultColor: burgundy,
          ledColor: gold,
          importance: NotificationImportance.High,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
        NotificationChannel(
          channelGroupKey: 'attirely_group',
          channelKey: 'rental_channel',
          channelName: 'Rental Notifications',
          channelDescription: 'Rental request and status updates',
          defaultColor: burgundy,
          ledColor: gold,
          importance: NotificationImportance.Max,
          channelShowBadge: true,
          playSound: true,
          enableVibration: true,
        ),
        NotificationChannel(
          channelGroupKey: 'attirely_group',
          channelKey: 'promo_channel',
          channelName: 'Promotions',
          channelDescription: 'Exclusive deals and offers',
          defaultColor: darkBurgundy,
          ledColor: gold,
          importance: NotificationImportance.Default,
          channelShowBadge: false,
          playSound: true,
        ),
      ],
      channelGroups: [
        NotificationChannelGroup(
          channelGroupKey: 'attirely_group',
          channelGroupName: 'Attirely Notifications',
        ),
      ],
      debug: true, // ← Set false in production
    );
  }

  // ─── Set Listeners ─────────────────────────────────────
  static Future<void> setListeners() async {
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
      onNotificationCreatedMethod: onNotificationCreatedMethod,
      onNotificationDisplayedMethod: onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: onDismissActionReceivedMethod,
    );
  }

  // ─── Request Permission ────────────────────────────────
  static Future<void> requestPermissions(BuildContext context) async {
    final isAllowed =
    await AwesomeNotifications().isNotificationAllowed();

    if (!isAllowed && context.mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.notifications_active_rounded,
                  color: burgundy),
              SizedBox(width: 10),
              Text(
                'Stay Updated!',
                style: TextStyle(
                  color: darkBurgundy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          content: const Text(
            'Allow Attirely to send you notifications for '
                'rental updates, new arrivals, and exclusive offers.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Not Now',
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
              onPressed: () async {
                Navigator.pop(ctx);
                await AwesomeNotifications()
                    .requestPermissionToSendNotifications();
              },
              child: const Text('Allow'),
            ),
          ],
        ),
      );
    }
  }

  // ─── Listeners ─────────────────────────────────────────
  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(
      ReceivedAction action) async {
    debugPrint('🔔 Tapped: ${action.title} | Key: ${action.buttonKeyPressed}');
    debugPrint('📦 Payload: ${action.payload}');
  }

  @pragma('vm:entry-point')
  static Future<void> onNotificationCreatedMethod(
      ReceivedNotification notification) async {
    debugPrint('🆕 Created: ${notification.title}');
  }

  @pragma('vm:entry-point')
  static Future<void> onNotificationDisplayedMethod(
      ReceivedNotification notification) async {
    debugPrint('📢 Displayed: ${notification.title}');
  }

  @pragma('vm:entry-point')
  static Future<void> onDismissActionReceivedMethod(
      ReceivedAction action) async {
    debugPrint('❌ Dismissed: ${action.title}');
  }
}

