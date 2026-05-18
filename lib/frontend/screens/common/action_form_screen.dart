import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bursa_app/frontend/theme/app_colors.dart';

class ActionFormScreen extends StatefulWidget {
  final String title;
  final String description;
  final String submitLabel;
  final String successMessage;
  final List<String> fields;
  final Map<String, String> initialValues;

  const ActionFormScreen({
    super.key,
    required this.title,
    required this.description,
    required this.submitLabel,
    required this.successMessage,
    required this.fields,
    this.initialValues = const <String, String>{},
  });

  @override
  State<ActionFormScreen> createState() => _ActionFormScreenState();
}

class _ActionFormScreenState extends State<ActionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.fields.map((field) {
      return TextEditingController(text: widget.initialValues[field] ?? '');
    }).toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          widget.title,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.description,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < widget.fields.length; i++) ...[
              TextFormField(
                controller: _controllers[i],
                decoration: InputDecoration(
                  labelText: widget.fields[i],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return '${widget.fields[i]} wajib diisi';
                  }
                  return null;
                },
              ),
              if (i != widget.fields.length - 1) const SizedBox(height: 12),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.industriPrimaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                widget.submitLabel,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final values = <String, String>{};
    for (int i = 0; i < widget.fields.length; i++) {
      values[widget.fields[i]] = _controllers[i].text.trim();
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(widget.successMessage)));
    Navigator.pop(context, values);
  }
}
