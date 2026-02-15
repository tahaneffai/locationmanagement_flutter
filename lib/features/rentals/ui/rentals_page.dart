import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/reservation.dart';
import '../data/rentals_page_result.dart';
import '../providers/rentals_providers.dart';
import '../providers/rentals_state.dart';
import 'reservation_form_dialog.dart';

const List<_StatusTab> _statusTabs = [
  _StatusTab(label: 'All', value: null),
  _StatusTab(label: 'Pending', value: 'PENDING'),
  _StatusTab(label: 'Confirmed', value: 'CONFIRMED'),
  _StatusTab(label: 'Completed', value: 'COMPLETED'),
  _StatusTab(label: 'Cancelled', value: 'CANCELLED'),
];

class _StatusTab {
  const _StatusTab({required this.label, required this.value});
  final String label;
  final String? value;
}

String _formatDate(String? s) {
  if (s == null || s.isEmpty) return '—';
  try {
    return DateFormat('dd MMM').format(DateTime.parse(s));
  } catch (_) {
    return s;
  }
}

class RentalsPage extends ConsumerStatefulWidget {
  const RentalsPage({super.key});

  @override
  ConsumerState<RentalsPage> createState() => _RentalsPageState();
}

class _RentalsPageState extends ConsumerState<RentalsPage> {
  Future<void> _reload() async {
    ref.invalidate(myRentalsPagedProvider);
  }

  void _setStatus(String? status) {
    ref.read(rentalsFilterProvider.notifier).update(
          userId: null,
          status: status,
          sort: 'createdAt',
        );
    ref.invalidate(myRentalsPagedProvider);
  }

  void _clearFilters() {
    ref.read(rentalsFilterProvider.notifier).reset();
    ref.invalidate(myRentalsPagedProvider);
  }

  Future<void> _openBookDialog() async {
    final api = ref.read(rentalsApiProvider);
    final created = await showDialog<Reservation>(
      context: context,
      builder: (context) => ReservationFormDialog(
        onCreate: (req) => api.create(req),
      ),
    );
    if (!mounted) return;
    if (created != null) {
      ref.invalidate(myRentalsPagedProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reservation created')),
      );
      if (created.id != null && created.id!.isNotEmpty) {
        context.go('/rentals/${created.id}');
      }
    }
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 24,
                  width: 100,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 18,
                  width: 180,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 16,
                  width: 80,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final hasFilters = ref.read(rentalsFilterProvider).hasActiveFilters;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No trips yet',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try clearing filters or book a car.'
                  : 'Book a car to get started.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (hasFilters)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear filters'),
                ),
              ),
            FilledButton.icon(
              onPressed: _openBookDialog,
              icon: const Icon(Icons.add),
              label: const Text('Book a car'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context,
    RentalsFilter filter,
    RentalsMeta meta,
  ) {
    final total = meta.total;
    final page = meta.page;
    final size = meta.size;
    final totalPages = size > 0 ? (total / size).ceil().clamp(0, 0x7fffffff) : 0;
    final hasNext = (page + 1) * size < total;
    final hasPrev = page > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                ? () => ref.read(rentalsFilterProvider.notifier).prevPage()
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
                ? () => ref.read(rentalsFilterProvider.notifier).nextPage()
                : null,
            tooltip: 'Next page',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(rentalsFilterProvider);
    final pagedAsync = ref.watch(myRentalsPagedProvider);
    final currentStatus = filter.status;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<String?>(
                segments: _statusTabs
                    .map(
                      (t) => ButtonSegment<String?>(
                        value: t.value,
                        label: Text(t.label),
                      ),
                    )
                    .toList(),
                selected: {currentStatus},
                onSelectionChanged: (Set<String?> selected) {
                  _setStatus(selected.first);
                },
                showSelectedIcon: false,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _reload,
              child: pagedAsync.when(
                loading: () => _buildLoadingSkeleton(context),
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
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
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
                  if (result.items.isEmpty) {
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
                          itemCount: result.items.length,
                          itemBuilder: (context, index) {
                            final r = result.items[index];
                            return _ReservationCard(
                              reservation: r,
                              onTap: r.id != null && r.id!.isNotEmpty
                                  ? () => context.go('/rentals/${r.id}')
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBookDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Book'),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.reservation,
    this.onTap,
  });

  final Reservation reservation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = reservation.status;
    final dateRange =
        '${_formatDate(reservation.startDate)} – ${_formatDate(reservation.endDate)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(
                      reservationStatusLabel(status),
                      style: theme.textTheme.labelMedium,
                    ),
                    backgroundColor: _statusColor(colorScheme, status),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                dateRange,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (reservation.totalAmount != null) ...[
                const SizedBox(height: 4),
                Text(
                  '\$${reservation.totalAmount!.toStringAsFixed(2)} total',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(ColorScheme scheme, String? s) {
    switch (s?.toUpperCase()) {
      case 'PENDING':
        return scheme.secondaryContainer;
      case 'CONFIRMED':
        return scheme.primaryContainer;
      case 'COMPLETED':
        return scheme.tertiaryContainer;
      case 'CANCELLED':
        return scheme.errorContainer;
      default:
        return scheme.surfaceContainerHighest;
    }
  }
}
