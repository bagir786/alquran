import 'package:get/get.dart';
import '../../../data/models/surah_model.dart';
import '../../../data/models/edition_model.dart';
import '../../../data/repositories/quran_repository.dart';
import '../../../data/services/audio_service.dart';

/// Controller for the Home screen that manages local search state, loading conditions, and links UI selections with the AudioService.
class HomeController extends GetxController {
  final QuranRepository _repository = Get.find<QuranRepository>();
  final AudioService _audioService = Get.find<AudioService>();

  // State flags
  final isLoading = false.obs;
  final errorMessage = RxnString();
  
  // Navigation & Search State
  final activeTab = 0.obs; // 0: Surahs, 1: Reciters (Qaris)
  final searchQuery = ''.obs;

  // Data lists
  final allSurahs = <SurahModel>[];
  final filteredSurahs = <SurahModel>[].obs;

  final allQaris = <EditionModel>[];
  final filteredQaris = <EditionModel>[].obs;

  // Selected Qari (Reciter)
  final selectedQari = Rxn<EditionModel>();

  // Expose the global audio service easily to views
  AudioService get audio => _audioService;

  @override
  void onInit() {
    super.onInit();
    
    // Set up reactive workers
    // Debounce search query updates to optimize filtering performance
    debounce(
      searchQuery,
      (_) => _filterData(),
      time: const Duration(milliseconds: 300),
    );
    
    // Re-filter immediately when active tab changes
    ever(activeTab, (_) {
      _filterData();
    });

    fetchInitialData();
  }

  /// Fetches Quran Surahs and audio reciters on loading home view.
  Future<void> fetchInitialData() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // 1. Fetch Qaris (Editions) first to ensure we have a default reciter ready
      final qariList = await _repository.getAudioEditions();
      allQaris.assignAll(qariList);
      
      // Set default Qari (Al-Alafasy is highly popular)
      if (qariList.isNotEmpty) {
        final defaultQari = qariList.firstWhere(
          (q) => q.identifier == 'ar.alafasy',
          orElse: () => qariList.first,
        );
        selectedQari.value = defaultQari;
        
        // Also push default to audio service
        if (_audioService.currentQari.value == null) {
          _audioService.currentQari.value = defaultQari;
        }
      }

      // 2. Fetch all 114 Surahs
      final surahList = await _repository.getSurahs();
      allSurahs.assignAll(surahList);
      
      // Synchronize current playlist in audio service
      _audioService.setPlaylist(surahList);

      // 3. Populate filtered lists initially
      _filterData();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  /// Handles search filtering across Surah metadata and Reciter names simultaneously.
  void _filterData() {
    final query = searchQuery.value.toLowerCase().trim();

    if (query.isEmpty) {
      filteredSurahs.assignAll(allSurahs);
      filteredQaris.assignAll(allQaris);
      return;
    }

    // Always filter both lists so switching tabs preserves the relevant filtered data
    final surahResults = allSurahs.where((surah) {
      return surah.englishName.toLowerCase().contains(query) ||
          surah.englishNameTranslation.toLowerCase().contains(query) ||
          surah.name.contains(query) ||
          surah.number.toString() == query;
    }).toList();
    filteredSurahs.assignAll(surahResults);

    final qariResults = allQaris.where((qari) {
      return qari.englishName.toLowerCase().contains(query) ||
          qari.name.toLowerCase().contains(query) ||
          qari.identifier.toLowerCase().contains(query);
    }).toList();
    filteredQaris.assignAll(qariResults);
  }

  /// Triggers a play command from the Surah list item.
  void playSurah(SurahModel surah) {
    if (selectedQari.value == null) {
      Get.snackbar(
        'Setup Error',
        'Please select a reciter (Qari) before playing.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    _audioService.playSurah(surah, selectedQari.value!);
  }

  /// Sets the active Qari, performing a hot-reload on current active audio.
  void changeQari(EditionModel qari) {
    selectedQari.value = qari;
    _audioService.setQari(qari);
  }
}
