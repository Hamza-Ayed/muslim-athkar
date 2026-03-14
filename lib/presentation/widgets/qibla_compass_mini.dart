import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/qibla_controller.dart';
import '../../core/theme/colors.dart';
import 'dart:math' as math;

class QiblaCompassMini extends StatelessWidget {
  const QiblaCompassMini({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<QiblaController>() 
        ? Get.find<QiblaController>() 
        : Get.put(QiblaController());

    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox(
          width: 80,
          height: 80,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      if (controller.error.isNotEmpty) {
        return GestureDetector(
          onTap: () => controller.initQibla(),
          child: const Icon(Icons.location_off_outlined, color: Colors.white, size: 24),
        );
      }

      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer dial
            Transform.rotate(
              angle: (controller.heading.value * (math.pi / 180) * -1),
              child: CustomPaint(
                size: const Size(100, 100),
                painter: MiniCompassDialPainter(),
              ),
            ),
            // Qibla needle
            Transform.rotate(
              angle: ((controller.qiblaDirection.value - controller.heading.value) * (math.pi / 180)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.navigation,
                    size: 40,
                    color: AppColors.secondary,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 35),
                ],
              ),
            ),
            // Center pin
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class MiniCompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, radius, paint);

    for (int i = 0; i < 360; i += 30) {
      final angle = i * math.pi / 180;
      final start = Offset(
        center.dx + (radius - 5) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 5) * math.sin(angle - math.pi / 2),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle - math.pi / 2),
        center.dy + radius * math.sin(angle - math.pi / 2),
      );
      
      final tickPaint = Paint()
        ..color = i == 0 ? Colors.redAccent : Colors.white70
        ..strokeWidth = i % 90 == 0 ? 2 : 1;
        
      canvas.drawLine(start, end, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
