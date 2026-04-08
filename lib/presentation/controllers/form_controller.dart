import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../domain/entities/sdui_action.dart';

class FormController extends GetxController {
  // Global form state: field_id => value
  final RxMap<String, dynamic> formData = <String, dynamic>{}.obs;
  
  // Storage for dynamic dropdown options: field_id => List<options>
  final RxMap<String, List<dynamic>> fieldOptions = <String, List<dynamic>>{}.obs;

  void updateFieldValue(String id, dynamic value) {
    formData[id] = value;
  }

  void setOptions(String id, List<dynamic> options) {
    fieldOptions[id] = options;
  }

  /// Executes a network action defined in UI JSON
  Future<void> executeAction(SduiAction action) async {
    if (action.url.isEmpty) return;

    try {
      // 1. Interpolate URL with current form data if needed
      // e.g., url: "https://api.example.com/options?scheme=${scheme_type}"
      String finalUrl = _interpolateString(action.url);

      // 2. MOCKING HTTP RESPONSE
      await Future.delayed(const Duration(seconds: 1));
      
      // Setting up mock data array based on general dropdown structures
      final dynamic decodedData = [
        {"id": "U-01", "name": "Mock User Alpha"},
        {"id": "U-02", "name": "Mock User Beta"},
        {"id": "U-03", "name": "Mock User Charlie"}
      ];

      // 3. Handle mapped response for dependent fields
      if (action.targetField != null && action.responseMapping != null) {
        final List<dynamic> sourceList = _extractListFromResponse(decodedData);
        final String valueKey = action.responseMapping!['valueKey'] ?? 'id';
        final String labelKey = action.responseMapping!['labelKey'] ?? 'name';

        final parsedOptions = sourceList.map((item) {
          if (item is Map) {
            return {
              'value': item[valueKey],
              'label': item[labelKey]
            };
          }
          return item;
        }).toList();

        setOptions(action.targetField!, parsedOptions);
      }
    } catch (e) {
      print("Action execution error: $e");
    }
  }

  Future<bool> submitFormData() async {
    print("--- GENERATING REQUEST PAYLOAD ---");
    final Map<String, dynamic> payload = Map.from(formData);
    
    final payloadJson = jsonEncode(payload);
    print("Payload: $payloadJson");

    print("Submitting to backend db...");
    await Future.delayed(const Duration(seconds: 2));
    print("Successfully submitted!");
    
    return true; 
  }

  String _interpolateString(String text) {
    String result = text;
    formData.forEach((key, value) {
      if (value != null) {
        result = result.replaceAll('\${$key}', value.toString());
      }
    });
    return result;
  }

  List<dynamic> _extractListFromResponse(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      // often APIs return { "data": [...] }
      for (var value in data.values) {
        if (value is List) return value;
      }
    }
    return [];
  }
}
