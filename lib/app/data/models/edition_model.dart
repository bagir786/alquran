/// Represents an audio edition (Qari / Reciter) of the Quran.
class EditionModel {
  final String identifier;
  final String language;
  final String name;
  final String englishName;
  final String format;
  final String type;

  EditionModel({
    required this.identifier,
    required this.language,
    required this.name,
    required this.englishName,
    required this.format,
    required this.type,
  });

  /// Factory constructor to parse standard API JSON response.
  factory EditionModel.fromJson(Map<String, dynamic> json) {
    return EditionModel(
      identifier: json['identifier'] as String? ?? '',
      language: json['language'] as String? ?? '',
      name: json['name'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      format: json['format'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }

  /// Converts the model instance into a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'language': language,
      'name': name,
      'englishName': englishName,
      'format': format,
      'type': type,
    };
  }

  @override
  String toString() {
    return 'EditionModel(identifier: $identifier, englishName: $englishName)';
  }
}
