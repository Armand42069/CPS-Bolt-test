import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../utils/constants.dart';
import 'product_card.dart';

/// Responsive product grid
class ResponsiveProductGrid extends StatelessWidget {
  final List<ItemModel> items;
  final Function(ItemModel)? onItemTap;
  final Function(ItemModel)? onItemEdit;
  final Function(ItemModel)? onItemDelete;
  final bool showActions;
  final bool isLoading;

  const ResponsiveProductGrid({
    super.key,
    required this.items,
    this.onItemTap,
    this.onItemEdit,
    this.onItemDelete,
    this.showActions = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: AppConstants.textSecondaryColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 18,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);
        
        return GridView.builder(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.75,
            crossAxisSpacing: AppConstants.defaultPadding,
            mainAxisSpacing: AppConstants.defaultPadding,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ProductCard(
              item: item,
              onTap: onItemTap != null ? () => onItemTap!(item) : null,
              onEdit: onItemEdit != null ? () => onItemEdit!(item) : null,
              onDelete: onItemDelete != null ? () => onItemDelete!(item) : null,
              showActions: showActions,
            );
          },
        );
      },
    );
  }

  int _getCrossAxisCount(double width) {
    if (width >= AppConstants.desktopBreakpoint) {
      return AppConstants.largeDesktopGridColumns;
    } else if (width >= AppConstants.tabletBreakpoint) {
      return AppConstants.desktopGridColumns;
    } else if (width >= AppConstants.mobileBreakpoint) {
      return AppConstants.tabletGridColumns;
    } else {
      return AppConstants.mobileGridColumns;
    }
  }
}

/// Product grid with search and filter
class ProductGridWithSearch extends StatefulWidget {
  final List<ItemModel> items;
  final Function(ItemModel)? onItemTap;
  final Function(ItemModel)? onItemEdit;
  final Function(ItemModel)? onItemDelete;
  final bool showActions;

  const ProductGridWithSearch({
    super.key,
    required this.items,
    this.onItemTap,
    this.onItemEdit,
    this.onItemDelete,
    this.showActions = true,
  });

  @override
  State<ProductGridWithSearch> createState() => _ProductGridWithSearchState();
}

class _ProductGridWithSearchState extends State<ProductGridWithSearch> {
  final TextEditingController _searchController = TextEditingController();
  List<ItemModel> _filteredItems = [];
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    setState(() {
      _filteredItems = widget.items.where((item) {
        final matchesSearch = _searchController.text.isEmpty ||
            item.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            (item.description?.toLowerCase().contains(_searchController.text.toLowerCase()) ?? false);

        final matchesCategory = _selectedCategory == null ||
            item.category == _selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  List<String> _getCategories() {
    final categories = widget.items
        .where((item) => item.category != null)
        .map((item) => item.category!)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and filter bar
        Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String?>(
                value: _selectedCategory,
                hint: const Text('Category'),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('All Categories'),
                  ),
                  ..._getCategories().map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                    _filterItems();
                  });
                },
              ),
            ],
          ),
        ),
        
        // Results count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${_filteredItems.length} products',
              style: TextStyle(
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Grid
        Expanded(
          child: ResponsiveProductGrid(
            items: _filteredItems,
            onItemTap: widget.onItemTap,
            onItemEdit: widget.onItemEdit,
            onItemDelete: widget.onItemDelete,
            showActions: widget.showActions,
          ),
        ),
      ],
    );
  }
}
