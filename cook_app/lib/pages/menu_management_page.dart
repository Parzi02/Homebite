import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Models & Providers
import '../models/food_item_model.dart';
import '../providers/menu_provider.dart';

// Pages
import 'menu_upload_page.dart'; // UPDATED IMPORT

class MenuManagementPage extends StatefulWidget {
  const MenuManagementPage({super.key});

  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> {
  // Toggle availability via Provider
  Future<void> _toggleAvailability(MenuItem item) async {
    try {
      await context.read<MenuProvider>().toggleItemAvailability(item);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating availability: ${e.toString()}'),
          ),
        );
      }
    }
  }

  // --- DELETE ITEM LOGIC ---
  Future<void> _deleteItem(MenuItem item) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Dish?'),
        content: Text(
          'Are you sure you want to remove "${item.name}" from your menu? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await context.read<MenuProvider>().deleteMenuItem(item);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('${item.name} deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting item: $e')));
        }
      }
    }
  }

  // --- UPDATED NAVIGATION ---

  void _addNewItem() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MenuUploadPage(), // Points to new page
      ),
    );
  }

  void _editItem(MenuItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MenuUploadPage(itemToEdit: item), // Points to new page
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = context.watch<MenuProvider>();

    // Theme Colors
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: const Text(
          'Menu Management',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewItem,
        backgroundColor: mochaColor,
        foregroundColor: beigeColor,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: StreamBuilder<List<MenuItem>>(
        stream: menuProvider.menuStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: mochaColor),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading menu: ${snapshot.error}',
                style: const TextStyle(color: mochaColor),
              ),
            );
          }

          final allItems = snapshot.data ?? [];

          if (allItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 60,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No menu items found.',
                    style: TextStyle(
                      color: mochaColor.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap "Add Item" to get started.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Group items by category
          final Map<String, List<MenuItem>> groupedMenu = {};
          for (var item in allItems) {
            final category = item.category.trim();
            if (!groupedMenu.containsKey(category)) {
              groupedMenu[category] = [];
            }
            groupedMenu[category]!.add(item);
          }

          final categories = groupedMenu.keys.toList()..sort();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final items = groupedMenu[category]!;

              return Card(
                elevation: 0,
                color: Colors.white.withOpacity(0.6),
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    iconColor: mochaColor,
                    collapsedIconColor: mochaColor,
                    title: Text(
                      category.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: mochaColor,
                        letterSpacing: 1.1,
                      ),
                    ),
                    children: items
                        .map(
                          (item) =>
                              _buildMenuItemTile(item, mochaColor, accentColor),
                        )
                        .toList(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMenuItemTile(
    MenuItem item,
    Color mochaColor,
    Color accentColor,
  ) {
    return Column(
      children: [
        Divider(height: 1, color: accentColor.withOpacity(0.2)),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: item.imageUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.imageUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                            color: mochaColor,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.broken_image,
                        size: 20,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                )
              : Container(
                  width: 50,
                  height: 50,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.fastfood,
                    size: 24,
                    color: Colors.grey,
                  ),
                ),
          title: Text(
            item.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: item.isAvailable ? mochaColor : Colors.grey,
              decoration: item.isAvailable ? null : TextDecoration.lineThrough,
            ),
          ),
          subtitle: Text(
            '₹${item.price.toStringAsFixed(2)}',
            style: TextStyle(color: accentColor),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey),
                onPressed: () => _editItem(item),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => _deleteItem(item),
              ),
              const SizedBox(width: 4),
              Switch(
                value: item.isAvailable,
                onChanged: (val) => _toggleAvailability(item),
                activeThumbColor: Colors.green,
                activeTrackColor: Colors.green.withOpacity(0.2),
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.grey.withOpacity(0.2),
              ),
            ],
          ),
          onTap: () => _editItem(item),
        ),
      ],
    );
  }
}
