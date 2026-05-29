import 'package:alquran/app/data/services/audio_service.dart';
import 'package:alquran/app/modules/home/controllers/home_controller.dart';
import 'package:alquran/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'qari_selector.dart';

/// Full screen overlay panel presenting standard music player controls and metadata details.
class PlayerBottomSheet extends StatelessWidget {
  const PlayerBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final AudioService audio = Get.find<AudioService>();
    final HomeController controller = Get.find<HomeController>();

    return Container(
      height: context.height * 0.92,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A1412), // Dark forest emerald black
            Color(0xFF050B0E), // Slate dark black
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: AppTheme.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Top Drag Handle & Down Button
            const SizedBox(height: 12),
            _buildHeader(context),
            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Visualizer Mandala Section
                    _buildVisualizerSection(audio),
                    const SizedBox(height: 30),

                    // Title & Calligraphy Section
                    _buildTrackDetailsSection(audio, context),
                    const SizedBox(height: 25),

                    const SizedBox(height: 15),

                    // Seek Slider Section
                    _buildSeekerSection(audio),
                    const SizedBox(height: 30),

                    // Main Tactile Control Buttons
                    _buildControlsSection(audio),
                    const SizedBox(height: 25),

                    // Volume Controller Section
                    _buildVolumeSection(audio),
                    const SizedBox(height: 20),

