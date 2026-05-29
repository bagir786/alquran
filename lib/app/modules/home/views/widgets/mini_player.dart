import 'package:alquran/app/data/services/audio_service.dart';
import 'package:alquran/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'player_bottom_sheet.dart';

/// Persistently floating mini audio controller displayed on the home page.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioService audio = Get.find<AudioService>();

    return Obx(() {
      final surah = audio.currentSurah.value;
      final qari = audio.currentQari.value;

      // Do not display if no track is active
      if (surah == null || qari == null) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xE6101C19), // Rich glassmorphic dark emerald
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top-aligned micro progress bar
              _buildProgressBar(audio),

              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _openFullPlayer(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        // Spinning Islamic mandala style avatar
                        _buildSpinningMandala(audio),

                        const SizedBox(width: 12),

                        // Surah & Qari Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                surah.englishName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                qari.englishName,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.accentColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Quick Controls
                        Obx(
                          () => audio.isBuffering.value
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppTheme.primaryColor,
                                      ),
                                    ),
                                  ),
                                )
                              : IconButton(
                                  icon: Icon(
                                    audio.isPlaying.value
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: AppTheme.primaryColor,
                                    size: 28,
                                  ),
                                  onPressed: audio.togglePlay,
                                ),
                        ),

                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                          onPressed: () {
                            audio.pause();
                            audio.currentSurah.value =
                                null; // Clear loaded track
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Small spinning icon representing standard vinyl, but themed with a geometric Islamic pattern.
  Widget _buildSpinningMandala(AudioService audio) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [AppTheme.primaryColor, AppTheme.bgDarkEnd],
        ),
        border: Border.all(
          color: AppTheme.accentColor.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Obx(() {
        final isPlaying = audio.isPlaying.value;
        return _SpinningWidget(
          isSpinning: isPlaying,
          child: const Icon(
            Icons.music_note_rounded,
            color: AppTheme.accentColor,
            size: 20,
          ),
        );
      }),
    );
  }

  /// Builds the micro progress indicator at the top of the bar.
  Widget _buildProgressBar(AudioService audio) {
    return Obx(() {
      final pos = audio.position.value.inMilliseconds.toDouble();
      final dur = audio.duration.value.inMilliseconds.toDouble();
      final progress = (dur > 0) ? (pos / dur).clamp(0.0, 1.0) : 0.0;

      return LinearProgressIndicator(
        value: progress,
        minHeight: 2.5,
        backgroundColor: AppTheme.textMuted.withOpacity(0.15),
        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
      );
    });
  }

  /// Opens the full visual player bottom sheet.
  void _openFullPlayer(BuildContext context) {
    Get.bottomSheet(
      const PlayerBottomSheet(),
      isScrollControlled: true,
      ignoreSafeArea: false,
      enterBottomSheetDuration: const Duration(milliseconds: 350),
      exitBottomSheetDuration: const Duration(milliseconds: 300),
    );
  }
}

/// Helper stateful widget to control continuous slow spinning for active player icons.
class _SpinningWidget extends StatefulWidget {
  final Widget child;
  final bool isSpinning;

  const _SpinningWidget({required this.child, required this.isSpinning});

  @override
  State<_SpinningWidget> createState() => _SpinningWidgetState();
}

class _SpinningWidgetState extends State<_SpinningWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    if (widget.isSpinning) {
      _rotationController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _SpinningWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpinning != oldWidget.isSpinning) {
      if (widget.isSpinning) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(turns: _rotationController, child: widget.child);
  }
}
