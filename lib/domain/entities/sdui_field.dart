import 'sdui_action.dart';

class SduiField {
  final String id;
  final String type; // 'text', 'dropdown', 'date', 'attachment'
  final String label;
  final bool isRequired;
  final String? showIf; // e.g. "scheme == 'A'"
  final Map<String, dynamic>? validations; // e.g. {"min": "10", "max": "${limit}"}
  
  // For options (dropdowns)
  final List<dynamic>? staticOptions;
  final SduiAction? onLoadAction; // Network call to populate options on render
  final SduiAction? onChangeAction; // Network call when value changes (e.g. dependent dropdowns)

  SduiField({
    required this.id,
    required this.type,
    required this.label,
    this.isRequired = false,
    this.showIf,
    this.validations,
    this.staticOptions,
    this.onLoadAction,
    this.onChangeAction,
  });

  factory SduiField.fromJson(Map<String, dynamic> json) {
    return SduiField(
      id: json['id'] ?? '',
      type: json['type'] ?? 'text',
      label: json['label'] ?? '',
      isRequired: json['required'] ?? false,
      showIf: json['showIf'],
      validations: json['validations'],
      staticOptions: json['staticOptions'],
      onLoadAction: json['onLoadAction'] != null 
          ? SduiAction.fromJson(json['onLoadAction']) 
          : null,
      onChangeAction: json['onChangeAction'] != null 
          ? SduiAction.fromJson(json['onChangeAction']) 
          : null,
    );
  }
}
