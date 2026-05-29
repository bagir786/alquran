import 'package:alquran/app/data/models/edition_model.dart';
import 'package:alquran/app/modules/home/controllers/home_controller.dart';
import 'package:alquran/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Bottom sheet dialog modal for selecting and switching Qaris (artists/reciters) on the fly.
class QariSelector extends StatefulWidget {
  const QariSelector({super.key});

  @override
  State<QariSelector> createState() => _QariSelectorState();
}

class _QariSelectorState extends State<QariSelector> {
  final HomeController controller = Get.find<HomeController>();
  final TextEditingController searchController = TextEditingController();
  final RxList<EditionModel> filteredQaris = <EditionModel>[].obs;

  @override
  void initState() {
    super.initState();
    filteredQaris.assignAll(controller.allQaris);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterQaris(String query) {
    if (query.isEmpty) {
      filteredQaris.assignAll(controller.allQaris);
      return;
    }

    final search = query.toLowerCase().trim();
    final results = controller.allQaris.where((qari) {
      return qari.englishName.toLowerCase().contains(search) ||
          qari.name.toLowerCase().contains(search) ||
          qari.identifier.toLowerCase().contains(search);
    }).toList();
    filteredQaris.assignAll(results);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.height * 0.75,
      decoration: BoxDecoration(
        color: const Color(0xFF0C1613), // Deep dark emerald background
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: AppTheme.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 25,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drag Handle bar
            const SizedBox(height: 12),
            Container(
              width: 45,
              height: 4.5,
              decoration: BoxDecoration(
                color: AppTheme.textMuted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),

            // Modal Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(
                    Icons.mic_external_on_rounded,
                    color: AppTheme.accentColor,
                    size: 24,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Select Reciter (Qari)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Search Box inside bottom sheet
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: _filterQaris,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search Reciter...',
                    hintStyle: const TextStyle(color: AppTheme.textSecondary),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.textSecondary,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: AppTheme.textSecondary,
                            ),
                            onPressed: () {
                              searchController.clear();
                              _filterQaris('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // List of Qaris
            Expanded(
              child: Obx(() {
                if (filteredQaris.isEmpty) {
                  return const Center(
                    child: Text(
                      'No reciters found.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: filteredQaris.length,
                  itemBuilder: (context, index) {
                    final qari = filteredQaris[index];
                    final isSelected =
                        controller.selectedQari.value?.identifier ==
                        qari.identifier;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryColor.withOpacity(0.4)
                              : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: ListTile(
                        onTap: () {
                          controller.changeQari(qari);
                          Get.back(); // close modal
                        },
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: _buildQariAvatar(qari, isSelected),
                        title: Text(
                          qari.englishName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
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
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a modern gradient avatar displaying the initials of the Qari.
  Widget _buildQariAvatar(EditionModel qari, bool isSelected) {
    // Get Qari initials (e.g. "M.A" for Mishary Alafasy)
    final parts = qari.englishName.split(' ');
    final initials = parts.isNotEmpty
        ? (parts.length > 1
              ? '${parts[0][0]}${parts[1][0]}'
              : parts[0].substring(0, (parts[0].length >= 2) ? 2 : 1))
        : 'Q';

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: isSelected
              ? [AppTheme.primaryColor, AppTheme.accentColor]
              : [AppTheme.cardBg, AppTheme.textMuted.withOpacity(0.2)],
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
}
