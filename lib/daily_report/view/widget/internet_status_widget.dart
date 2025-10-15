import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/function/checkinternet.dart';

class InternetStatusWidget extends StatefulWidget {
  final InternetChecker internetChecker;

  const InternetStatusWidget({super.key, required this.internetChecker});

  @override
  State<InternetStatusWidget> createState() => _InternetStatusWidgetState();
}

class _InternetStatusWidgetState extends State<InternetStatusWidget> {
  bool _showWarning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // مراقبة تغيرات الاتصال بالإنترنت
    everAll([
      widget.internetChecker.isHasConnected,
      widget.internetChecker.isConnected,
    ], (_) {
      bool hasConnection = widget.internetChecker.isHasConnected.value;
      bool realInternet = widget.internetChecker.isConnected.value;

      // 📡 إذا لم يوجد اتصال أو الاتصال ضعيف
      if (!hasConnection || (hasConnection && !realInternet)) {
        setState(() => _showWarning = true);

        // ⏱️ أخفِ الإشعار بعد 5 ثوانٍ
        _timer?.cancel();
        _timer = Timer(const Duration(seconds: 5), () {
          if (mounted) setState(() => _showWarning = false);
        });
      } else {
        // ✅ عند عودة الإنترنت، أخفِ الإشعار فورًا
        setState(() => _showWarning = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool hasConnection = widget.internetChecker.isHasConnected.value;
    bool realInternet = widget.internetChecker.isConnected.value;

    // 🚫 إذا لا يوجد إشعار مطلوب، لا ترسم شيء
    if (!_showWarning) return const SizedBox.shrink();

    Color bgColor;
    IconData icon;
    Color iconColor;
    String message;

    if (!hasConnection) {
      bgColor = Colors.red.shade100;
      iconColor = Colors.red.shade700;
      icon = Icons.signal_wifi_off_rounded;
      message = "لا يوجد اتصال بالشبكة. يمكنك العمل محليًا ثم المزامنة لاحقًا.";
    } else {
      bgColor = Colors.orange.shade100;
      iconColor = Colors.orange.shade700;
      icon = Icons.wifi_tethering_error_rounded;
      message = "يوجد اتصال بالشبكة، لكن لا يوجد إنترنت فعلي.\nيمكنك العمل محليًا ثم المزامنة لاحقًا.";
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.3),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: _showWarning
          ? Container(
              key: const ValueKey(1),
              width: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: bgColor.withOpacity(0.3),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(icon, color: iconColor, size: 26)
                      .animate(onPlay: (controller) => controller.repeat(reverse: true))
                      .scaleXY(begin: 1, end: 1.15, duration: 600.ms),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: iconColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.4, end: 0, curve: Curves.easeOut)
          : const SizedBox.shrink(key: ValueKey(2)),
    );
  }
}
