class SduiAction {
  final String url;
  final String method;
  final Map<String, dynamic>? payload;
  final Map<String, String>? responseMapping;
  final String? targetField;

  SduiAction({
    required this.url,
    this.method = 'GET',
    this.payload,
    this.responseMapping,
    this.targetField,
  });

  factory SduiAction.fromJson(Map<String, dynamic> json) {
    return SduiAction(
      url: json['url'] ?? '',
      method: json['method'] ?? 'GET',
      payload: json['payload'],
      responseMapping: json['responseMapping'] != null
          ? Map<String, String>.from(json['responseMapping'])
          : null,
      targetField: json['targetField'],
    );
  }
}
