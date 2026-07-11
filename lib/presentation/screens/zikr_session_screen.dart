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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          controller.category.name,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.refresh_rounded),
            onSelected: (value) {
              if (value == 'current') {
                controller.resetCurrentZikr();
              } else if (value == 'all') {
                controller.restart();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'current',
                child: Row(
                  children: [
                    Icon(Icons.replay_circle_filled_rounded, size: 20, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('تصفير الذكر الحالي'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('تصفير الورد كاملاً'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Obx(() {
        return Column(
          children: [
            _buildLinearProgress(controller),
            Expanded(
              child: GestureDetector(
                onTap: controller.increment,
                behavior: HitTestBehavior.opaque,
                child: PageView.builder(
                  controller: pageController,
                  itemCount: controller.azkar.length,
                  onPageChanged: (index) {
                    controller.onPageChanged(index);
                  },
                  itemBuilder: (context, index) {
                    final zikr = controller.azkar[index];
                    final isActive = controller.currentIndex.value == index;

                    return AnimatedScale(
                      scale: isActive ? 1.0 : 0.95,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: isActive ? 1.0 : 0.4,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 24,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                            child: Text(
                                              zikr.title,
                                              style: GoogleFonts.outfit(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(32),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(32),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withValues(alpha: 0.06),
                                                  blurRadius: 32,
                                                  offset: const Offset(0, 16),
                                                ),
                                              ],
                                              border: Border.all(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.04),
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  zikr.text,
                                                  style: GoogleFonts.amiri(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.8,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                                if (zikr.reference != null &&
                                                    zikr
                                                        .reference!
                                                        .isNotEmpty) ...[
                                                  const SizedBox(height: 24),
                                                  Divider(
                                                    color: AppColors
                                                        .textSecondary
                                                        .withValues(alpha: 0.1),
                                                    thickness: 1,
                                                  ),
                                                  const SizedBox(height: 20),
                                                  Text(
                                                    zikr.reference!,
                                                    style: GoogleFonts.outfit(
                                                      color: AppColors
                                                          .textSecondary
                                                          .withValues(
                                                            alpha: 0.7,
                                                          ),
                                                      fontSize: 13,
                                                      height: 1.6,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _buildCounterDisplay(context, controller),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
      lineHeight: 4.0,
      percent: controller.sessionProgress,
      progressColor: AppColors.primary,
      backgroundColor: AppColors.primary.withValues(alpha: 0.05),
      padding: EdgeInsets.zero,
      barRadius: const Radius.circular(2),
    );
  }

  Widget _buildCounterDisplay(
    BuildContext context,
    ZikrSessionController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: CircularPercentIndicator(
        radius: 55.0,
        lineWidth: 6.0,
        percent: controller.progress,
        center: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(
              () => Text(
                '${controller.currentCount}',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            Obx(
              () => Text(
                'من ${controller.currentZikr.targetCount}',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        progressColor: AppColors.primary,
        backgroundColor: AppColors.primary.withValues(alpha: 0.05),
        circularStrokeCap: CircularStrokeCap.round,
        animateFromLastPercent: true,
        animation: true,
        animationDuration: 200,
      ),
    );
  }

  Widget _buildBottomControls(ZikrSessionController controller) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton.filledTonal(
              onPressed: controller.currentIndex.value > 0
                  ? controller.previous
                  : null,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              tooltip: 'السابق',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                foregroundColor: AppColors.primary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${controller.currentIndex.value + 1} / ${controller.azkar.length}',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed:
                  controller.currentIndex.value < controller.azkar.length - 1
                  ? controller.next
                  : null,
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
              tooltip: 'التالي',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
