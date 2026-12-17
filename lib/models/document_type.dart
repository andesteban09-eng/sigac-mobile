class DocumentType {
  final String value;
  final String label;

  const DocumentType({required this.value, required this.label});

  factory DocumentType.fromJson(Map<String, dynamic> json) {
    return DocumentType(
      value: json['value'] as String,
      label: json['label'] as String,
    );
  }
}
