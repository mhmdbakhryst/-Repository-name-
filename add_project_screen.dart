import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../theme/app_theme.dart';

class AddProjectScreen extends StatefulWidget {
  final Project? project;
  const AddProjectScreen({super.key, this.project});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _activityCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _phoneCtrl;
  String? _logoPath;
  String _selectedColor = 'blue';
  String _selectedStyle = 'classic';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _colorOptions = [
    {'key': 'blue', 'label': 'أزرق', 'color': const Color(0xFF1A237E)},
    {'key': 'green', 'label': 'أخضر', 'color': const Color(0xFF1B5E20)},
    {'key': 'red', 'label': 'أحمر', 'color': const Color(0xFFAD1457)},
    {'key': 'dark', 'label': 'داكن', 'color': const Color(0xFF263238)},
    {'key': 'gold', 'label': 'ذهبي', 'color': const Color(0xFF6D4C41)},
  ];

  final List<Map<String, String>> _styleOptions = [
    {'key': 'classic', 'label': 'كلاسيك'},
    {'key': 'modern', 'label': 'عصري'},
    {'key': 'minimal', 'label': 'بسيط'},
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.project?.name ?? '');
    _activityCtrl = TextEditingController(text: widget.project?.activity ?? '');
    _addressCtrl = TextEditingController(text: widget.project?.address ?? '');
    _phoneCtrl = TextEditingController(text: widget.project?.phone ?? '');
    _logoPath = widget.project?.logoPath;
    _selectedColor = widget.project?.templateColor ?? 'blue';
    _selectedStyle = widget.project?.templateStyle ?? 'classic';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _activityCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final result = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (result != null) setState(() => _logoPath = result.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final project = Project(
      id: widget.project?.id,
      name: _nameCtrl.text.trim(),
      activity: _activityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      logoPath: _logoPath,
      templateColor: _selectedColor,
      templateStyle: _selectedStyle,
    );

    if (widget.project == null) {
      await context.read<ProjectProvider>().addProject(project);
    } else {
      await context.read<ProjectProvider>().updateProject(project);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project == null ? 'مشروع جديد' : 'تعديل المشروع'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Logo Picker
            Center(
              child: GestureDetector(
                onTap: _pickLogo,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey[300]!, width: 2),
                  ),
                  child: _logoPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(File(_logoPath!), fit: BoxFit.cover),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                size: 40, color: Colors.grey[400]),
                            const SizedBox(height: 8),
                            Text('شعار المحل',
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 13)),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildTextField(_nameCtrl, 'اسم المحل *', Icons.store),
            const SizedBox(height: 16),
            _buildTextField(_activityCtrl, 'النشاط التجاري *', Icons.business_center),
            const SizedBox(height: 16),
            _buildTextField(_addressCtrl, 'العنوان *', Icons.location_on),
            const SizedBox(height: 16),
            _buildTextField(_phoneCtrl, 'رقم الهاتف *', Icons.phone,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 24),

            // Template Color
            const Text('لون القالب',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _colorOptions.map((opt) {
                final isSelected = _selectedColor == opt['key'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = opt['key']),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: opt['color'],
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(color: Colors.black, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [BoxShadow(color: (opt['color'] as Color).withOpacity(0.5), blurRadius: 8)]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Text(opt['label'], style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Template Style
            const Text('نمط القالب',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: _styleOptions.map((opt) {
                final isSelected = _selectedStyle == opt['key'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedStyle = opt['key']!),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
                        ),
                      ),
                      child: Text(
                        opt['label']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(widget.project == null ? 'إنشاء المشروع' : 'حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryColor),
      ),
      validator: (v) => v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
    );
  }
}
