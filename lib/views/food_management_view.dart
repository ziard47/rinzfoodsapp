import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../models/food_item.dart';

class FoodManagementView extends StatefulWidget {
  final AppState state;

  const FoodManagementView({super.key, required this.state});

  @override
  State<FoodManagementView> createState() => _FoodManagementViewState();
}

class _FoodManagementViewState extends State<FoodManagementView> {
  String _searchQuery = '';
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final targetFoods = _showArchived
            ? widget.state.archivedFoodItems
            : widget.state.foodItems;
        final filteredFoods = targetFoods.where((food) {
          return food.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              food.category.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Top Search Bar & Add Button
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            color: FoodTheme.textSecondary,
                          ),
                          hintText: 'Search food catalog...',
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Active Menu'),
                      selected: !_showArchived,
                      selectedColor: FoodTheme.primaryColor,
                      labelStyle: TextStyle(
                        color: !_showArchived
                            ? Colors.white
                            : FoodTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _showArchived = false;
                          });
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Archived Menu'),
                      selected: _showArchived,
                      selectedColor: FoodTheme.accentColor,
                      labelStyle: TextStyle(
                        color: _showArchived
                            ? Colors.white
                            : FoodTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _showArchived = true;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Food Table / List
                Expanded(
                  child: filteredFoods.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.restaurant_menu,
                                size: 60,
                                color: FoodTheme.textSecondary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _showArchived
                                    ? 'No archived food items found.'
                                    : 'No active food items found.',
                                style: const TextStyle(
                                  color: FoodTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: filteredFoods.length,
                          itemBuilder: (context, index) {
                            final food = filteredFoods[index];
                            return _buildFoodItemRow(context, food);
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: _showArchived
              ? null
              : FloatingActionButton.extended(
                  heroTag: 'add_food_fab',
                  onPressed: () => _showAddEditFoodDialog(context, null),
                  icon: const Icon(Icons.add, color: Colors.black),
                  label: const Text(
                    'Add new food',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: FoodTheme.secondaryColor,
                ),
        );
      },
    );
  }

  Widget _buildFoodItemRow(BuildContext context, FoodItem food) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: FoodTheme.surfaceColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Icon(
                  _getCategoryIcon(food.category),
                  color: FoodTheme.primaryColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: FoodTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Portion: ${food.portion} | ${food.category}',
                    style: const TextStyle(
                      color: FoodTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  FoodTheme.formatLKR(food.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: FoodTheme.secondaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _showArchived
                      ? [
                          IconButton(
                            icon: const Icon(
                              Icons.unarchive,
                              color: Colors.green,
                              size: 18,
                            ),
                            onPressed: () =>
                                _confirmReactivateFood(context, food),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            tooltip: 'Reactivate Item',
                          ),
                        ]
                      : [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blueAccent,
                              size: 18,
                            ),
                            onPressed: () =>
                                _showAddEditFoodDialog(context, food),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            tooltip: 'Edit Item',
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.archive_outlined,
                              color: Colors.redAccent,
                              size: 18,
                            ),
                            onPressed: () => _confirmArchiveFood(context, food),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            tooltip: 'Archive Item',
                          ),
                        ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'mains':
        return Icons.dinner_dining;
      case 'snacks':
        return Icons.cookie;
      case 'beverages':
        return Icons.local_bar;
      case 'desserts':
        return Icons.icecream;
      default:
        return Icons.restaurant;
    }
  }

  void _showAddEditFoodDialog(BuildContext context, FoodItem? existingFood) {
    final isEditing = existingFood != null;
    final formKey = GlobalKey<FormState>();

    String name = existingFood?.name ?? '';
    double price = existingFood?.price ?? 0.0;
    String portion = existingFood?.portion ?? 'Regular';
    String category = existingFood?.category ?? 'Mains';

    final categories = ['Mains', 'Snacks', 'Beverages', 'Desserts'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Food Item' : 'Add Food Item'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name Input
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: 'Food Name'),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Enter food name'
                        : null,
                    onSaved: (val) => name = val!.trim(),
                  ),
                  const SizedBox(height: 12),
                  // Price Input
                  TextFormField(
                    initialValue: isEditing ? price.toString() : '',
                    decoration: const InputDecoration(labelText: 'Price (LKR)'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Enter price';
                      }
                      final parsed = double.tryParse(val);
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a valid positive price';
                      }
                      return null;
                    },
                    onSaved: (val) => price = double.parse(val!),
                  ),
                  const SizedBox(height: 12),
                  // Portion Input
                  TextFormField(
                    initialValue: portion,
                    decoration: const InputDecoration(
                      labelText: 'Portion size (e.g. Regular, 3 Pcs)',
                    ),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Enter portion details'
                        : null,
                    onSaved: (val) => portion = val!.trim(),
                  ),
                  const SizedBox(height: 16),
                  // Category Dropdown
                  const Text(
                    'Category',
                    style: TextStyle(
                      color: FoodTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: categories.map((cat) {
                      return DropdownMenuItem(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        category = val;
                      }
                    },
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();

                  final newItem = FoodItem(
                    id: existingFood?.id,
                    name: name,
                    price: price,
                    portion: portion,
                    category: category,
                  );

                  if (isEditing) {
                    widget.state.updateFoodItem(newItem);
                  } else {
                    widget.state.addFoodItem(newItem);
                  }

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing ? 'Food item updated!' : 'Food item added!',
                      ),
                      backgroundColor: FoodTheme.accentColor,
                    ),
                  );
                }
              },
              child: const Text('Save Dish'),
            ),
          ],
        );
      },
    );
  }

  void _confirmArchiveFood(BuildContext context, FoodItem food) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Archive Food Item?'),
          content: Text(
            'Are you sure you want to archive "${food.name}"? This item will be removed from POS grid, but order reports will keep order records.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (food.id != null) {
                  widget.state.archiveFoodItem(food.id!);
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${food.name}" has been archived.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('ARCHIVE'),
            ),
          ],
        );
      },
    );
  }

  void _confirmReactivateFood(BuildContext context, FoodItem food) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reactivate Food Item?'),
          content: Text(
            'Are you sure you want to reactivate "${food.name}"? It will appear back on the POS menu grid.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (food.id != null) {
                  widget.state.reactivateFoodItem(food.id!);
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${food.name}" has been reactivated!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Reactivate'),
            ),
          ],
        );
      },
    );
  }
}
