import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service untuk mengelola notifikasi lokal
/// 
/// Service ini menggunakan Singleton Pattern sehingga hanya ada satu instance
/// di seluruh aplikasi. Digunakan untuk menampilkan notifikasi ketika
/// status pesanan berubah.
class NotificationService {
  // ============================================
  // SINGLETON PATTERN
  // ============================================
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Instance plugin notifikasi
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  // ============================================
  // INISIALISASI
  // ============================================
  /// Inisialisasi notification service
  /// Harus dipanggil di main.dart sebelum runApp()
  Future<void> init() async {
    // ----- Android Settings -----
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); 

    // ----- iOS Settings (Darwin) -----
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    // ----- Gabungkan Settings -----
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    // ----- Inisialisasi Plugin -----
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // ============================================
  // FUNGSI MENAMPILKAN NOTIFIKASI
  // ============================================
  /// Menampilkan notifikasi dengan parameter yang diberikan
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'kampusmeal_order_channel',      // Channel ID (unik per app)
      'Status Pesanan',                // Nama Channel (tampil di settings)
      channelDescription: 'Notifikasi update status pesanan makanan',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  // ============================================
  // NOTIFIKASI BERDASARKAN STATUS ORDER
  // ============================================
  
  /// Tampilkan notifikasi saat status berubah ke waiting_confirmation
  void notifyWaitingConfirmation(String stallName, int orderId) {
    showNotification(
      id: orderId,
      title: "Pembayaran Terkirim 📤",
      body: "Menunggu konfirmasi dari $stallName",
    );
  }

  /// Tampilkan notifikasi saat status berubah ke processing
  void notifyProcessing(String stallName, int orderId) {
    showNotification(
      id: orderId,
      title: "Pesanan Dikonfirmasi 🍳",
      body: "$stallName sedang menyiapkan pesananmu!",
    );
  }

  /// Tampilkan notifikasi saat status berubah ke ready (pickup)
  void notifyReadyPickup(String stallName, int orderId) {
    showNotification(
      id: orderId,
      title: "Pesanan Siap Diambil 🛒",
      body: "Silakan ambil pesananmu di $stallName",
    );
  }

  /// Tampilkan notifikasi saat status berubah ke ready (delivery)
  void notifyReadyDelivery(String stallName, int orderId) {
    showNotification(
      id: orderId,
      title: "Pesanan Dikirim 🛵",
      body: "Driver sedang mengantar pesanan dari $stallName",
    );
  }

  /// Tampilkan notifikasi saat status berubah ke completed
  void notifyCompleted(String stallName, int orderId) {
    showNotification(
      id: orderId,
      title: "Pesanan Selesai ✅",
      body: "Selamat menikmati makanan dari $stallName!",
    );
  }

  /// Tampilkan notifikasi saat status berubah ke rejected
  void notifyRejected(String stallName, String? reason, int orderId) {
    showNotification(
      id: orderId,
      title: "Pesanan Ditolak ❌",
      body: reason != null && reason.isNotEmpty 
          ? "$stallName: $reason" 
          : "Pesananmu di $stallName tidak dapat diproses",
    );
  }
}
