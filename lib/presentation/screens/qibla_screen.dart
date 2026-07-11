import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/qibla_controller.dart';
import '../../core/theme/colors.dart';
import 'dart:math' as math;

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QiblaController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('اتجاة القبلة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.initQibla(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_off, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    controller.error.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => controller.initQibla(),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withValues(alpha: 0.05),
                Colors.white,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'مكة المكرمة',
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  double diff = (controller.heading.value - controller.qiblaDirection.value).abs();
                  bool isAligned = diff < 2.0 || diff > 358.0;
                  return Text(
                    '${controller.qiblaDirection.value.toStringAsFixed(1)}°',
                    style: TextStyle(
                      color: isAligned ? AppColors.primary : AppColors.secondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  );
                }),
                const SizedBox(height: 40),
                _buildCompass(controller),
                const SizedBox(height: 60),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'ضع الهاتف في وضع أفقي وقم بتدويره حتى يشير السهم للأعلى نحو الكعبة',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCompass(QiblaController controller) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer Glow/Circle
        Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
        ),
        // Dial (Rotates with phone heading)
        Transform.rotate(
          angle: (controller.heading.value * (math.pi / 180) * -1),
          child: CustomPaint(
            size: const Size(280, 280),
            painter: CompassDialPainter(),
          ),
        ),
        // Qibla Indicator (Rotates relative to dial)
        Transform.rotate(
          angle: ((controller.qiblaDirection.value - controller.heading.value) * (math.pi / 180)),
          child: Column(
            children: [
              const Icon(
                Icons.mosque,
                size: 40,
                color: AppColors.primary,
              ),
              const SizedBox(height: 4),
              Obx(() {
                double diff = (controller.heading.value - controller.qiblaDirection.value).abs();
                while (diff > 180) diff = (360 - diff).abs();
                bool isAligned = diff < 2.0;
                return Icon(
                  Icons.navigation,
                  size: 60,
                  color: isAligned ? AppColors.primary : AppColors.secondary,
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 100), // Push the icon above center
            ],
          ),
        ),
        // Center shadow
        Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
        )
      ],
    );
  }
}

class CompassDialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw main circle
    canvas.drawCircle(center, radius, paint);

    // Draw markings
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < 360; i += 30) {
      final angle = i * math.pi / 180;
      final start = Offset(
        center.dx + (radius - 10) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 10) * math.sin(angle - math.pi / 2),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle - math.pi / 2),
        center.dy + radius * math.sin(angle - math.pi / 2),
      );
      canvas.drawLine(start, end, paint);

      // Draw cardinal points
      if (i % 90 == 0) {
        String text = '';
        switch (i) {
          case 0: text = 'N'; break;
          case 90: text = 'E'; break;
          case 180: text = 'S'; break;
          case 270: text = 'W'; break;
        }
        
        textPainter.text = TextSpan(
          text: text,
          style: TextStyle(
            color: i == 0 ? AppColors.error : AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            center.dx + (radius - 30) * math.cos(angle - math.pi / 2) - textPainter.width / 2,
            center.dy + (radius - 30) * math.sin(angle - math.pi / 2) - textPainter.height / 2,
          ),
        );
      }
    }
    
    // Draw minor markings
    final minorPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
      
    for (int i = 0; i < 360; i += 5) {
      if (i % 30 == 0) continue;
      final angle = i * math.pi / 180;
      final start = Offset(
        center.dx + (radius - 5) * math.cos(angle - math.pi / 2),
        center.dy + (radius - 5) * math.sin(angle - math.pi / 2),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle - math.pi / 2),
        center.dy + radius * math.sin(angle - math.pi / 2),
      );
      canvas.drawLine(start, end, minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
