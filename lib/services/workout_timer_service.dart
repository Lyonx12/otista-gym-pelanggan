import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'notification_service.dart';

/// Global singleton service yang mengelola timer latihan.
/// Meng-extend ChangeNotifier agar UI bisa listen perubahannya via Provider.
/// Meng-extend WidgetsBindingObserver agar bisa mendeteksi kapan app di-background.
class WorkoutTimerService extends ChangeNotifier
    with WidgetsBindingObserver {
  // ───────────────────────── Singleton ─────────────────────────
  static final WorkoutTimerService _instance =
      WorkoutTimerService._internal();
  factory WorkoutTimerService() => _instance;
  WorkoutTimerService._internal() {
    WidgetsBinding.instance.addObserver(this);
  }

  // ───────────────────────── State ─────────────────────────
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  bool _isActive = false;

  bool get isActive => _isActive;
  Duration get elapsed => _stopwatch.elapsed;

  String get formattedTime {
    final s = _stopwatch.elapsed.inSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${sec.toString().padLeft(2, '0')}';
  }

  // ───────────────────────── Overlay Bubble ─────────────────────────
  OverlayEntry? _overlayEntry;
  bool _bubbleVisible = false;

  /// Tampilkan floating bubble. Dipanggil saat keluar dari ProgressScreen
  /// dan timer masih aktif.
  void showBubble(BuildContext context) {
    if (_bubbleVisible || !_isActive) return;
    _bubbleVisible = true;

    _overlayEntry = OverlayEntry(
      builder: (_) => _TimerBubble(service: this),
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
  }

  /// Sembunyikan floating bubble. Dipanggil saat kembali ke ProgressScreen
  /// atau timer selesai.
  void hideBubble() {
    if (!_bubbleVisible) return;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _bubbleVisible = false;
  }

  void _refreshBubble() {
    if (_bubbleVisible) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  // ───────────────────────── Timer Control ─────────────────────────
  void startWorkout() {
    _stopwatch.start();
    _isActive = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
      _refreshBubble();
    });
    notifyListeners();
  }

  Future<void> stopWorkout(BuildContext context) async {
    _stopwatch.stop();
    _isActive = false;
    _ticker?.cancel();
    hideBubble();
    await NotificationService().cancelTimerNotification();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null && _stopwatch.elapsed.inSeconds > 5) {
      final durasiDetik = _stopwatch.elapsed.inSeconds;
      final durasiString = formattedTime;

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('riwayat_latihan')
            .add({
          'durasi_detik': durasiDetik,
          'durasi_string': durasiString,
          'tanggal': FieldValue.serverTimestamp(),
          'keterangan': 'Sesi Latihan Mandiri',
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Latihan selesai! Waktu berhasil dicatat.')),
          );
        }
      } catch (e) {
        debugPrint('Gagal menyimpan riwayat latihan: $e');
      }
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Latihan terlalu singkat untuk dicatat (Minimal 5 Detik).'),
          backgroundColor: Colors.orange,
        ),
      );
    }
    notifyListeners();
  }

  void resetWorkout() {
    _stopwatch.stop();
    _stopwatch.reset();
    _isActive = false;
    _ticker?.cancel();
    hideBubble();
    NotificationService().cancelTimerNotification();
    notifyListeners();
  }

  // ───────────────────────── App Lifecycle ─────────────────────────
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _isActive) {
      // App di-background saat timer aktif → tampilkan notifikasi statis
      NotificationService().showTimerNotification(formattedTime);
    } else if (state == AppLifecycleState.resumed) {
      // App kembali ke foreground → hapus notifikasi
      NotificationService().cancelTimerNotification();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating Bubble Widget
// ─────────────────────────────────────────────────────────────────────────────

class _TimerBubble extends StatefulWidget {
  final WorkoutTimerService service;
  const _TimerBubble({required this.service});

  @override
  State<_TimerBubble> createState() => _TimerBubbleState();
}

class _TimerBubbleState extends State<_TimerBubble> {
  double _posX = 20;
  double _posY = 120;

  @override
  Widget build(BuildContext context) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final neonColor =
        Theme.of(context).colorScheme.primaryContainer;

    return Positioned(
      left: _posX,
      top: _posY,
      child: GestureDetector(
        // Drag untuk memindahkan bubble
        onPanUpdate: (details) {
          setState(() {
            _posX += details.delta.dx;
            _posY += details.delta.dy;
          });
        },
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              // Background: hitam semi-transparan di dark, putih semi-transparan di light
              color: isDark
                  ? Colors.black.withValues(alpha: 0.45)
                  : Colors.white.withValues(alpha: 0.50),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: neonColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: neonColor.withValues(alpha: 0.60),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Text(
              widget.service.formattedTime,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                // Teks transparan dengan shadow neon sebagai efek "glow"
                foreground: Paint()
                  ..color = neonColor.withValues(alpha: 0.0),
                shadows: [
                  Shadow(
                    color: neonColor,
                    blurRadius: 12,
                  ),
                  Shadow(
                    color: neonColor.withValues(alpha: 0.80),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

