import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../models/food_item_model.dart';

class MenuUploadPage extends StatefulWidget {
  final MenuItem? itemToEdit;

  const MenuUploadPage({super.key, this.itemToEdit});

  @override
  State<MenuUploadPage> createState() => _MenuUploadPageState();
}

class _MenuUploadPageState extends State<MenuUploadPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _categoryController;
  late TextEditingController _imageUrlController;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _priceController = TextEditingController();
    _categoryController = TextEditingController();
    _imageUrlController = TextEditingController();

    // Pre-fill logic for Edit Mode
    if (widget.itemToEdit != null) {
      final item = widget.itemToEdit!;
      _titleController.text = item.name;
      _descriptionController.text = item.description;
      _priceController.text = item.price.toString();
      _categoryController.text = item.category;
      _imageUrlController.text = item.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // --- Submission Logic ---
  Future<void> _submitMenuItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate Price
    final double price = double.tryParse(_priceController.text) ?? 0.0;
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Price must be greater than zero.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final menuProvider = context.read<MenuProvider>();

      // Get URL directly from text field
      String imageUrl = _imageUrlController.text.trim();

      if (imageUrl.isEmpty) {
        imageUrl = 'https://placehold.co/400x300?text=No+Image';
      }

      // 2. Add or Update MenuItem
      if (widget.itemToEdit != null) {
        // --- UPDATE ---
        await menuProvider.updateMenuItem(
          id: widget.itemToEdit!.id,
          name: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          category: _categoryController.text.trim(),
          imageUrl: imageUrl,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Updated "${_titleController.text}" successfully!'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      } else {
        // --- CREATE ---
        await menuProvider.addMenuItem(
          name: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          category: _categoryController.text.trim(),
          imageUrl: imageUrl,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added "${_titleController.text}" to Menu!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Submission Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    final isEditing = widget.itemToEdit != null;

    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Menu Item' : 'Add Menu Item',
          style: const TextStyle(
            color: mochaColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader('Item Details', mochaColor),

            _buildTextField(
              controller: _titleController,
              label: 'Item Name',
              icon: Icons.fastfood_outlined,
              mochaColor: mochaColor,
              accentColor: accentColor,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _descriptionController,
              label: 'Description',
              icon: Icons.description_outlined,
              mochaColor: mochaColor,
              accentColor: accentColor,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _priceController,
                    label: 'Price (₹)',
                    icon: Icons.currency_rupee,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _categoryController,
                    label: 'Category',
                    icon: Icons.category_outlined,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('Item Image', mochaColor),

            _buildImageUrlInput(mochaColor, accentColor),

            const SizedBox(height: 32),

            _isSubmitting
                ? const Center(
                    child: CircularProgressIndicator(color: mochaColor),
                  )
                : ElevatedButton(
                    onPressed: _submitMenuItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mochaColor,
                      foregroundColor: beigeColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      elevation: 3,
                    ),
                    child: Text(isEditing ? 'Save Changes' : 'Add to Menu'),
                  ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildImageUrlInput(Color mochaColor, Color accentColor) {
    return Column(
      children: [
        _buildTextField(
          controller: _imageUrlController,
          label: 'Image URL (https://...)',
          icon: Icons.link,
          mochaColor: mochaColor,
          accentColor: accentColor,
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: mochaColor.withOpacity(0.3), width: 1.5),
          ),
          child: _imageUrlController.text.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _imageUrlController.text,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 40,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Invalid URL',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(color: mochaColor),
                      );
                    },
                  ),
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: 50,
                        color: mochaColor.withOpacity(0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter URL to preview image',
                        style: TextStyle(color: mochaColor.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    required Color mochaColor,
    required Color accentColor,
    bool isNumber = false,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      cursorColor: mochaColor,
      style: TextStyle(color: mochaColor),
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: isNumber
          ? [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))]
          : null,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: accentColor),
        floatingLabelStyle: TextStyle(color: mochaColor),
        prefixIcon: icon != null ? Icon(icon, color: mochaColor) : null,
        filled: true,
        fillColor: Colors.white54,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentColor.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: mochaColor, width: 2),
        ),
      ),
      validator: (value) {
        if (isNumber) {
          if (value == null || value.isEmpty) return 'Required';
          final number = double.tryParse(value);
          if (number == null) return 'Invalid number';
          if (number <= 0) return '> 0';
          return null;
        }
        if (value == null || value.trim().isEmpty) {
          return 'Required';
        }
        return null;
      },
    );
  }
}
