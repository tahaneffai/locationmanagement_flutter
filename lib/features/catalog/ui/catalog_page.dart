import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../data/car.dart';
import '../data/catalog_page_result.dart';
import '../providers/catalog_providers.dart';
import '../providers/catalog_state.dart';
import 'catalog_filter_sheet.dart';

enum _AvailabilityFilter { all, rent, sale }

String _safeText(String? v) => (v == null || v.trim().isEmpty) ? 'Unknown' : v.trim();

class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  _AvailabilityFilter _filter = _AvailabilityFilter.all;

  Future<void> _reload() async {
    ref.invalidate(carsPagedProvider);
  }

  void _openFilterSheet() {
    final filter = ref.read(catalogFilterProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => CatalogFilterSheet(
        initialBrand: filter.brand,
        initialYear: filter.year,
        initialAvailableSale: filter.availableSale,
        initialSort: filter.sort,
        onApply: ({brand, year, availableSale, sort}) {
          ref.read(catalogFilterProvider.notifier).update(
                brand: brand,
                year: year,
                availableSale: availableSale,
                sort: sort,
              );
          ref.invalidate(carsPagedProvider);
        },
        onClear: () {
          ref.read(catalogFilterProvider.notifier).reset();
          ref.invalidate(carsPagedProvider);
        },
      ),
    );
  }

  void _clearFilters() {
    ref.read(catalogFilterProvider.notifier).reset();
    ref.invalidate(carsPagedProvider);
  }

  List<Car> _filterCars(List<Car> cars) {
    switch (_filter) {
      case _AvailabilityFilter.rent:
        return cars.where((c) => c.availableRent == true).toList();
      case _AvailabilityFilter.sale:
        return cars.where((c) => c.availableSale == true).toList();
      case _AvailabilityFilter.all:
        return cars;
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final hasFilters = ref.read(catalogFilterProvider).hasActiveFilters;
    return EmptyState(
      title: 'No cars found',
      icon: Icons.directions_car_outlined,
      subtitle: hasFilters
          ? 'Try clearing filters.'
          : 'No cars available at the moment.',
      action: hasFilters
          ? OutlinedButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear),
              label: const Text('Clear filters'),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(catalogFilterProvider);
    final pagedAsync = ref.watch(carsPagedProvider);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Filters',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (filter.hasActiveFilters) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Active',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _openFilterSheet,
                          icon: const Icon(Icons.tune, size: 18),
                          label: const Text('Filter'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (filter.hasActiveFilters)
                          OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.clear, size: 18),
                            label: const Text('Clear'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                          ),
                        if (filter.hasActiveFilters) const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          onPressed: _reload,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Refresh'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _filter == _AvailabilityFilter.all,
                            onSelected: (_) => setState(() => _filter = _AvailabilityFilter.all),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Rent'),
                            selected: _filter == _AvailabilityFilter.rent,
                            onSelected: (_) => setState(() => _filter = _AvailabilityFilter.rent),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Sale'),
                            selected: _filter == _AvailabilityFilter.sale,
                            onSelected: (_) => setState(() => _filter = _AvailabilityFilter.sale),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: pagedAsync.when(
                loading: () => const LoadingSkeleton(itemCount: 5, itemHeight: 220),
                error: (err, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
                data: (result) {
                  final filtered = _filterCars(result.items);
                  if (filtered.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 320,
                          child: _buildEmptyState(context),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final car = filtered[index];
                            return _AnimatedCarCard(
                              index: index,
                              car: car,
                              onTap: car.id != null && car.id!.isNotEmpty
                                  ? () => context.go('/catalog/${car.id}')
                                  : null,
                            );
                          },
                        ),
                      ),
                      _buildPagination(context, filter, result.meta),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context,
    CatalogFilter filter,
    CatalogMeta meta,
  ) {
    final total = meta.total;
    final page = meta.page;
    final size = meta.size;
    final totalPages = size > 0 ? (total / size).ceil().clamp(0, 0x7fffffff) : 0;
    final hasNext = (page + 1) * size < total;
    final hasPrev = page > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: hasPrev
                ? () => ref.read(catalogFilterProvider.notifier).prevPage()
                : null,
            tooltip: 'Previous page',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Page ${page + 1}${totalPages > 0 ? ' / $totalPages' : ''}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: hasNext
                ? () => ref.read(catalogFilterProvider.notifier).nextPage()
                : null,
            tooltip: 'Next page',
          ),
        ],
      ),
    );
  }
}

class _AnimatedCarCard extends StatelessWidget {
  const _AnimatedCarCard({
    required this.index,
    required this.car,
    this.onTap,
  });

  final int index;
  final Car car;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 280 + (index.clamp(0, 10) * 40)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _CarCard(car: car, onTap: onTap),
    );
  }
}

class _CarCard extends StatelessWidget {
  const _CarCard({
    required this.car,
    this.onTap,
  });

  final Car car;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasRent = car.availableRent == true;
    final hasSale = car.availableSale == true;
    final hasAnyAvailability = hasRent || hasSale;
    final label = '${_safeText(car.brand)} ${_safeText(car.model)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.6),
                    colorScheme.secondaryContainer.withValues(alpha: 0.4),
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.directions_car_rounded,
                  size: 56,
                  color: colorScheme.primary.withValues(alpha: 0.9),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (car.year != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${car.year}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (hasRent)
                        Chip(
                          label: const Text('Rent'),
                          backgroundColor: colorScheme.primaryContainer,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      if (hasSale)
                        Chip(
                          label: const Text('Sale'),
                          backgroundColor: colorScheme.secondaryContainer,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      if (!hasAnyAvailability)
                        Chip(
                          label: const Text('Unavailable'),
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  if (hasRent && car.priceRentDay != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      '\$${car.priceRentDay!.toStringAsFixed(0)} / day',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ] else if (car.priceSale != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Sale \$${car.priceSale!.toStringAsFixed(0)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
