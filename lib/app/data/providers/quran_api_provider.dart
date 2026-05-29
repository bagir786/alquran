import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/surah_model.dart';
import '../models/edition_model.dart';

/// Top-level function for parsing massive CDN JSON in a background isolate
/// This prevents UI freezing (ANR / "tidak menanggapi") on the main thread.
List<String> _parseCdnIdentifiersInBackground(String rawJson) {
  final identifiers = <String>[];
  try {
    final decoded = json.decode(rawJson);
    if (decoded is! List) return identifiers;
    
    Map? rootFolder;
    for (final item in decoded) {
      if (item is Map &&
          (item['name'] == '/mnt/cdn/islamic-network-cdn/quran/audio-surah' ||
           item['name'].toString().contains('audio-surah'))) {
        rootFolder = item;
        break;
      }
    }
    
    // Fall back to first item if not found
    if (rootFolder == null && decoded.isNotEmpty && decoded.first is Map) {
      rootFolder = decoded.first as Map;
    }
    
    if (rootFolder != null && rootFolder['contents'] is List) {
      final List rootContents = rootFolder['contents'];
      
      Map? folder128;
      for (final item in rootContents) {
        if (item is Map && item['name'] == '128') {
          folder128 = item;
          break;
        }
      }
      
      if (folder128 != null && folder128['contents'] is List) {
        final List contents128 = folder128['contents'];
        for (final qariFolder in contents128) {
          if (qariFolder is Map && qariFolder['name'] != null) {
            identifiers.add(qariFolder['name'].toString());
          }
        }
      }
    }
  } catch (_) {}
  
  return identifiers;
}

/// Handles raw network requests to the Quran API.
class QuranApiProvider {
  final Dio _dio;

  QuranApiProvider({Dio? dio})
      : _dio = dio ?? Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Accept': 'application/json',
            },
          ),
        );

  /// Fetches all 114 Surahs.
  Future<List<SurahModel>> getSurahs() async {
    try {
      // Use https to ensure secure connection and avoid cleartext HTTP restrictions.
      final response = await _dio.get('https://api.alquran.cloud/v1/surah');
      
      if (response.statusCode == 200 && response.data != null) {
        final dataMap = response.data;
        if (dataMap['code'] == 200 && dataMap['data'] is List) {
          final List list = dataMap['data'];
          return list.map((item) => SurahModel.fromJson(item)).toList();
        }
      }
      throw Exception('Invalid response structure from server.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred while fetching surahs: $e');
    }
  }

  /// Fetches list of available audio reciters (Editions) from the CDN directory,
  /// cross-referencing with metadata from the main API.
  Future<List<EditionModel>> getAudioEditions() async {
    try {
      // 1. Fetch available folders from CDN info.json as plain text
      // We use ResponseType.plain to prevent Dio from parsing massive JSON on the main thread.
      final cdnResponse = await _dio.get(
        'https://cdn.islamic.network/quran/info/by-surah/info.json',
        options: Options(responseType: ResponseType.plain),
      );
      
      List<String> cdnIdentifiers = [];
      if (cdnResponse.statusCode == 200 && cdnResponse.data != null) {
        // Run massive JSON decode parsing on a separate background isolate!
        cdnIdentifiers = await compute(_parseCdnIdentifiersInBackground, cdnResponse.data.toString());
      }

      // If CDN fetch fails or is empty, fall back to a default known set of popular reciters
      if (cdnIdentifiers.isEmpty) {
        cdnIdentifiers.addAll([
          'ar.alafasy',
          'ar.mahermuaiqly',
          'ar.husary',
          'ar.hudhaify',
          'ar.abdulbasitmurattal',
          'ar.minshawi',
          'ar.saoodshuraym',
          'ar.hanirifai',
        ]);
      }

      // 2. Fetch full metadata list from API
      List<EditionModel> apiEditions = [];
      try {
        final apiResponse = await _dio.get('https://api.alquran.cloud/v1/edition?format=audio');
        if (apiResponse.statusCode == 200 && apiResponse.data != null) {
          final dataMap = apiResponse.data;
          if (dataMap['code'] == 200 && dataMap['data'] is List) {
            final List list = dataMap['data'];
            apiEditions = list.map((item) => EditionModel.fromJson(item)).toList();
          }
        }
      } catch (e) {
        // Log API error, we will use fallbacks for CDN Qaris
      }

      // 3. Map API reciters by identifier for instant lookup
      final Map<String, EditionModel> apiEditionsMap = {
        for (final item in apiEditions) item.identifier: item
      };

      // 4. Generate the final list: use API metadata if matched, otherwise generate fallback
      final List<EditionModel> finalQariList = [];
      for (final identifier in cdnIdentifiers) {
        if (apiEditionsMap.containsKey(identifier)) {
          finalQariList.add(apiEditionsMap[identifier]!);
        } else {
          // Generate fallback EditionModel
          final parts = identifier.split('.');
          final language = parts.first;
          final rawName = parts.length > 1 ? parts.sublist(1).join(' ') : identifier;
          
          // Beautify fallback name (e.g. "abdulazizazzahrani" -> "Abdulazizazzahrani")
          String displayName = rawName.replaceAll('_', ' ').replaceAll('-', ' ');
          if (displayName.isNotEmpty) {
            displayName = displayName[0].toUpperCase() + displayName.substring(1);
          } else {
            displayName = identifier;
          }

          finalQariList.add(
            EditionModel(
              identifier: identifier,
              language: language,
              name: displayName,
              englishName: displayName,
              format: 'audio',
              type: 'versebyverse',
            ),
          );
        }
      }

      return finalQariList;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred while fetching Qaris: $e');
    }
  }

  /// Maps Dio errors to readable messages.
  Exception _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout. Please check your internet connection.');
      case DioExceptionType.sendTimeout:
        return Exception('Request sending timeout. Please try again.');
      case DioExceptionType.receiveTimeout:
        return Exception('Server response timeout. Please try again later.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        return Exception('Server returned an error status: $statusCode');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled.');
      case DioExceptionType.connectionError:
        return Exception('Unable to connect to the server. Please verify you are online.');
      default:
        return Exception('Network error: ${error.message ?? 'Unknown connection issue'}');
    }
  }
}
