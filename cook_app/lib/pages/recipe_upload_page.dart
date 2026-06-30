import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/menu_provider.dart';
import '../models/food_item_model.dart';

class RecipeUploadPage extends StatefulWidget {
  final Recipe? recipeToEdit;

  const RecipeUploadPage({super.key, this.recipeToEdit});

  @override
  State<RecipeUploadPage> createState() => _RecipeUploadPageState();
}

class _RecipeUploadPageState extends State<RecipeUploadPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _prepTimeController;
  late TextEditingController _cookTimeController;
  late TextEditingController _servingsController;
  late TextEditingController _imageUrlController;
  
  // New single controllers for bulk input
  late TextEditingController _ingredientsController;
  late TextEditingController _instructionsController;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _prepTimeController = TextEditingController();
    _cookTimeController = TextEditingController();
    _servingsController = TextEditingController();
    _imageUrlController = TextEditingController();
    _ingredientsController = TextEditingController();
    _instructionsController = TextEditingController();

    // Pre-fill if editing
    if (widget.recipeToEdit != null) {
      final recipe = widget.recipeToEdit!;
      _titleController.text = recipe.title;
      _descriptionController.text = recipe.description;
      _prepTimeController.text = recipe.prepTime;
      _cookTimeController.text = recipe.cookTime;
      _servingsController.text = recipe.servings;
      _imageUrlController.text = recipe.imageUrl;
      _ingredientsController.text = recipe.ingredients.join('\n');
      _instructionsController.text = recipe.instructions.join('\n');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _servingsController.dispose();
    _imageUrlController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  // --- Submission Logic ---
  Future<void> _submitRecipe() async {
    if (!_formKey.currentState!.validate()) {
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

      // Parse Ingredients and Instructions from single text blocks
      // Split by newline and filter out empty lines
      List<String> ingredients = _ingredientsController.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      List<String> instructions = _instructionsController.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      if (widget.recipeToEdit != null) {
        // UPDATE Existing Recipe
        await menuProvider.updateRecipe(
          id: widget.recipeToEdit!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          imageUrl: imageUrl,
          prepTime: _prepTimeController.text.trim(),
          cookTime: _cookTimeController.text.trim(),
          servings: _servingsController.text.trim(),
          ingredients: ingredients,
          instructions: instructions,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Recipe "${_titleController.text}" updated!'),
              backgroundColor: Colors.blue,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        // CREATE New Recipe
        await menuProvider.addRecipe(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          imageUrl: imageUrl,
          prepTime: _prepTimeController.text.trim(),
          cookTime: _cookTimeController.text.trim(),
          servings: _servingsController.text.trim(),
          ingredients: ingredients,
          instructions: instructions,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Recipe "${_titleController.text}" added!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint('Submission Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save recipe: ${e.toString()}'),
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

    final isEditing = widget.recipeToEdit != null;

    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Recipe' : 'Upload New Recipe',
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
            _buildSectionHeader('Recipe Details', mochaColor),

            _buildTextField(
              controller: _titleController,
              label: 'Recipe Title',
              icon: Icons.title,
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

            // Prep Time, Cook Time, Servings Row
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _prepTimeController,
                    label: 'Prep (min)',
                    icon: Icons.access_time,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(
                    controller: _cookTimeController,
                    label: 'Cook (min)',
                    icon: Icons.timelapse,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextField(
                    controller: _servingsController,
                    label: 'Servings',
                    icon: Icons.people_outline,
                    mochaColor: mochaColor,
                    accentColor: accentColor,
                    isNumber: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionHeader('Image', mochaColor),
            _buildImageUrlInput(mochaColor, accentColor),

            const SizedBox(height: 24),

            _buildSectionHeader('Ingredients & Instructions', mochaColor),
            const Text(
              "Enter each item on a new line.",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),

            _buildTextField(
              controller: _ingredientsController,
              label: 'Ingredients (One per line)',
              icon: Icons.list,
              mochaColor: mochaColor,
              accentColor: accentColor,
              maxLines: 6,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _instructionsController,
              label: 'Instructions (One step per line)',
              icon: Icons.format_list_numbered,
              mochaColor: mochaColor,
              accentColor: accentColor,
              maxLines: 8,
            ),

            const SizedBox(height: 32),

            _isSubmitting
                ? const Center(
                    child: CircularProgressIndicator(color: mochaColor),
                  )
                : ElevatedButton(
                    onPressed: _submitRecipe,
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
                    child: const Text('Share Recipe'),
                  ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  // REPLACED Image Picker with this URL Input & Preview Widget
  Widget _buildImageUrlInput(Color mochaColor, Color accentColor) {
    return Column(
      children: [
        // URL Text Field
        _buildTextField(
          controller: _imageUrlController,
          label: 'Image URL (https://...)',
          icon: Icons.link,
          mochaColor: mochaColor,
          accentColor: accentColor,
          // Rebuild widget when text changes to update preview
          onChanged: (val) => setState(() {}),
        ),
        const SizedBox(height: 16),

        // Image Preview Box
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
    Function(String)? onChanged, // Added optional onChanged
  }) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged, // Hook up onChanged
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
        // For text fields (Title, URL, etc.), ensure they aren't empty
        if (value == null || value.trim().isEmpty) {
          // Optional: You can make Description optional by checking label
          return 'Required';
        }
        return null;
      },
    );
  }

  Widget _buildDynamicListSection(
    String title,
    List<TextEditingController> controllers,
    VoidCallback onAdd,
    Function(int) onRemove,
    Color mochaColor,
    Color accentColor, {
    bool isNumbered = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title, mochaColor),
        Card(
          color: Colors.white.withOpacity(0.4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ...List.generate(controllers.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isNumbered)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 12.0,
                              top: 18,
                            ),
                            child: Text(
                              '${index + 1}.',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: mochaColor,
                              ),
                            ),
                          ),
                        Expanded(
                          child: TextFormField(
                            controller: controllers[index],
                            cursorColor: mochaColor,
                            style: TextStyle(color: mochaColor),
                            decoration: InputDecoration(
                              labelText: isNumbered
                                  ? 'Step detail'
                                  : 'Ingredient name',
                              labelStyle: TextStyle(color: accentColor),
                              floatingLabelStyle: TextStyle(color: mochaColor),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: mochaColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Cannot be empty' : null,
                          ),
                        ),
                        if (controllers.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                            padding: const EdgeInsets.only(top: 8, left: 8),
                            onPressed: () => onRemove(index),
                          ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: Icon(Icons.add_circle_outline, color: mochaColor),
                  label: Text(
                    'Add ${isNumbered ? "Step" : "Ingredient"}',
                    style: TextStyle(
                      color: mochaColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    backgroundColor: mochaColor.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
