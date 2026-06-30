import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe_model.dart';
import '../widgets/shared_drawer.dart';
import 'homepage.dart';

class CookRecipesPage extends StatefulWidget {
  const CookRecipesPage({super.key});

  @override
  State<CookRecipesPage> createState() => _CookRecipesPageState();
}

class _CookRecipesPageState extends State<CookRecipesPage> {
  final Color mocha = const Color(0xFF6B4F4F);
  final Color beige = const Color(0xFFF5E8C7);

  // Helper to handle Network vs Asset images
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        color: Colors.grey[300],
        child: const Icon(Icons.restaurant_menu, size: 50, color: Colors.grey),
      );
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
            height: 200,
            color: Colors.grey[300],
            child: const Center(
                child: Icon(Icons.broken_image, size: 50, color: Colors.grey))),
      );
    }
    return Image.asset(imagePath,
        width: double.infinity, height: 200, fit: BoxFit.cover);
  }

  // Temporary function to seed data for testing
  Future<void> _seedRecipeData() async {
    final recipesCollection = FirebaseFirestore.instance.collection('recipes');
    
    // Check if we already have data to avoid duplicates
    final snapshot = await recipesCollection.limit(1).get();
    if (snapshot.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Recipes already exist. Skipping seed.")),
      );
      return;
    }

    final List<Recipe> seedRecipes = [
      Recipe(
        id: '',
        cookId: 'cook_123',
        cookName: 'Kitchen Mama',
        title: 'Classic Butter Chicken',
        description: 'Rich and creamy butter chicken cooked to perfection with aromatic spices.',
        imageUrl: 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
        prepTime: '20',
        cookTime: '45',
        servings: '4',
        ingredients: [
          '500g Chicken',
          '2 tbsp Butter',
          '1 cup Tomato Puree',
          '1/2 cup Heavy Cream',
          '2 tsp Garam Masala'
        ],
        instructions: [
          'Marinate chicken with yogurt and spices.',
          'Cook chicken in a pan until golden.',
          'Prepare the sauce with butter, tomatoes, and spices.',
          'Simmer chicken in the sauce for 20 minutes.',
          'Finish with cream and serve hot.'
        ],
      ),
      Recipe(
        id: '',
        cookId: 'cook_456',
        cookName: 'Spice King',
        title: 'Vegetable Biryani',
        description: 'Aromatic basmati rice cooked with mixed vegetables and saffron.',
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
        prepTime: '30',
        cookTime: '40',
        servings: '6',
        ingredients: [
          '2 cups Basmati Rice',
          '1 cup Mixed Vegetables',
          '1 Onion, sliced',
          '2 tbsp Biryani Masala',
          'Saffron strands'
        ],
        instructions: [
          'Soak rice for 30 minutes.',
          'Sauté onions and vegetables with spices.',
          'Layer rice and vegetables in a pot.',
          'Add saffron milk and cook on low heat (dum).',
          'Serve with raita.'
        ],
      ),
    ];

    for (var recipe in seedRecipes) {
      await recipesCollection.add(recipe.toMap());
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Sample recipes added!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          "Cook Recipes",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
          ),
        ],
      ),
      drawer: const SharedDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book, size: 60, color: mocha.withOpacity(0.5)),
                  const SizedBox(height: 10),
                  Text(
                    "No recipes found.",
                    style: TextStyle(color: mocha, fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final recipe = Recipe.fromMap(data, docs[index].id);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: InkWell(
                  onTap: () => _showRecipeDetails(context, recipe),
                  borderRadius: BorderRadius.circular(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                        child: _buildImage(recipe.imageUrl),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: mocha,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "By ${recipe.cookName}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              recipe.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.black87),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _infoChip(Icons.access_time, "${recipe.prepTime}m Prep"),
                                _infoChip(Icons.local_fire_department, "${recipe.cookTime}m Cook"),
                                _infoChip(Icons.people, "${recipe.servings} Servings"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF6B4F4F)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  void _showRecipeDetails(BuildContext context, Recipe recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: controller,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  color: Colors.grey[300],
                  margin: const EdgeInsets.only(bottom: 20),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildImage(recipe.imageUrl),
              ),
              const SizedBox(height: 16),
              Text(
                recipe.title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: mocha),
              ),
              Text(
                "By ${recipe.cookName}",
                style: TextStyle(fontSize: 16, color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _detailBox("Prep Time", "${recipe.prepTime} mins"),
                  _detailBox("Cook Time", "${recipe.cookTime} mins"),
                  _detailBox("Servings", recipe.servings),
                ],
              ),
              const SizedBox(height: 24),
              const Text("Ingredients", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...recipe.ingredients.map((e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 8, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e)),
                  ],
                ),
              )),
              const SizedBox(height: 24),
              const Text("Instructions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...recipe.instructions.asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: mocha.withOpacity(0.1),
                      child: Text("${entry.key + 1}", style: TextStyle(fontSize: 12, color: mocha)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(entry.value, style: const TextStyle(height: 1.4))),
                  ],
                ),
              )),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailBox(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: mocha, fontSize: 16)),
      ],
    );
  }
}
