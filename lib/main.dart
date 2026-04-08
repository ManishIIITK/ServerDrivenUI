import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'domain/entities/sdui_page.dart';
import 'presentation/controllers/form_controller.dart';
import 'presentation/widgets/sdui_widget_parser.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SDUI Form Builder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SduiFormPage(),
    );
  }
}

class SduiFormPage extends StatefulWidget {
  const SduiFormPage({super.key});

  @override
  State<SduiFormPage> createState() => _SduiFormPageState();
}

class _SduiFormPageState extends State<SduiFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _formTitle = 'Loading Form...';
  List<SduiPage> _pages = [];
  bool _isLoading = true;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    Get.put(FormController());
    _loadFormSchema();
  }

  Future<void> _loadFormSchema() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/form_schema.json');
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);

      setState(() {
        _formTitle = jsonData['form_title'] ?? 'Dynamic Form';
        final List<dynamic> pagesData = jsonData['pages'] ?? [];
        _pages = pagesData.map((e) => SduiPage.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _formTitle = "Error loading schema";
        _isLoading = false;
      });
      print("Error loading form schema: $e");
    }
  }

  Future<void> _nextPage() async {
    if (_formKey.currentState!.validate()) {
      if (_currentPageIndex < _pages.length - 1) {
        setState(() {
          _currentPageIndex++;
        });
      } else {
        // Submit Flow
        setState(() {
           _isLoading = true;
           _formTitle = "Submitting Data...";
        });

        final formController = Get.find<FormController>();
        final success = await formController.submitFormData();
        
        setState(() {
           _isLoading = false;
        });

        if (success) {
           Get.snackbar(
             'Success!',
             'Form payload successfully sent to backend db.',
             duration: const Duration(seconds: 4),
             snackPosition: SnackPosition.BOTTOM,
             backgroundColor: Colors.green.withOpacity(0.8),
             colorText: Colors.white,
           );
        }
      }
    }
  }

  void _prevPage() {
    if (_currentPageIndex > 0) {
      setState(() {
        _currentPageIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(_formTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_pages.isEmpty) {
       return Scaffold(
        appBar: AppBar(title: Text(_formTitle)),
        body: const Center(child: Text("No pages found in form config")),
      );
    }

    final currentPage = _pages[_currentPageIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(_formTitle),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator
            LinearProgressIndicator(
              value: (_currentPageIndex + 1) / _pages.length,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Step ${_currentPageIndex + 1} of ${_pages.length}: ${currentPage.title}",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...currentPage.fields.map((field) => SduiWidgetParser(field: field)).toList(),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPageIndex > 0)
                    OutlinedButton(
                      onPressed: _prevPage,
                      child: const Text("Previous"),
                    )
                  else
                    const SizedBox.shrink(), // Placeholder layout block

                  ElevatedButton(
                    onPressed: _nextPage,
                    child: Text(_currentPageIndex == _pages.length - 1 ? "Submit Form" : "Next"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
