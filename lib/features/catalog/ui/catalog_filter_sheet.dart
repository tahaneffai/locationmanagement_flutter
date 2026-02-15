import 'package:flutter/material.dart';

class CatalogFilterSheet extends StatefulWidget {
  const CatalogFilterSheet({
    super.key,
    required this.initialBrand,
    required this.initialYear,
    required this.initialAvailableSale,
    required this.initialSort,
    required this.onApply,
    required this.onClear,
  });

  final String? initialBrand;
  final int? initialYear;
  final bool? initialAvailableSale;
  final String? initialSort;
  final void Function({
    String? brand,
    int? year,
    bool? availableSale,
    String? sort,
  }) onApply;
  final VoidCallback onClear;

  @override
  State<CatalogFilterSheet> createState() => _CatalogFilterSheetState();
}

class _CatalogFilterSheetState extends State<CatalogFilterSheet> {
  late final TextEditingController _brandController;
  late final TextEditingController _yearController;
  bool? _availableSale;
  String? _sort;

  @override
  void initState() {
    super.initState();
    _brandController = TextEditingController(text: widget.initialBrand ?? '');
    _yearController = TextEditingController(
      text: widget.initialYear != null ? widget.initialYear.toString() : '',
    );
    _availableSale = widget.initialAvailableSale;
    _sort = widget.initialSort;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _apply() {
    final brand = _brandController.text.trim();
    final yearRaw = _yearController.text.trim();
    final year = yearRaw.isEmpty ? null : int.tryParse(yearRaw);
    widget.onApply(
      brand: brand.isEmpty ? null : brand,
      year: year,
      availableSale: _availableSale,
      sort: _sort?.trim().isEmpty == true ? null : _sort,
    );
    Navigator.of(context).pop();
  }

  void _clear() {
    widget.onClear();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Row(
              children: [
                Text(
                  'Filters',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _brandController,
                  decoration: const InputDecoration(
                    labelText: 'Brand',
                    hintText: 'e.g. Toyota',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _yearController,
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    hintText: 'e.g. 2020',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<bool?>(
                  initialValue: _availableSale,
                  decoration: const InputDecoration(
                    labelText: 'Available for sale',
                  ),
                  items: const [
                    DropdownMenuItem<bool?>(value: null, child: Text('All')),
                    DropdownMenuItem<bool?>(value: true, child: Text('Yes')),
                    DropdownMenuItem<bool?>(value: false, child: Text('No')),
                  ],
                  onChanged: (value) => setState(() => _availableSale = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: _sort,
                  decoration: const InputDecoration(
                    labelText: 'Sort',
                  ),
                  items: const [
                    DropdownMenuItem<String?>(value: null, child: Text('Default')),
                    DropdownMenuItem<String?>(value: 'brand', child: Text('Brand')),
                    DropdownMenuItem<String?>(value: 'year', child: Text('Year')),
                  ],
                  onChanged: (value) => setState(() => _sort = value),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _clear,
                      child: const Text('Clear'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _apply,
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
