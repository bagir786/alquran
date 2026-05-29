import 'package:shimmer/shimmer.dart';
import 'package:alquran/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'widgets/surah_list_item.dart';
import 'widgets/mini_player.dart';
import 'widgets/qari_selector.dart';

/// The main dashboard view of the Al-Quran Player application.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Scrollable Main Content
              Column(
                children: [
                  // Beautiful Glass Header Section
                  _buildHeader(context),

                  // Segmented Tabs
                  _buildTabs(),

                  // Dynamic Body List (Surahs / Qaris)
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: 8,
                          itemBuilder: (context, index) {
                            return Shimmer.fromColors(
                              baseColor: Colors.white.withValues(alpha: 0.05),
                              highlightColor: Colors.white.withValues(
                                alpha: 0.15,
                              ),
                              child: Container(
                                height: 80,
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            );
                          },
                        );
                      }

                      if (controller.errorMessage.value != null) {
                        return _buildErrorState();
                      }

                      return controller.activeTab.value == 0
                          ? _buildSurahList()
                          : _buildQariList();
                    }),
                  ),
                ],
              ),

              // Floating Bottom Mini Player
              const Align(
                alignment: Alignment.bottomCenter,
                child: MiniPlayer(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a highly polished top glass header with app titles, search, and reciter quick-selector.
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.glassCardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Title & Reciter Quick Selector
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Al-Quran Player',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      foreground: Paint()
                        ..shader =
                            const LinearGradient(
                              colors: [
                                AppTheme.primaryLight,
                                AppTheme.accentColor,
                              ],
                            ).createShader(
                              const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                            ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Listen to the Divine Revelation',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Search Field
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.cardBorder, width: 0.8),
            ),
            child: Obx(
              () => TextField(
                onChanged: (val) => controller.searchQuery.value = val,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Search Title or Artist...',
                  hintStyle: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.textSecondary,
                  ),
                  suffixIcon: controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppTheme.textSecondary,
                          ),
                          onPressed: () {
                            // Clear text field contents
                            controller.searchQuery.value = '';
                            FocusScope.of(context).unfocus();
                          },
                        )
                      : const SizedBox.shrink(),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the custom modern pill segmented tab selector.
  Widget _buildTabs() {
    return Obx(() {
      final selectedTab = controller.activeTab.value;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder, width: 0.8),
        ),
        child: Row(
          children: [
            _buildTabItem(0, 'Title', selectedTab == 0),
            _buildTabItem(1, 'Artist', selectedTab == 1),
          ],
        ),
      );
    });
  }

  /// Builds individual tab items inside the pill selector.
  Widget _buildTabItem(int index, String title, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.activeTab.value = index,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  /// List of surahs using our custom SurahListItem.
  Widget _buildSurahList() {
    return Obx(() {
      final list = controller.filteredSurahs;

      if (list.isEmpty) {
        return const Center(
          child: Text(
            'No Surahs found matching your search.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          90,
        ), // Bottom padding for floating player
        itemCount: list.length,
        itemBuilder: (context, index) {
          final surah = list[index];
          return Obx(() {
            final activeSurah = controller.audio.currentSurah.value;
            final isPlaying = controller.audio.isPlaying.value;
            final isActive = activeSurah?.number == surah.number;

            return SurahListItem(
              surah: surah,
              isActive: isActive,
              isPlaying: isPlaying,
              onTap: () => controller.playSurah(surah),
            );
          });
        },
      );
    });
  }

  /// List of reciters showing beautiful circular initial-badges inside card items.
  Widget _buildQariList() {
    return Obx(() {
      final list = controller.filteredQaris;

      if (list.isEmpty) {
        return const Center(
          child: Text(
            'No reciters found matching your search.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          90,
        ), // Bottom padding for floating player
        itemCount: list.length,
        itemBuilder: (context, index) {
          final qari = list[index];
          final isSelected =
              controller.selectedQari.value?.identifier == qari.identifier;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor.withOpacity(0.08)
                  : AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor.withOpacity(0.5)
                    : AppTheme.cardBorder,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: ListTile(
              onTap: () {
                controller.changeQari(qari);
                controller.activeTab.value =
                    0; // Automatically switch back to Surah list
                Get.snackbar(
                  'Reciter Selected',
                  'Now reciting: ${qari.englishName}',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.9),
                  colorText: Colors.white,
                );
              },
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: _buildQariAvatar(qari, isSelected),
              title: Text(
                qari.englishName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected
                      ? AppTheme.primaryLight
                      : AppTheme.textPrimary,
                ),
              ),
              subtitle: Text(
                qari.name,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentColor,
                ),
              ),
              trailing: isSelected
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.primaryColor,
                      size: 24,
                    )
                  : Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppTheme.textMuted.withOpacity(0.4),
                      size: 14,
                    ),
            ),
          );
        },
      );
    });
  }

  /// Builds a gradient initial-avatar for each Reciter in the list.
  Widget _buildQariAvatar(dynamic qari, bool isSelected) {
    final parts = qari.englishName.split(' ');
    final initials = parts.isNotEmpty
        ? (parts.length > 1
              ? '${parts[0][0]}${parts[1][0]}'
              : parts[0].substring(0, (parts[0].length >= 2) ? 2 : 1))
        : 'Q';

    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isSelected
              ? [AppTheme.primaryColor, AppTheme.accentColor]
              : [
                  Colors.black.withOpacity(0.2),
                  AppTheme.textMuted.withOpacity(0.1),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: isSelected ? AppTheme.accentColor : AppTheme.cardBorder,
          width: 1.2,
        ),
      ),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: isSelected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
    );
  }

  /// Premium, user-friendly error layout.
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to fetch Al-Quran data.',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value ?? 'Unknown error occurred.',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              label: const Text(
                'Try Again',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: controller.fetchInitialData,
            ),
          ],
        ),
      ),
    );
  }
}
