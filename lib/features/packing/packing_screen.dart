import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/storage_service.dart';

class PackingScreen extends StatefulWidget {
  const PackingScreen({super.key});

  @override
  State<PackingScreen> createState() => _PackingScreenState();
}

class _PackingScreenState extends State<PackingScreen> {
  String selectedCategory = 'All';

  final TextEditingController itemController = TextEditingController();

  final List<String> categories = [
    'All',
    'Essentials',
    'Clothing',
    'Toiletries',
    'Electronics',
    'Documents',
  ];

  final List<Map<String, dynamic>> items = [
    {'name': 'Passport / ID', 'category': 'Documents', 'done': false},
    {'name': 'Flight tickets', 'category': 'Documents', 'done': false},
    {'name': 'Travel insurance', 'category': 'Documents', 'done': false},
    {'name': 'Wallet and cash', 'category': 'Essentials', 'done': false},
    {'name': 'Sunglasses', 'category': 'Essentials', 'done': false},
    {'name': 'T-shirts', 'category': 'Clothing', 'done': false},
    {'name': 'Jeans / Trousers', 'category': 'Clothing', 'done': false},
    {'name': 'Comfortable shoes', 'category': 'Clothing', 'done': false},
    {
      'name': 'Toothbrush and toothpaste',
      'category': 'Toiletries',
      'done': false,
    },
    {'name': 'Shampoo and soap', 'category': 'Toiletries', 'done': false},
    {'name': 'Phone charger', 'category': 'Electronics', 'done': false},
    {'name': 'Power bank', 'category': 'Electronics', 'done': false},
    {'name': 'Headphones', 'category': 'Electronics', 'done': false},
  ];

  bool _loadingItems = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final hasSavedItems = await StorageService.hasCollection(
      StorageService.packing,
    );
    final savedItems = await StorageService.loadCollection(
      StorageService.packing,
    );
    if (!mounted) return;
    setState(() {
      if (hasSavedItems) {
        items
          ..clear()
          ..addAll(savedItems);
      }
      _loadingItems = false;
    });
    if (!hasSavedItems) await _saveItems();
  }

  Future<void> _saveItems() =>
      StorageService.saveCollection(StorageService.packing, items);

  int get completedCount => items.where((item) => item['done'] == true).length;

  double get progress => items.isEmpty ? 0 : completedCount / items.length;

  List<Map<String, dynamic>> get filteredItems {
    if (selectedCategory == 'All') return items;

    return items.where((item) => item['category'] == selectedCategory).toList();
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Essentials':
        return Icons.backpack_outlined;
      case 'Clothing':
        return Icons.checkroom_outlined;
      case 'Toiletries':
        return Icons.sanitizer_outlined;
      case 'Electronics':
        return Icons.devices_outlined;
      case 'Documents':
        return Icons.description_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  void _showAddItemDialog() {
    itemController.clear();
    String category = 'Essentials';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add packing item'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: itemController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Item name',
                      hintText: 'e.g. Camera',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Category',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.where((value) => value != 'All').map((
                      cat,
                    ) {
                      final isSelected = category == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => category = cat);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (itemController.text.trim().isEmpty) return;

                    setState(() {
                      items.add({
                        'name': itemController.text.trim(),
                        'category': category,
                        'done': false,
                      });
                    });

                    _saveItems();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add item'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteItem(Map<String, dynamic> item) {
    setState(() => items.remove(item));
    _saveItems();
  }

  @override
  void dispose() {
    itemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredItems;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed('home'),
        ),
        title: const Text('TripNest'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: _loadingItems
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GET READY TO GO',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Packing Checklist',
                            style: AppTextStyles.heading,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Never forget an essential. Prepare everything before your next adventure.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Progress card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.darkSurface
                                  : AppColors.darkBackground,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your packing progress',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '$completedCount / ${items.length} items packed',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${(progress * 100).toStringAsFixed(0)}%',
                                      style: const TextStyle(
                                        color: AppColors.secondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 9,
                                    backgroundColor: Colors.white24,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.primary,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  completedCount == items.length &&
                                          items.isNotEmpty
                                      ? 'Everything is packed. Have a great trip!'
                                      : '${items.length - completedCount} items left to pack',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text(
                            'Packing categories',
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 14),

                          // Category filters
                          SizedBox(
                            height: 42,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final category = categories[index];
                                final selected = selectedCategory == category;

                                return ChoiceChip(
                                  label: Text(category),
                                  selected: selected,
                                  onSelected: (_) {
                                    setState(() {
                                      selectedCategory = category;
                                    });
                                  },
                                  selectedColor: AppColors.primary,
                                  backgroundColor: Colors.white,
                                  side: BorderSide.none,
                                  showCheckmark: false,
                                  labelStyle: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your packing list',
                                style: AppTextStyles.title,
                              ),
                              Text(
                                '${filtered.length} items',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),

                  // Checklist items
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = filtered[index];
                        final isDone = item['done'] as bool;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: CheckboxListTile(
                            value: isDone,
                            onChanged: (value) {
                              setState(() {
                                item['done'] = value ?? false;
                              });
                              _saveItems();
                            },
                            activeColor: AppColors.primary,
                            controlAffinity: ListTileControlAffinity.leading,
                            secondary: IconButton(
                              tooltip: 'Delete item',
                              onPressed: () => _deleteItem(item),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.muted,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              item['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isDone
                                    ? AppColors.muted
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                Icon(
                                  _categoryIcon(item['category']),
                                  size: 13,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  item['category'],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }, childCount: filtered.length),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
