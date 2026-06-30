class Recipe {
  final String id;
  final String cookId;
  final String cookName;
  final String title;
  final String description;
  final String imageUrl;
  final String prepTime;
  final String cookTime;
  final String servings;
  final List<String> ingredients;
  final List<String> instructions;

  Recipe({
    required this.id,
    required this.cookId,
    required this.cookName,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.ingredients,
    required this.instructions,
  });

  factory Recipe.fromMap(Map<String, dynamic> map, String documentId) {
    return Recipe(
      id: documentId,
      cookId: map['cookId'] ?? '',
      cookName: map['cookName'] ?? 'Unknown Cook',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      prepTime: map['prepTime']?.toString() ?? '0',
      cookTime: map['cookTime']?.toString() ?? '0',
      servings: map['servings']?.toString() ?? '1',
      ingredients: List<String>.from(map['ingredients'] ?? []),
      instructions: List<String>.from(map['instructions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cookId': cookId,
      'cookName': cookName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'ingredients': ingredients,
      'instructions': instructions,
    };
  }
}
