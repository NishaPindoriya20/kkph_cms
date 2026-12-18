class Language {
  Language({required this.id, required this.code, required this.name, required this.filePath, required this.versionCode});

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      id: json['id']?.toString() ?? '',
      code: json['code'] as String? ?? '',
      name: json['language'] as String? ?? '',
      filePath: json['filePath'] as String? ?? '',
      versionCode: json['version']?.toString() ?? '',
    );
  }
  final String id;
  final String code;
  final String name;
  final String filePath;
  final String versionCode;
}