                    // Playback Speed (Time Stretching) Section
                    _buildSpeedSection(audio),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds custom modal drag handle and header title.
  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 5,
          decoration: BoxDecoration(
            color: AppTheme.textMuted.withOpacity(0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
              const Text(
                'NOW PLAYING',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                  color: AppTheme.accentColor,
                ),
              ),
              const SizedBox(width: 48), // Equal balancing spacer
            ],
          ),
        ),
      ],
    );
  }

  /// Builds a pulsing geometric Islamic style cover visualizer.
  Widget _buildVisualizerSection(AudioService audio) {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.cardBg,
        border: Border.all(color: AppTheme.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Elegant rotating backdrop geometry
          Obx(() {
            final isPlaying = audio.isPlaying.value;
            return _PulsingMandala(isPlaying: isPlaying);
          }),

          // Icon center
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF070B0E),
              border: Border.all(color: AppTheme.accentColor, width: 1.2),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppTheme.accentColor,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  /// Title, English explanation, and quick clickable Qari badge.
  Widget _buildTrackDetailsSection(AudioService audio, BuildContext context) {
    return Obx(() {
      final surah = audio.currentSurah.value;
      final qari = audio.currentQari.value;

      if (surah == null || qari == null) return const SizedBox.shrink();

      return Column(
        children: [
          Text(
            surah.englishName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            surah.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),

          // Clickable Badge to Hot-Switch Qari from Player
          GestureDetector(
            onTap: () {
              Get.bottomSheet(
                const QariSelector(),
                isScrollControlled: true,
                ignoreSafeArea: false,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.mic_external_on_rounded,
                    color: AppTheme.primaryLight,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    qari.englishName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryLight,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_drop_down_rounded,
                    color: AppTheme.primaryLight,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }



  /// Seek Slider bar showing current elapsed and remaining time.
  Widget _buildSeekerSection(AudioService audio) {
    return Obx(() {
      final pos = audio.position.value;
      final dur = audio.duration.value;

      final posMs = pos.inMilliseconds.toDouble();
      final durMs = dur.inMilliseconds.toDouble();
      final currentPos = posMs.clamp(0.0, durMs > 0 ? durMs : 0.0);

      return Column(
        children: [
          Slider(
            value: currentPos,
            min: 0.0,
            max: durMs > 0 ? durMs : 1.0,
            onChanged: (val) {
              audio.seek(Duration(milliseconds: val.toInt()));
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(pos),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  _formatDuration(dur),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  /// Tactile player controller interface with responsive layout.
  Widget _buildControlsSection(AudioService audio) {
    return Obx(() {
      final shuffle = audio.isShuffleEnabled.value;
      final loop = audio.isLoopEnabled.value;
      final playing = audio.isPlaying.value;
      final buffering = audio.isBuffering.value;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Shuffle Toggle Button
          IconButton(
            icon: Icon(
              Icons.shuffle_rounded,
              color: shuffle
                  ? AppTheme.primaryColor
                  : AppTheme.textSecondary.withOpacity(0.5),
            ),
            onPressed: audio.toggleShuffle,
          ),

          // Previous Track Button
          IconButton(
            icon: const Icon(
              Icons.skip_previous_rounded,
              size: 36,
              color: AppTheme.textPrimary,
            ),
            onPressed: audio.playPrevious,
          ),

          // Play / Pause Circle
          GestureDetector(
            onTap: audio.togglePlay,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryLight],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.35),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: buffering
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
              ),
            ),
          ),

          // Next Track Button
          IconButton(
            icon: const Icon(
              Icons.skip_next_rounded,
              size: 36,
              color: AppTheme.textPrimary,
            ),
            onPressed: audio.playNext,
          ),

          // Repeat Toggle Button
          IconButton(
            icon: Icon(
              Icons.repeat_rounded,
              color: loop
                  ? AppTheme.primaryColor
                  : AppTheme.textSecondary.withOpacity(0.5),
            ),
            onPressed: audio.toggleLoop,
          ),
        ],
      );
    });
  }

  /// Formats Duration into HH:MM:SS or MM:SS depending on length.
  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  /// Builds a volume control slider row.
  Widget _buildVolumeSection(AudioService audio) {
    return Obx(() {
      final vol = audio.volume.value;
      return Row(
        children: [
          const Icon(Icons.volume_mute_rounded, color: AppTheme.textSecondary, size: 20),
          Expanded(
            child: Slider(
              value: vol,
              min: 0.0,
              max: 1.0,
              onChanged: (val) => audio.setVolume(val),
              activeColor: AppTheme.primaryColor.withOpacity(0.8),
              inactiveColor: AppTheme.textMuted.withOpacity(0.2),
            ),
          ),
          const Icon(Icons.volume_up_rounded, color: AppTheme.primaryColor, size: 20),
        ],
      );
    });
  }

  /// Builds a horizontal playback speed (time stretching) selector row.
  Widget _buildSpeedSection(AudioService audio) {
    return Obx(() {
      final currentSpeed = audio.speed.value;
      final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
      final labels = ['0.5x', '0.75x', 'Normal', '1.25x', '1.5x', '2.0x'];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 8),
            child: Row(
              children: [
                Icon(Icons.speed_rounded, color: AppTheme.accentColor, size: 14),
                SizedBox(width: 6),
                Text(
                  'PLAYBACK SPEED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(speeds.length, (index) {
                final spd = speeds[index];
                final label = labels[index];
                final isSelected = currentSpeed == spd;

                return GestureDetector(
                  onTap: () => audio.setSpeed(spd),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.accentColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppTheme.accentColor : AppTheme.cardBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.black : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      );
    });
  }
}

/// Dynamic geometrical mandala that scales/pulses when audio is active.
class _PulsingMandala extends StatefulWidget {
  final bool isPlaying;
  const _PulsingMandala({required this.isPlaying});

  @override
  State<_PulsingMandala> createState() => _PulsingMandalaState();
}

class _PulsingMandalaState extends State<_PulsingMandala>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      lowerBound: 0.88,
      upperBound: 1.04,
    );

    if (widget.isPlaying) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingMandala oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseController]),
      builder: (context, child) {
        final scale = widget.isPlaying ? _pulseController.value : 0.95;

        return Transform.scale(
          scale: scale,
          child: RotationTransition(
            turns: _rotationController,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  final rotateAngle = (index * 30.0) * (3.14159 / 180.0);

                  return Transform.rotate(
                    angle: rotateAngle,
                    child: Container(
                      width: 170 - (index * 16),
                      height: 170 - (index * 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppTheme.accentColor.withOpacity(
                            0.08 + (index * 0.05),
                          ),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}
