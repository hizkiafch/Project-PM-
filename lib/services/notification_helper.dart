import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/tugas.dart';

class NotificationHelper {
  static final NotificationHelper _instance = NotificationHelper._internal();
  factory NotificationHelper() => _instance;
  NotificationHelper._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings: initSettings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> jadwalkanPengingatTugas(Tugas tugas) async {
    if (kIsWeb) return;

    const androidDetails = AndroidNotificationDetails(
      'tugasku_deadline_channel',
      'Pengingat Deadline Tugas',
      channelDescription: 'Notifikasi pengingat tenggat waktu tugas kuliah',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    // Jadwalkan pengingat 1 jam sebelum deadline
    final waktuPengingat = tugas.deadline.subtract(const Duration(hours: 1));

    if (waktuPengingat.isAfter(DateTime.now())) {
      await _plugin.zonedSchedule(
        id: tugas.id,
        title: 'Deadline Sebentar Lagi: ${tugas.mataKuliah}',
        body:
            'Tugas "${tugas.judul}" jatuh tempo pukul ${DateFormat('HH:mm').format(tugas.deadline)}',
        scheduledDate: tz.TZDateTime.from(waktuPengingat, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } else {
      await _plugin.show(
        id: tugas.id,
        title: 'Pengingat Tugas Aktif: ${tugas.mataKuliah}',
        body: 'Segera selesaikan "${tugas.judul}" sebelum tenggat!',
        notificationDetails: details,
      );
    }
  }

  Future<void> batalkanPengingat(int id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id: id);
  }
}