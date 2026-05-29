import 'dart:async';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah_model.dart';
import '../models/edition_model.dart';

/// Global audio service wrapping just_audio for robust Quran audio streaming.
class AudioService extends GetxService {
  final AudioPlayer _player = AudioPlayer();

  // Observables for Player State
  final currentSurah = Rxn<SurahModel>();
  final currentQari = Rxn<EditionModel>();
  final bitrate = 128.obs; // 64, 128, 192 kbps
  
  final volume = 1.0.obs; // 0.0 to 1.0
  final speed = 1.0.obs; // 0.5 to 2.0
  
  final isPlaying = false.obs;
  final isBuffering = false.obs;
  
  final position = Duration.zero.obs;
  final bufferedPosition = Duration.zero.obs;
  final duration = Duration.zero.obs;

  // Playlist & Queues
  final playlist = <SurahModel>[].obs;
  final isShuffleEnabled = false.obs;
  final isLoopEnabled = false.obs;

  // Stream Subscriptions
  StreamSubscription? _positionSubscription;
  StreamSubscription? _bufferedSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _playerStateSubscription;

  @override
  void onInit() {
    super.onInit();
    _subscribeToPlayerStreams();
  }

  @override
  void onClose() {
    _positionSubscription?.cancel();
    _bufferedSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _player.dispose();
    super.onClose();
  }

  /// Binds just_audio streams to GetX reactive variables.
  void _subscribeToPlayerStreams() {
    _positionSubscription = _player.positionStream.listen((pos) {
      position.value = pos;
    });

    _bufferedSubscription = _player.bufferedPositionStream.listen((buf) {
      bufferedPosition.value = buf;
    });

    _durationSubscription = _player.durationStream.listen((dur) {
      duration.value = dur ?? Duration.zero;
    });

    _playerStateSubscription = _player.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
      isBuffering.value = state.processingState == ProcessingState.buffering ||
          state.processingState == ProcessingState.loading;

      // Handle automatic song transition when complete
      if (state.processingState == ProcessingState.completed) {
        _handlePlaybackCompleted();
      }
    });
  }

  /// Sets the active playlist (114 Surahs).
  void setPlaylist(List<SurahModel> surahs) {
    playlist.assignAll(surahs);
  }

  /// Constructs the streaming URL based on current configuration.
  String _buildStreamingUrl(SurahModel surah, EditionModel qari) {
    // CDN url pattern: https://cdn.islamic.network/quran/audio-surah/{bitrate}/{edition}/{number}.mp3
    return 'https://cdn.islamic.network/quran/audio-surah/${bitrate.value}/${qari.identifier}/${surah.number}.mp3';
  }

  /// Primary play function. Sets source and starts streaming.
  Future<void> playSurah(SurahModel surah, EditionModel qari) async {
    try {
      // If same surah and qari, just toggle play
      if (currentSurah.value?.number == surah.number &&
          currentQari.value?.identifier == qari.identifier) {
        if (!isPlaying.value) {
          play();
        }
        return;
      }

      isBuffering.value = true;
      currentSurah.value = surah;
      currentQari.value = qari;

      final url = _buildStreamingUrl(surah, qari);
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.play();
    } catch (e) {
      isBuffering.value = false;
      isPlaying.value = false;
      Get.snackbar(
        'Playback Error',
        'Could not load audio. Please check your internet connection.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Resume playback.
  Future<void> play() async {
    if (currentSurah.value != null && currentQari.value != null) {
      await _player.play();
    }
  }

  /// Pause playback.
  Future<void> pause() async {
    await _player.pause();
  }

  /// Toggle play/pause state.
  Future<void> togglePlay() async {
    if (isPlaying.value) {
      await pause();
    } else {
      await play();
    }
  }

  /// Seek to specific position.
  Future<void> seek(Duration targetPosition) async {
    await _player.seek(targetPosition);
  }

  /// Set the active Qari, hot-switching audio source seamlessly.
  Future<void> setQari(EditionModel qari) async {
    if (currentQari.value?.identifier == qari.identifier) return;
    
    final surah = currentSurah.value;
    if (surah == null) {
      currentQari.value = qari;
      return;
    }

    // Capture current position and playing status
    final currentPos = position.value;
    final wasPlaying = isPlaying.value;

    isBuffering.value = true;
    currentQari.value = qari;

    try {
      final url = _buildStreamingUrl(surah, qari);
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.seek(currentPos);
      if (wasPlaying) {
        await _player.play();
      }
    } catch (e) {
      isBuffering.value = false;
      Get.snackbar(
        'Qari Switch Error',
        'Could not load audio for the new reciter.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Set the streaming audio bitrate quality, hot-switching seamlessly.
  Future<void> setBitrate(int kbps) async {
    if (bitrate.value == kbps) return;
    bitrate.value = kbps;

    final surah = currentSurah.value;
    final qari = currentQari.value;
    if (surah == null || qari == null) return;

    final currentPos = position.value;
    final wasPlaying = isPlaying.value;

    isBuffering.value = true;

    try {
      final url = _buildStreamingUrl(surah, qari);
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.seek(currentPos);
      if (wasPlaying) {
        await _player.play();
      }
    } catch (e) {
      isBuffering.value = false;
    }
  }

  /// Plays next Surah in playlist.
  Future<void> playNext() async {
    if (playlist.isEmpty || currentSurah.value == null || currentQari.value == null) return;

    int nextIndex = 0;
    if (isShuffleEnabled.value) {
      // Pick random index excluding current
      final indexes = List.generate(playlist.length, (i) => i)
        ..remove(playlist.indexOf(currentSurah.value!));
      if (indexes.isNotEmpty) {
        indexes.shuffle();
        nextIndex = indexes.first;
      }
    } else {
      final currentIndex = playlist.indexOf(currentSurah.value!);
      nextIndex = currentIndex + 1;
      if (nextIndex >= playlist.length) {
        nextIndex = 0; // Loop back to start
      }
    }

    await playSurah(playlist[nextIndex], currentQari.value!);
  }

  /// Plays previous Surah in playlist.
  Future<void> playPrevious() async {
    if (playlist.isEmpty || currentSurah.value == null || currentQari.value == null) return;

    final currentIndex = playlist.indexOf(currentSurah.value!);
    int prevIndex = currentIndex - 1;
    if (prevIndex < 0) {
      prevIndex = playlist.length - 1; // Wrap around to end
    }

    await playSurah(playlist[prevIndex], currentQari.value!);
  }

  /// Toggle shuffle mode.
  void toggleShuffle() {
    isShuffleEnabled.value = !isShuffleEnabled.value;
  }

  /// Toggle loop mode.
  void toggleLoop() {
    isLoopEnabled.value = !isLoopEnabled.value;
  }

  /// Sets the playback volume (0.0 to 1.0)
  Future<void> setVolume(double val) async {
    volume.value = val;
    await _player.setVolume(val);
  }

  /// Sets the playback speed (0.5 to 2.0)
  Future<void> setSpeed(double val) async {
    speed.value = val;
    await _player.setSpeed(val);
  }

  /// Triggered automatically when audio completes.
  void _handlePlaybackCompleted() {
    if (isLoopEnabled.value) {
      // Repeat the same surah
      seek(Duration.zero);
      play();
    } else {
      // Advance to next surah
      playNext();
    }
  }
}
