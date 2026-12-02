/// How a record's original source document was provided.
enum RecordSourceType { photo, image, pdf, link }

/// Describes the original source document attached to a laboratory record.
///
/// For locally captured/selected files (`photo`, `image`, `pdf`) we store the
/// app-managed copy path in [filePath]. For external links we store [url].
class RecordSource {
  final RecordSourceType type;

  /// Path to the app-managed copy of the file (photo/image/pdf).
  final String? filePath;

  /// Original file name shown to the user.
  final String? fileName;

  /// External URL for link-based records.
  final String? url;

  const RecordSource({
    required this.type,
    this.filePath,
    this.fileName,
    this.url,
  });

  bool get isLocalFile => type != RecordSourceType.link;

  Map<String, Object?> toJson() => {
    'type': type.name,
    'filePath': filePath,
    'fileName': fileName,
    'url': url,
  };

  factory RecordSource.fromJson(Map<String, dynamic> json) => RecordSource(
    type: RecordSourceType.values.byName(json['type'] as String),
    filePath: json['filePath'] as String?,
    fileName: json['fileName'] as String?,
    url: json['url'] as String?,
  );
}
