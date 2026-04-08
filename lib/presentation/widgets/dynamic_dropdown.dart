import 'package:flutter/material.dart';
import '../../domain/entities/sdui_field.dart';
import '../controllers/form_controller.dart';
import 'package:get/get.dart';

class DynamicDropdown extends StatefulWidget {
  final SduiField field;
  final FormController controller;
  
  const DynamicDropdown({Key? key, required this.field, required this.controller}) : super(key: key);

  @override
  _DynamicDropdownState createState() => _DynamicDropdownState();
}

class _DynamicDropdownState extends State<DynamicDropdown> {
  @override
  void initState() {
    super.initState();
    _loadInitialOptions();
  }

  void _loadInitialOptions() {
    // 1. Static Options Fallback
    if (widget.field.staticOptions != null) {
      widget.controller.setOptions(widget.field.id, widget.field.staticOptions!);
    }
    
    // 2. Fetch from API on render if defined
    if (widget.field.onLoadAction != null) {
      widget.controller.executeAction(widget.field.onLoadAction!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Obx(() {
        final options = widget.controller.fieldOptions[widget.field.id] ?? [];
        final currentValue = widget.controller.formData[widget.field.id];

        // Ensure current value is still valid when options change dynamically
        bool valueExistsInOptions = options.any((opt) {
            String val = opt is Map ? opt['value'].toString() : opt.toString();
            return val == currentValue?.toString();
        });

        return DropdownButtonFormField<String>(
          value: valueExistsInOptions ? currentValue?.toString() : null,
          decoration: InputDecoration(
            labelText: widget.field.isRequired ? '${widget.field.label} *' : widget.field.label,
            border: const OutlineInputBorder(),
          ),
          items: options.map((opt) {
            final String valueStr = opt is Map ? opt['value'].toString() : opt.toString();
            final String labelStr = opt is Map ? opt['label'].toString() : opt.toString();
            return DropdownMenuItem<String>(
              value: valueStr,
              child: Text(labelStr),
            );
          }).toList(),
          onChanged: (val) {
            if (val == null) return;
            // 1. Update Global State
            widget.controller.updateFieldValue(widget.field.id, val);
            
            // 2. Trigger Action API Call for Dependant Selectors or Logic
            if (widget.field.onChangeAction != null) {
               widget.controller.executeAction(widget.field.onChangeAction!);
            }
          },
          validator: widget.field.isRequired ? (val) => val == null ? 'Required' : null : null,
        );
      }),
    );
  }
}
