import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _timerNotifId = 1001;

  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    // v22.x: initialize menggunakan named parameter 'settings'
    await _plugin.initialize(settings: initSettings);
  }

  /// Tampilkan notifikasi persisten saat timer sedang berjalan di background
  Future<void> showTimerNotification(String elapsed) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'workout_timer_channel',
      'Timer Latihan',
      channelDescription: 'Notifikasi untuk timer latihan yang sedang berjalan',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      playSound: false,
      enableVibration: false,
      icon: '@mipmap/launcher_icon',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    // v22.x: show menggunakan named parameters
    await _plugin.show(
      id: _timerNotifId,
      title: '💪 Timer Latihan Sedang Berjalan',
      body: 'Waktu: $elapsed – Kembali ke aplikasi untuk melanjutkan.',
      notificationDetails: details,
    );
  }

  /// Hapus notifikasi timer
  Future<void> cancelTimerNotification() async {
    // v22.x: cancel menggunakan named parameter 'kode'
    await _plugin.cancel(id: _timerNotifId);
  }

  /// Minta izin notifikasi di Android 13+
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Tampilkan notifikasi umum (Pesan, Transaksi, dll)
  Future<void> showGeneralNotification(int id, String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'general_notif_channel',
      'Pemberitahuan Umum',
      channelDescription: 'Notifikasi dari resepsionis atau info gym',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/launcher_icon',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  StreamSubscription? _notifSubscription;

  /// Mulai memantau status login dan mendengarkan notifikasi secara real-time
  void startListeningToAuthAndNotifications() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        _startListeningToNotifications(user.uid);
      } else {
        _notifSubscription?.cancel();
        _notifSubscription = null;
      }
    });
  }

  /// Dengarkan perubahan notifikasi di Firestore untuk user ini
  void _startListeningToNotifications(String kunci_pengguna) {
    _notifSubscription?.cancel(); // Pastikan tidak ada double listener

    bool isInitial = true;
    _notifSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(kunci_pengguna)
        .collection('notifikasi')
        .snapshots()
        .listen((snapshot) {
      if (isInitial) {
        isInitial = false;
        return; // Jangan tampilkan notifikasi pop-up untuk data lama saat aplikasi baru dibuka
      }

      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null && data['belum_dibaca'] == true) {
            String title = data['judul'] ?? 'Pemberitahuan Baru';
            String body = data['pesan'] ?? '';
            int id = change.doc.id.hashCode;
            showGeneralNotification(id, title, body);
          }
        }
      }
    });
  }
}
