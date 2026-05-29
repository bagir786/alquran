import 'dart:convert';

/// Represents a Surah in the Quran with detailed metadata.
class SurahModel {
  final int number;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String revelationType;

  SurahModel({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  /// Factory constructor to parse standard API JSON response.
  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      number: json['number'] is int ? json['number'] as int : int.parse(json['number'].toString()),
      name: json['name'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      englishNameTranslation: json['englishNameTranslation'] as String? ?? '',
      numberOfAyahs: json['numberOfAyahs'] is int ? json['numberOfAyahs'] as int : int.parse(json['numberOfAyahs'].toString()),
      revelationType: json['revelationType'] as String? ?? '',
    );
  }

  /// Converts the model instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'name': name,
      'englishName': englishName,
      'englishNameTranslation': englishNameTranslation,
      'numberOfAyahs': numberOfAyahs,
      'revelationType': revelationType,
    };
  }

  @override
  String toString() {
    return 'SurahModel(number: $number, englishName: $englishName)';
  }
}
