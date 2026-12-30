class AppVersion {
  final String version;

  AppVersion({
    required this.version,
  });

  // Convert JSON to Dart object
  factory AppVersion.fromJson(Map<String, dynamic> json) {
    return AppVersion(
      version: json['version'] as String,
    );
  }

  // Convert Dart object to JSON
  Map<String, dynamic> toJson() {
    return {
      'version': version,
    };
  }
}