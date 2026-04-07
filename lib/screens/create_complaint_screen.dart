import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hostel_care/models/complaint_model.dart';
import 'package:hostel_care/providers/auth_provider.dart';
import 'package:hostel_care/providers/complaint_provider.dart';
import 'package:hostel_care/app.dart';
import 'package:hostel_care/widgets/custom_alert.dart';

class CreateComplaintScreen extends StatefulWidget {
  final Complaint? complaint;
  const CreateComplaintScreen({super.key, this.complaint});

  @override
  State<CreateComplaintScreen> createState() => _CreateComplaintScreenState();
}

class _CreateComplaintScreenState extends State<CreateComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();

  String _selectedCategory = 'Maintenance';
  String _selectedPriority = 'Medium';
  bool _isEmergency = false;
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  final List<String> _categories = [
    'Maintenance',
    'Hygiene',
    'Mess',
    'Discipline',
    'Other',
  ];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    if (widget.complaint != null) {
      _titleController.text = widget.complaint!.title;
      _descController.text = widget.complaint!.description;
      _locationController.text = widget.complaint!.location;
      if (_categories.contains(widget.complaint!.category)) {
        _selectedCategory = widget.complaint!.category;
      }
      if (_priorities.contains(widget.complaint!.priority)) {
        _selectedPriority = widget.complaint!.priority;
        if (_selectedPriority == 'High') _isEmergency = true;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final List<XFile> images = await _picker.pickMultiImage(
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 80,
        );
        if (images.isNotEmpty) {
          setState(() {
            for (var img in images) {
              if (_selectedImages.length < 5) {
                _selectedImages.add(File(img.path));
              }
            }
          });
        }
      } else {
        final XFile? image = await _picker.pickImage(
          source: source,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 80,
        );
        if (image != null && _selectedImages.length < 5) {
          setState(() => _selectedImages.add(File(image.path)));
        }
      }
    } catch (e) {
      if (mounted) {
        CustomAlert.show(
          context,
          title: 'Error',
          message: 'Failed to pick image: $e',
          type: AlertType.error,
        );
      }
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).dialogTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Add Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPickerOption(
                    Icons.camera_alt_rounded,
                    'Camera',
                    () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _buildPickerOption(
                    Icons.photo_library_rounded,
                    'Gallery',
                    () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickerOption(
      IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.accent, size: 28),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitComplaint() async {
    if (_formKey.currentState!.validate()) {
      final provider =
          Provider.of<ComplaintProvider>(context, listen: false);
      bool success;

      if (widget.complaint != null) {
        final updatedComplaint = Complaint(
          id: widget.complaint!.id,
          userId: widget.complaint!.userId,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _selectedCategory,
          location: _locationController.text.trim(),
          priority: _selectedPriority,
          status: widget.complaint!.status,
          assignedTo: widget.complaint!.assignedTo,
          createdAt: widget.complaint!.createdAt,
          updatedAt: DateTime.now(),
        );
        success = await provider.updateComplaint(updatedComplaint);
      } else {
        final user =
            Provider.of<AuthProvider>(context, listen: false).user;
        if (user == null) return;

        final complaint = Complaint(
          id: '',
          userId: user.id,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _selectedCategory,
          location: _locationController.text.trim(),
          priority: _selectedPriority,
          status: 'Open',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        success = await provider.createComplaint(complaint);
      }

      if (success && mounted) {
        CustomAlert.show(
          context,
          title: widget.complaint != null ? 'Updated' : 'Success',
          message: widget.complaint != null
              ? 'Complaint updated successfully'
              : 'Complaint submitted with ${_selectedImages.length} image(s)',
          type: AlertType.success,
          onConfirm: () {
            if (mounted) Navigator.pop(context);
          },
        );
      } else if (mounted) {
        CustomAlert.show(
          context,
          title: 'Error',
          message: 'Operation failed, please try again.',
          type: AlertType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.complaint != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Complaint' : 'New Complaint'),
        leading: IconButton(
          icon: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(Icons.arrow_back_rounded, size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header icon
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isEditing
                        ? Icons.edit_rounded
                        : Icons.add_circle_rounded,
                    color: AppColors.accent,
                    size: 28,
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Title
              _buildLabel('Title'),
              SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
                decoration: const InputDecoration(
                  hintText: 'Brief title of the issue',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (val) =>
                    val!.isEmpty ? 'Enter title' : null,
              ),
              SizedBox(height: 20),

              // Category
              _buildLabel('Category'),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  hintText: 'Select category',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                dropdownColor:
                    Theme.of(context).dialogTheme.backgroundColor,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
                items: _categories
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) =>
                    setState(() => _selectedCategory = val!),
              ),
              SizedBox(height: 20),

              // Location
              _buildLabel('Location'),
              SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  hintText: 'Room or Block number',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
                validator: (val) =>
                    val!.isEmpty ? 'Enter location' : null,
              ),
              SizedBox(height: 20),

              // Priority
              _buildLabel('Priority'),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedPriority,
                decoration: const InputDecoration(
                  hintText: 'Select Priority',
                  prefixIcon: Icon(Icons.flag_rounded),
                ),
                dropdownColor:
                    Theme.of(context).dialogTheme.backgroundColor,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
                items: _priorities
                    .map((p) =>
                        DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedPriority = val!;
                    _isEmergency = _selectedPriority == 'High';
                  });
                },
              ),
              SizedBox(height: 12),

              // Emergency toggle
              Container(
                decoration: BoxDecoration(
                  color: _isEmergency
                      ? AppColors.high.withValues(alpha: 0.08)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: _isEmergency
                        ? AppColors.high.withValues(alpha: 0.3)
                        : AppColors.border,
                  ),
                ),
                child: SwitchListTile(
                  title: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: _isEmergency
                            ? AppColors.high
                            : AppColors.textMuted,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Emergency',
                        style: TextStyle(
                          color: _isEmergency
                              ? AppColors.high
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  value: _isEmergency,
                  activeThumbColor: AppColors.high,
                  onChanged: (val) {
                    setState(() {
                      _isEmergency = val;
                      if (val) _selectedPriority = 'High';
                    });
                  },
                ),
              ),
              SizedBox(height: 20),

              // Description
              _buildLabel('Description'),
              SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  hintText: 'Describe the issue in detail...',
                  alignLabelWithHint: true,
                ),
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface),
                maxLines: 5,
                validator: (val) =>
                    val!.isEmpty ? 'Enter description' : null,
              ),
              SizedBox(height: 20),

              // ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ Image Attachment ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬ÃƒÂ¢Ã¢â‚¬ÂÃ¢â€šÂ¬
              _buildLabel('Attach Photos (Optional)'),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    // Image Grid
                    if (_selectedImages.isNotEmpty) ...[
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _selectedImages.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  margin: EdgeInsets.only(
                                      right: 10),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(
                                            AppRadius.md),
                                    border: Border.all(
                                        color: AppColors.border),
                                    image: DecorationImage(
                                      image: FileImage(
                                          _selectedImages[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 14,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedImages
                                            .removeAt(index);
                                      });
                                    },
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: AppColors.high,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white,
                                            width: 1.5),
                                      ),
                                      child: Icon(
                                          Icons.close_rounded,
                                          size: 12,
                                          color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 12),
                    ],

                    // Add Photo Button
                    GestureDetector(
                      onTap: _selectedImages.length >= 5
                          ? null
                          : _showImagePickerSheet,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                            vertical: 16),
                        decoration: BoxDecoration(
                          color: _selectedImages.length >= 5
                              ? AppColors.textMuted.withValues(alpha: 0.1)
                              : AppColors.accent.withValues(alpha: 0.08),
                          borderRadius:
                              BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: _selectedImages.length >= 5
                                ? AppColors.border
                                : AppColors.accent.withValues(alpha: 0.2),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_a_photo_rounded,
                              color: _selectedImages.length >= 5
                                  ? AppColors.textMuted
                                  : AppColors.accent,
                              size: 28,
                            ),
                            SizedBox(height: 6),
                            Text(
                              _selectedImages.length >= 5
                                  ? 'Max 5 photos reached'
                                  : 'Tap to add photo (${_selectedImages.length}/5)',
                              style: TextStyle(
                                color: _selectedImages.length >= 5
                                    ? AppColors.textMuted
                                    : AppColors.accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('CANCEL'),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius:
                            BorderRadius.circular(AppRadius.md),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.accent.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _submitComplaint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child:
                            Text(isEditing ? 'UPDATE' : 'SUBMIT'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
        letterSpacing: 0.3,
      ),
    );
  }
}
