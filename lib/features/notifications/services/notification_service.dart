import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/navigation/navigator_key.dart';
import '../../../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _channelId = 'skillswap_default';
  static const _channelName = 'SkillSwap';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _messagingReady = false;
  String? _pendingPayload;
  String? _currentUid;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Notifications SkillSwap',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// À appeler une fois dans main(), avant runApp.
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Tunis'));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _handlePayload(response.payload),
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _pendingPayload = launch!.notificationResponse?.payload;
    }
    _initialized = true;
  }

  /// À appeler quand l'utilisatrice est connectée et que l'appli est prête.
  Future<void> onAppReady(String? uid) async {
    _currentUid = uid;
    try {
      await _android?.requestNotificationsPermission();
      await FirebaseMessaging.instance.requestPermission();
      await _setupMessaging();
    } catch (e) {
      debugPrint('Notifications : $e');
    }

    final pending = _pendingPayload;
    if (pending != null) {
      _pendingPayload = null;
      _handlePayload(pending);
    }
  }

  /// Affiche une notification tout de suite.
  /// [route] : écran à ouvrir au clic (ex. AppRoutes.sessionDetail).
  /// [argument] : argument de la route (ex. l'identifiant de la séance).
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? route,
    String? argument,
  }) async {
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
      payload: _encode(route, argument),
    );
  }

  /// Programme une notification à une date précise (rappel de séance).
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    String? route,
    String? argument,
  }) async {
    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: _details,
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: _encode(route, argument),
    );
  }

  Future<void> cancel(int id) => _plugin.cancel(id: id);

  String? _encode(String? route, String? argument) {
    if (route == null) return null;
    return argument == null ? route : '$route|$argument';
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final nav = rootNavigatorKey.currentState;
    if (nav == null) {
      _pendingPayload = payload;
      return;
    }
    final parts = payload.split('|');
    nav.pushNamed(parts.first, arguments: parts.length > 1 ? parts[1] : null);
  }

  void _openFromMessage(RemoteMessage message) {
    final route = message.data['route'];
    if (route == null) return;
    _handlePayload(_encode(route, message.data['arg']));
  }

  Future<void> _setupMessaging() async {
    final messaging = FirebaseMessaging.instance;

    // ignore: deprecated_member_use
    final token = await messaging.getToken();
    debugPrint('FCM token : $token');
    final uid = _currentUid;
    if (uid != null) await _saveToken(uid, token);

    if (_messagingReady) return;
    _messagingReady = true;

    // ignore: deprecated_member_use
    messaging.onTokenRefresh.listen((newToken) {
      final current = _currentUid;
      if (current != null) _saveToken(current, newToken);
    });

    // Application ouverte : on affiche le message avec une notification locale.
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      show(
        id: message.hashCode,
        title: notification.title ?? 'SkillSwap',
        body: notification.body ?? '',
        route: message.data['route'],
        argument: message.data['arg'],
      );
    });

    // Application en arrière-plan : clic sur la notification.
    FirebaseMessaging.onMessageOpenedApp.listen(_openFromMessage);

    // Application fermée : clic sur la notification.
    final initial = await messaging.getInitialMessage();
    if (initial != null) _openFromMessage(initial);
  }

  Future<void> _saveToken(String uid, String? token) async {
    if (token == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Enregistrement du jeton impossible : $e');
    }
  }
}
