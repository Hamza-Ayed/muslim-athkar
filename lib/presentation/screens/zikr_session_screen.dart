import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/zikr_session_controller.dart';
import '../../core/theme/colors.dart';

class ZikrSessionScreen extends StatelessWidget {
  const ZikrSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ZikrSessionController());
    final PageController pageController = PageController();

    // Sync PageController with currentIndex
    ever(controller.currentIndex, (index) {
      if (pageController.hasClients && pageController.page?.round() != index) {
        pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(controller.category.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.restart,
          ),
        ],
      ),
      body: Obx(() {
        return Column(
          children: [
            _buildLinearProgress(controller),
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: controller.azkar.length,
                onPageChanged: (index) {
                  controller.currentIndex.value = index;
                  controller.currentCount.value = 0;
                },
                itemBuilder: (context, index) {
                  final zikr = controller.azkar[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 20),
                                  Text(
                                    zikr.title,
                                    style: context.textTheme.titleMedium?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 32),
                                  GestureDetector(
                                    onTap: controller.increment,
                                    behavior: HitTestBehavior.opaque,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(alpha: 0.05),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        zikr.text,
                                        style: GoogleFonts.amiri(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                          color: AppColors.textPrimary,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                  if (zikr.reference != null && zikr.reference!.isNotEmpty) ...[
                                    const SizedBox(height: 20),
                                    Text(
                                      zikr.reference!,
                                      style: TextStyle(
                                        color: AppColors.textSecondary.withValues(alpha: 0.7),
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildCounterDisplay(context, controller),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
            _buildBottomControls(controller),
          ],
        );
      }),
    );
  }

  Widget _buildLinearProgress(ZikrSessionController controller) {
    return LinearPercentIndicator(
      lineHeight: 6.0,
      percent: controller.sessionProgress,
      progressColor: AppColors.primary,
      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
      padding: EdgeInsets.zero,
      barRadius: const Radius.circular(3),
    );
  }

  Widget _buildCounterDisplay(BuildContext context, ZikrSessionController controller) {
    return GestureDetector(
      onTap: controller.increment,
      child: CircularPercentIndicator(
        radius: 80.0,
        lineWidth: 10.0,
        percent: controller.progress,
        center: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(() => Text(
              '${controller.currentCount.value}',
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            )),
            Obx(() => Text(
              'من ${controller.currentZikr.targetCount}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            )),
          ],
        ),
        progressColor: AppColors.primary,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        circularStrokeCap: CircularStrokeCap.round,
        animateFromLastPercent: true,
      ),
    );
  }

  Widget _buildBottomControls(ZikrSessionController controller) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
       decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: controller.currentIndex.value > 0 ? controller.previous : null,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            tooltip: 'السابق',
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${controller.currentIndex.value + 1} / ${controller.azkar.length}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.currentIndex.value < controller.azkar.length - 1 ? controller.next : null,
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            tooltip: 'التالي',
          ),
        ],
      ),
    );
  }
}
