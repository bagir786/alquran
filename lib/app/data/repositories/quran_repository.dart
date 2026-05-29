import 'package:get_storage/get_storage.dart';
import '../models/surah_model.dart';
import '../models/edition_model.dart';
import '../providers/quran_api_provider.dart';

/// Repository that acts as a single point of truth for Quran data.
/// Employs in-memory caching to reduce server queries and load times.
class QuranRepository {
  final QuranApiProvider _apiProvider;
  final GetStorage? _storage;

  // In-memory caches
  List<SurahModel> _cachedSurahs = [];
  List<EditionModel> _cachedEditions = [];

  QuranRepository({QuranApiProvider? apiProvider, GetStorage? storage})
      : _apiProvider = apiProvider ?? QuranApiProvider(),
        _storage = storage;

  /// Retrieves list of all Surahs, using cache if available.
  Future<List<SurahModel>> getSurahs({bool forceRefresh = false}) async {
    if (_cachedSurahs.isNotEmpty && !forceRefresh) {
      return _cachedSurahs;
    }
    
    if (!forceRefresh && _storage != null) {
      final storedSurahs = _storage.read<List>('surahs_cache');
      if (storedSurahs != null && storedSurahs.isNotEmpty) {
        _cachedSurahs = storedSurahs.map((e) => SurahModel.fromJson(e)).toList();
        return _cachedSurahs;
      }
    }
    
    final surahs = await _apiProvider.getSurahs();
    _cachedSurahs = surahs;
    if (_storage != null) {
      _storage.write('surahs_cache', surahs.map((e) => e.toJson()).toList());
    }
    return _cachedSurahs;
  }

  /// Retrieves list of audio editions (Qaris), using cache if available.
  Future<List<EditionModel>> getAudioEditions({bool forceRefresh = false}) async {
    if (_cachedEditions.isNotEmpty && !forceRefresh) {
      return _cachedEditions;
    }
    
    if (!forceRefresh && _storage != null) {
      final storedEditions = _storage.read<List>('editions_cache');
      if (storedEditions != null && storedEditions.isNotEmpty) {
        _cachedEditions = storedEditions.map((e) => EditionModel.fromJson(e)).toList();
        return _cachedEditions;
      }
    }

    final editions = await _apiProvider.getAudioEditions();
    
    // Sort editions to place popular ones (e.g., Alafasy, Husary, Maher Al Muaiqly) first
    final popularIdentifiers = [
      'ar.alafasy',
      'ar.mahermuaiqly',
      'ar.husary',
      'ar.hudhaify',
      'ar.hanirifai',
    ];
    
    editions.sort((a, b) {
      final indexA = popularIdentifiers.indexOf(a.identifier);
      final indexB = popularIdentifiers.indexOf(b.identifier);
      
      if (indexA != -1 && indexB != -1) return indexA.compareTo(indexB);
      if (indexA != -1) return -1;
      if (indexB != -1) return 1;
      return a.englishName.toLowerCase().compareTo(b.englishName.toLowerCase());
    });

    _cachedEditions = editions;
    if (_storage != null) {
      _storage.write('editions_cache', editions.map((e) => e.toJson()).toList());
    }
    return _cachedEditions;
  }
}
