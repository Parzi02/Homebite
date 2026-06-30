import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'recipe_upload_page.dart';
import '../models/food_item_model.dart'; // Import the Recipe model

class RecipesListPage extends StatefulWidget {
  const RecipesListPage({super.key});

  @override
  State<RecipesListPage> createState() => _RecipesListPageState();
}

class _RecipesListPageState extends State<RecipesListPage> {
  final String _cookId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Navigation to Upload Page
  void _navigateToUploadPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RecipeUploadPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Define theme colors
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: const Text(
          'My Recipes',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Querying a top-level 'recipes' collection filtered by cookId
        stream: FirebaseFirestore.instance
            .collection('recipes')
            .where('cookId', isEqualTo: _cookId) // Filter by current cook
            // We use 'title' for sorting since we haven't added a 'createdAt' field to Recipe data model yet
            // If the Recipe model is linked to MenuItem, use a shared identifier.
            // For now, we assume the Recipe documents contain data for the Recipe class fields.
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading recipes: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 60,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No recipes yet.',
                    style: TextStyle(
                      color: mochaColor.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap "Add Recipe" to create your first one.',
                    style: TextStyle(color: accentColor),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              // Use the Recipe model's fromMap constructor
              final recipe = Recipe.fromMap(data, doc.id);

              return Card(
                elevation: 0,
                color: Colors.white.withOpacity(0.6),
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RecipeUploadPage(recipeToEdit: recipe),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Recipe Image Placeholder/Thumbnail
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: mochaColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            image: recipe.imageUrl.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(recipe.imageUrl),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: recipe.imageUrl.isEmpty
                              ? const Icon(
                                  Icons.restaurant_menu,
                                  color: mochaColor,
                                  size: 30,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        // Recipe Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: mochaColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                recipe.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: accentColor,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _buildInfoChip(
                                    Icons.access_time,
                                    '${recipe.prepTime}m Prep',
                                    mochaColor.withOpacity(0.6),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildInfoChip(
                                    Icons.soup_kitchen_outlined,
                                    '${recipe.cookTime}m Cook',
                                    mochaColor.withOpacity(0.6),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildInfoChip(
                                    Icons.people_alt_outlined,
                                    '${recipe.servings} Servings',
                                    mochaColor.withOpacity(0.6),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: accentColor),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToUploadPage,
        backgroundColor: mochaColor,
        foregroundColor: beigeColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Recipe'),
      ),
    );
  }

  // Helper for displaying small info chips
  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
