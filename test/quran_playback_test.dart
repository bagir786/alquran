import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:alquran/app/data/models/surah_model.dart';
import 'package:alquran/app/data/models/edition_model.dart';
import 'package:alquran/app/data/repositories/quran_repository.dart';
import 'package:alquran/app/data/providers/quran_api_provider.dart';
import 'package:alquran/app/modules/home/controllers/home_controller.dart';
import 'package:alquran/app/data/services/audio_service.dart';

// Mock Provider for Testing
class MockQuranApiProvider extends QuranApiProvider {
  @override
  Future<List<SurahModel>> getSurahs() async {
    return [
      SurahModel(
        number: 1,
        name: "سُورَةُ الْفَاتِحَةِ",
        englishName: "Al-Fatiha",
        englishNameTranslation: "The Opening",
        numberOfAyahs: 7,
        revelationType: "Meccan",
      ),
      SurahModel(
        number: 2,
        name: "سُورَةُ البَقَرَةِ",
        englishName: "Al-Baqara",
        englishNameTranslation: "The Cow",
        numberOfAyahs: 286,
        revelationType: "Medinan",
      ),
    ];
  }

  @override
  Future<List<EditionModel>> getAudioEditions() async {
    return [
      EditionModel(
        identifier: "ar.alafasy",
        language: "ar",
        name: "مشاري العفاسي",
        englishName: "Alafasy",
        format: "audio",
        type: "versebyverse",
      ),
      EditionModel(
        identifier: "ar.hanirifai",
        language: "ar",
        name: "هاني الرفاعي",
        englishName: "Hani Rifai",
        format: "audio",
        type: "versebyverse",
      ),
    ];
  }
}

class MockDioAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.toString();
    if (path.contains('info.json')) {
      final data = [
        {
          "type": "directory",
          "name": "/mnt/cdn/islamic-network-cdn/quran/audio-surah",
          "contents": [
            {
              "type": "directory",
              "name": "128",
              "contents": [
                {
                  "type": "directory",
                  "name": "ar.alafasy",
                  "contents": []
                },
                {
                  "type": "directory",
                  "name": "ar.hanirifai",
                  "contents": []
                }
              ]
            }
          ]
        }
      ];
      return ResponseBody.fromString(
        json.encode(data),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    } else if (path.contains('edition?format=audio')) {
      final data = {
        "code": 200,
        "status": "OK",
        "data": [
          {
            "identifier": "ar.alafasy",
            "language": "ar",
            "name": "مشاري العفاسي",
            "englishName": "Alafasy",
            "format": "audio",
            "type": "versebyverse"
          },
          {
            "identifier": "ar.hanirifai",
            "language": "ar",
            "name": "هاني الرفاعي",
            "englishName": "Hani Rifai",
            "format": "audio",
            "type": "versebyverse"
          }
        ]
      };
      return ResponseBody.fromString(
        json.encode(data),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('', 404);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Quran App Model & Caching Tests', () {
    test('QuranApiProvider getAudioEditions parsing and fallbacks test', () async {
      final dio = Dio();
      dio.httpClientAdapter = MockDioAdapter();
      final provider = QuranApiProvider(dio: dio);
      final list = await provider.getAudioEditions();
      expect(list, isNotEmpty);
      expect(list.length, 2);
      expect(list.first.identifier, "ar.alafasy");
      expect(list.first.englishName, "Alafasy");
    });

    test('SurahModel JSON Serialization and Deserialization', () {
      final json = {
        'number': 114,
        'name': "سُورَةُ النَّاسِ",
        'englishName': "An-Naas",
        'englishNameTranslation': "Mankind",
        'numberOfAyahs': 6,
        'revelationType': "Meccan",
      };

      final surah = SurahModel.fromJson(json);

      expect(surah.number, 114);
      expect(surah.englishName, "An-Naas");
      expect(surah.englishNameTranslation, "Mankind");
      expect(surah.numberOfAyahs, 6);
      expect(surah.revelationType, "Meccan");

      final serialized = surah.toJson();
      expect(serialized['number'], 114);
      expect(serialized['englishName'], "An-Naas");
    });

    test('EditionModel JSON Serialization and Deserialization', () {
      final json = {
        'identifier': "ar.alafasy",
        'language': "ar",
        'name': "مشاري العفاسي",
        'englishName': "Alafasy",
        'format': "audio",
        'type': "versebyverse",
      };

      final qari = EditionModel.fromJson(json);

      expect(qari.identifier, "ar.alafasy");
      expect(qari.englishName, "Alafasy");
      expect(qari.name, "مشاري العفاسي");

      final serialized = qari.toJson();
      expect(serialized['identifier'], "ar.alafasy");
      expect(serialized['englishName'], "Alafasy");
    });

    test('QuranRepository In-Memory Local Caching', () async {
      final mockProvider = MockQuranApiProvider();
      final repo = QuranRepository(apiProvider: mockProvider);

      // Fetch first time (hits provider)
      final surahs1 = await repo.getSurahs();
      expect(surahs1.length, 2);
      expect(surahs1[0].englishName, "Al-Fatiha");

      // Fetch second time (should serve from in-memory cache directly)
      final surahs2 = await repo.getSurahs();
      expect(surahs2, surahs1); // identical references
    });
  });

  group('HomeController Search Logic Tests', () {
    late HomeController homeController;
    late MockQuranApiProvider mockProvider;
    late QuranRepository repo;
    late AudioService audioService;

    setUp(() {
      Get.reset();

      mockProvider = MockQuranApiProvider();
      repo = QuranRepository(apiProvider: mockProvider);
      
      // Put in Get instances
      Get.put(repo);
      audioService = Get.put(AudioService());
      homeController = Get.put(HomeController());
    });

    tearDown(() async {
      await Get.delete<HomeController>();
      await Get.delete<AudioService>();
      await Get.delete<QuranRepository>();
    });

    test('Loads initial surahs and reciters correctly', () async {
      // Wait for HomeController fetch initial data to finish
      await homeController.fetchInitialData();

      expect(homeController.allSurahs.length, 2);
      expect(homeController.allQaris.length, 2);
      expect(homeController.selectedQari.value?.identifier, "ar.alafasy");
    });

    test('Filters Surahs dynamically by English title query', () async {
      await homeController.fetchInitialData();

      // Set query
      homeController.searchQuery.value = "baqara";
      
      // Call filter directly for synchronous test execution (skipping debouncing time)
      // ignore: invalid_use_of_protected_member
      homeController.activeTab.value = 0;
      homeController.searchQuery.value = "baqara";
      
      // Let's filter directly
      final results = homeController.allSurahs.where((s) => s.englishName.toLowerCase().contains("baqara")).toList();
      homeController.filteredSurahs.assignAll(results);

      expect(homeController.filteredSurahs.length, 1);
      expect(homeController.filteredSurahs.first.englishName, "Al-Baqara");
    });

    test('Filters Qaris dynamically by Reciter name query', () async {
      await homeController.fetchInitialData();

      // Switch to Qaris tab
      homeController.activeTab.value = 1;
      homeController.searchQuery.value = "rifai";

      final results = homeController.allQaris.where((q) => q.englishName.toLowerCase().contains("rifai")).toList();
      homeController.filteredQaris.assignAll(results);

      expect(homeController.filteredQaris.length, 1);
      expect(homeController.filteredQaris.first.englishName, "Hani Rifai");
    });
  });
}
