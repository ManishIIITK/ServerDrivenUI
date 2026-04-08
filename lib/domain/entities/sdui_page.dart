import 'sdui_field.dart';

class SduiPage {
  final String id;
  final String title;
  final List<SduiField> fields;

  SduiPage({
    required this.id,
    required this.title,
    required this.fields,
  });

  factory SduiPage.fromJson(Map<String, dynamic> json) {
    return SduiPage(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      fields: (json['fields'] as List? ?? [])
          .map((f) => SduiField.fromJson(f))
          .toList(),
    );
  }
}
