import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Filter chip widget
class FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryColor : AppConstants.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppConstants.primaryColor : Colors.grey.shade700,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppConstants.textPrimaryColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Date range filter
class DateRangeFilter extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?, DateTime?) onDateRangeChanged;

  const DateRangeFilter({
    super.key,
    this.startDate,
    this.endDate,
    required this.onDateRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today),
            label: Text(startDate != null
                ? '${startDate!.day}/${startDate!.month}/${startDate!.year}'
                : 'Start Date'),
            onPressed: () => _selectDate(context, true),
          ),
        ),
        const SizedBox(width: 8),
        const Text('to'),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today),
            label: Text(endDate != null
                ? '${endDate!.day}/${endDate!.month}/${endDate!.year}'
                : 'End Date'),
            onPressed: () => _selectDate(context, false),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStartDate ? (startDate ?? DateTime.now()) : (endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      if (isStartDate) {
        onDateRangeChanged(date, endDate);
      } else {
        onDateRangeChanged(startDate, date);
      }
    }
  }
}

/// Price range filter
class PriceRangeFilter extends StatelessWidget {
  final double minPrice;
  final double maxPrice;
  final double currentMin;
  final double currentMax;
  final Function(double, double) onRangeChanged;

  const PriceRangeFilter({
    super.key,
    required this.minPrice,
    required this.maxPrice,
    required this.currentMin,
    required this.currentMax,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Range: R${currentMin.toStringAsFixed(0)} - R${currentMax.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        RangeSlider(
          values: RangeValues(currentMin, currentMax),
          min: minPrice,
          max: maxPrice,
          divisions: 100,
          labels: RangeLabels(
            'R${currentMin.toStringAsFixed(0)}',
            'R${currentMax.toStringAsFixed(0)}',
          ),
          onChanged: (values) {
            onRangeChanged(values.start, values.end);
          },
        ),
      ],
    );
  }
}

/// Filter drawer
class FilterDrawer extends StatelessWidget {
  final List<String>? categories;
  final String? selectedCategory;
  final Function(String?)? onCategoryChanged;
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?, DateTime?)? onDateRangeChanged;
  final double? minPrice;
  final double? maxPrice;
  final double? currentMinPrice;
  final double? currentMaxPrice;
  final Function(double, double)? onPriceRangeChanged;
  final VoidCallback? onClearFilters;
  final VoidCallback? onApplyFilters;

  const FilterDrawer({
    super.key,
    this.categories,
    this.selectedCategory,
    this.onCategoryChanged,
    this.startDate,
    this.endDate,
    this.onDateRangeChanged,
    this.minPrice,
    this.maxPrice,
    this.currentMinPrice,
    this.currentMaxPrice,
    this.onPriceRangeChanged,
    this.onClearFilters,
    this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              color: AppConstants.primaryColor,
              child: const Row(
                children: [
                  Icon(Icons.filter_list, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Filters',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Filters
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Category filter
                  if (categories != null && onCategoryChanged != null) ...[
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String?>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All Categories'),
                        ),
                        ...categories!.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }),
                      ],
                      onChanged: onCategoryChanged,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Date range filter
                  if (onDateRangeChanged != null) ...[
                    const Text(
                      'Date Range',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DateRangeFilter(
                      startDate: startDate,
                      endDate: endDate,
                      onDateRangeChanged: onDateRangeChanged!,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Price range filter
                  if (minPrice != null &&
                      maxPrice != null &&
                      currentMinPrice != null &&
                      currentMaxPrice != null &&
                      onPriceRangeChanged != null) ...[
                    const Text(
                      'Price Range',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    PriceRangeFilter(
                      minPrice: minPrice!,
                      maxPrice: maxPrice!,
                      currentMin: currentMinPrice!,
                      currentMax: currentMaxPrice!,
                      onRangeChanged: onPriceRangeChanged!,
                    ),
                  ],
                ],
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade800),
                ),
              ),
              child: Row(
                children: [
                  if (onClearFilters != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onClearFilters,
                        child: const Text('Clear'),
                      ),
                    ),
                  if (onClearFilters != null && onApplyFilters != null)
                    const SizedBox(width: 8),
                  if (onApplyFilters != null)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onApplyFilters,
                        child: const Text('Apply'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
