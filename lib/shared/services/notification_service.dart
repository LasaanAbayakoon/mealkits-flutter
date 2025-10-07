import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static NotificationService get instance => _instance;
  NotificationService._internal();

  static final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  /// Initialize the notification service
  static Future<void> initialize() async {
    if (_isInitialized) return;

    debugPrint('🔔 Initializing NotificationService...');

    try {
      // Android initialization settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings (if needed in the future)
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // Combined initialization settings
      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      // Initialize the plugin
      final bool? initialized = await _notifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      if (initialized ?? false) {
        _isInitialized = true;
        debugPrint('✅ NotificationService initialized successfully');
        
        // Request notification permissions for Android 13+
        await _requestPermissions();
      } else {
        debugPrint('❌ Failed to initialize NotificationService');
      }
    } catch (e) {
      debugPrint('❌ Error initializing NotificationService: $e');
    }
  }

  /// Request notification permissions
  static Future<void> _requestPermissions() async {
    try {
      // For Android 13+ (API level 33+), we need to request notification permission
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        final bool? granted = await androidImplementation.requestNotificationsPermission();
        
        if (granted ?? false) {
          debugPrint('✅ Notification permissions granted');
        } else {
          debugPrint('⚠️ Notification permissions denied');
        }
      }
    } catch (e) {
      debugPrint('❌ Error requesting notification permissions: $e');
    }
  }

  /// Handle notification response (when user taps on notification)
  static void _onNotificationResponse(NotificationResponse response) {
    debugPrint('🔔 Notification tapped: ${response.payload}');
    
    // Handle different notification types based on payload
    if (response.payload != null) {
      switch (response.payload) {
        case 'order_confirmed':
          debugPrint('📦 Order confirmation notification tapped');
          // You can add navigation logic here if needed
          break;
        default:
          debugPrint('🔔 Unknown notification payload: ${response.payload}');
      }
    }
  }

  /// Show order confirmation notification
  static Future<void> showOrderConfirmationNotification({
    required String customerName,
    required double totalAmount,
    required String orderId,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      debugPrint('🔔 Showing order confirmation notification...');

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'order_channel', // Channel ID
        'Order Notifications', // Channel name
        channelDescription: 'Notifications for order confirmations and updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFF10B981), // Green color matching your app theme
        enableVibration: true,
        playSound: true,
        showWhen: true,
        when: null, // Will use current time
        styleInformation: BigTextStyleInformation(
          'Your order has been confirmed and is being prepared. You will receive updates on your order status.',
          contentTitle: '🎉 Order Confirmed!',
          summaryText: 'MealKits',
        ),
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notifications.show(
        0, // Notification ID
        '🎉 Order Confirmed!', // Title
        'Thank you $customerName! Your order (\$${totalAmount.toStringAsFixed(2)}) has been confirmed.', // Body
        platformDetails,
        payload: 'order_confirmed', // Custom data
      );

      debugPrint('✅ Order confirmation notification sent successfully');
    } catch (e) {
      debugPrint('❌ Error showing order confirmation notification: $e');
    }
  }

  /// Show delivery update notification
  static Future<void> showDeliveryUpdateNotification({
    required String status,
    required String estimatedTime,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      debugPrint('🚚 Showing delivery update notification...');

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'delivery_channel',
        'Delivery Notifications',
        channelDescription: 'Notifications for delivery status updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFF10B981),
        enableVibration: true,
        playSound: true,
        showWhen: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notifications.show(
        1, // Notification ID
        '🚚 Delivery Update',
        'Your order is $status. Estimated delivery: $estimatedTime',
        platformDetails,
        payload: 'delivery_update',
      );

      debugPrint('✅ Delivery update notification sent successfully');
    } catch (e) {
      debugPrint('❌ Error showing delivery update notification: $e');
    }
  }

  /// Show promotional notification
  static Future<void> showPromotionalNotification({
    required String title,
    required String message,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      debugPrint('🎁 Showing promotional notification...');

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'promo_channel',
        'Promotional Notifications',
        channelDescription: 'Notifications for promotions and special offers',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFF10B981),
        enableVibration: false,
        playSound: false,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notifications.show(
        2, // Notification ID
        title,
        message,
        platformDetails,
        payload: 'promotion',
      );

      debugPrint('✅ Promotional notification sent successfully');
    } catch (e) {
      debugPrint('❌ Error showing promotional notification: $e');
    }
  }

  /// Cancel a specific notification
  static Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      debugPrint('🔕 Cancelled notification with ID: $id');
    } catch (e) {
      debugPrint('❌ Error cancelling notification: $e');
    }
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      debugPrint('🔕 Cancelled all notifications');
    } catch (e) {
      debugPrint('❌ Error cancelling all notifications: $e');
    }
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        return await androidImplementation.areNotificationsEnabled() ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error checking notification permissions: $e');
      return false;
    }
  }

  /// Get notification permission status
  static Future<void> checkPermissionStatus() async {
    try {
      final bool enabled = await areNotificationsEnabled();
      debugPrint('🔔 Notifications enabled: $enabled');
    } catch (e) {
      debugPrint('❌ Error checking notification status: $e');
    }
  }
}