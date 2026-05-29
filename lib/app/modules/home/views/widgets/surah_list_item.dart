import 'package:alquran/app/data/models/surah_model.dart';
import 'package:alquran/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Item widget in the Surah list, representing a track.
class SurahListItem extends StatelessWidget {
  final SurahModel surah;
  final bool isActive;
  final bool isPlaying;
  final VoidCallback onTap;

  const SurahListItem({
    super.key,
    required this.surah,
    required this.isActive,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.cardBg.withOpacity(0.25) : AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? AppTheme.primaryColor.withOpacity(0.5)
              : AppTheme.cardBorder,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Surah Index Geometric Holder
                _buildIndexContainer(),

                const SizedBox(width: 16),

                // Surah English Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              surah.englishName,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? AppTheme.primaryLight
                                    : AppTheme.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildTypeBadge(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${surah.englishNameTranslation} • ${surah.numberOfAyahs} Ayahs',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right Side: Player State
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTrailingVisual(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a customized Islamic geometric frame for the Surah index.
  Widget _buildIndexContainer() {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? AppTheme.primaryColor.withOpacity(0.15)
            : AppTheme.textMuted.withOpacity(0.08),
        border: Border.all(
          color: isActive
              ? AppTheme.primaryColor
              : AppTheme.textMuted.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Text(
        surah.number.toString(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: isActive ? AppTheme.accentColor : AppTheme.textSecondary,
        ),
      ),
    );
  }

  /// Small sleek badge showing Meccan or Medinan origin.
  Widget _buildTypeBadge() {
    final isMeccan = surah.revelationType.toLowerCase() == 'meccan';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isMeccan ? const Color(0x1F2196F3) : const Color(0x1F4CAF50),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isMeccan
              ? Colors.blue.withOpacity(0.3)
              : Colors.green.withOpacity(0.3),
          width: 0.8,
        ),
      ),
      child: Text(
        isMeccan ? 'Meccan' : 'Medinan',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: isMeccan ? Colors.blue[300] : Colors.green[300],
        ),
      ),
    );
  }

  /// Trailing play icon, loading spinner, or animated audio soundwave.
  Widget _buildTrailingVisual() {
    if (isActive) {
      if (isPlaying) {
        return const _AnimatedSoundWave();
      } else {
        return const Icon(
          Icons.pause_circle_filled,
          color: AppTheme.primaryColor,
          size: 26,
        );
      }
    }
    return Icon(
      Icons.play_circle_outline,
      color: AppTheme.textSecondary.withOpacity(0.5),
      size: 24,
    );
  }
}

/// Custom animated bars mimicking real-time active audio playback.
class _AnimatedSoundWave extends StatefulWidget {
  const _AnimatedSoundWave();

  @override
  State<_AnimatedSoundWave> createState() => _AnimatedSoundWaveState();
}

class _AnimatedSoundWaveState extends State<_AnimatedSoundWave>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _barHeights = [10, 18, 14, 8];
  final List<double> _multipliers = [1.2, 0.7, 1.4, 0.9];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          width: 24,
          height: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(4, (index) {
              // Calculate dynamic height for sound wave
              final value = _controller.value * _multipliers[index];
              final height = _barHeights[index] * (0.4 + (value % 0.6));

              return Container(
                width: 3,
                height: height,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
