import 'package:flutter/material.dart';
import '../../domain/entities/sdui_field.dart';
import '../controllers/form_controller.dart';
import '../../core/evaluator/expression_evaluator.dart';

class DynamicTextField extends StatelessWidget {
  final SduiField field;
  final FormController controller;
  
  const DynamicTextField({Key? key, required this.field, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        initialValue: controller.formData[field.id]?.toString(),
        decoration: InputDecoration(
          labelText: field.isRequired ? '${field.label} *' : field.label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: field.type == 'number' ? TextInputType.number : TextInputType.text,
        onChanged: (val) {
          controller.updateFieldValue(field.id, val);
        },
        validator: (value) {
          if (field.isRequired && (value == null || value.isEmpty)) {
            return 'This field is required';
          }

          // Dynamic validations (e.g., {"min": "100", "max": "${loan_limit}"})
          if (field.validations != null && value != null && value.isNotEmpty) {
            final minText = field.validations!['min'];
            final maxText = field.validations!['max'];
            
            final valueNum = num.tryParse(value);

            if (minText != null && valueNum != null) {
              final minResolved = ExpressionEvaluator.interpolate(minText.toString(), controller.formData);
              final minVal = num.tryParse(minResolved);
              if (minVal != null && valueNum < minVal) {
                return 'Minimum value is $minVal';
              }
            }

            if (maxText != null && valueNum != null) {
              final maxResolved = ExpressionEvaluator.interpolate(maxText.toString(), controller.formData);
              final maxVal = num.tryParse(maxResolved);
              if (maxVal != null && valueNum > maxVal) {
                return 'Maximum value is $maxVal';
              }
            }
          }
          return null;
        },
      ),
    );
  }
}
