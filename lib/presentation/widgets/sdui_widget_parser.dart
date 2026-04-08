import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/sdui_field.dart';
import '../controllers/form_controller.dart';
import '../../core/evaluator/expression_evaluator.dart';
import 'dynamic_text_field.dart';
import 'dynamic_dropdown.dart';

class SduiWidgetParser extends StatelessWidget {
  final SduiField field;

  const SduiWidgetParser({super.key, required this.field});

  @override
  Widget build(BuildContext context) {
    final formController = Get.find<FormController>();

    // 1. Check Visibility Rules Reactively
    if (field.showIf != null && field.showIf!.isNotEmpty) {
      return Obx(() {
        final isVisible = ExpressionEvaluator.evaluateCondition(
          field.showIf!,
          formController.formData,
        );
        if (!isVisible) {
          // Hide from UI and optionally clear state
          return const SizedBox.shrink();
        }
        return _buildWidget(formController);
      });
    }

    return _buildWidget(formController);
  }

  Widget _buildWidget(FormController controller) {
    switch (field.type) {
      case 'text':
      case 'date':
      case 'number':
        return DynamicTextField(field: field, controller: controller);
      case 'dropdown':
        return DynamicDropdown(field: field, controller: controller);
      default:
        return const SizedBox.shrink(); // Unknown type fallback
    }
  }
}
