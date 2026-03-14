import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/qibla_controller.dart';
import '../../core/theme/colors.dart';
import 'widgets/category_card.dart';
import 'widgets/stats_card.dart';
import 'widgets/prayer_times_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    // Pre-initialize Qibla to ensure it's ready for the dashboard
    Get.lazyPut(() => QiblaController());
    Get.find<QiblaController>().initQibla(); // Trigger immediate fetch

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.background,
            surfaceTintColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              title: Text(
                'مأمن الأذكار',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  fontFamily: 'Amiri', // Assuming Amiri is available if aimed for Islamic feel
                ),
              ),
              centerTitle: false,
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.settings_outlined, color: AppColors.primary, size: 22),
                ),
                onPressed: () => Get.toNamed('/settings'),
              ),
              const SizedBox(width: 12),
            ],
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeSection(context),
                    const SizedBox(height: 24),
                    const PrayerTimesWidget(),
                    const SizedBox(height: 32),
                    StatsCard(stats: controller.dailyStats.value),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الأقسام الرئيسية',
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.toNamed('/stats'),
                          child: Text(
                            'الإحصائيات',
                            style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: controller.categories.length,
                      itemBuilder: (context, index) {
                        final category = controller.categories[index];
                        return CategoryCard(
                          category: category,
                          onTap: () => _handleCategoryTap(category),
                        );
                      },
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'السلام عليكم ورحمة الله',
              style: context.textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            const Text('✨', style: TextStyle(fontSize: 16)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'تقبل الله طاعتكم',
          style: TextStyle(
            color: AppColors.primary.withValues(alpha: 0.7),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _handleCategoryTap(dynamic category) {
    if (category.name == 'القبلة') {
      Get.toNamed('/qibla');
    } else if (category.name == 'تسبيح') {
      Get.toNamed('/tasbeeh');
    } else if (category.name == 'أذكاري') {
      Get.toNamed('/custom-azkar');
    } else {
      Get.toNamed('/category-details', arguments: category);
    }
  }
}
