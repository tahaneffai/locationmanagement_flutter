import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/gradient_hero.dart';
import '../data/car.dart';
import '../providers/catalog_providers.dart';
import '../../rentals/data/reservation.dart';
import '../../rentals/ui/reservation_form_dialog.dart';
import '../../rentals/providers/rentals_providers.dart';

String _safeText(String? v) => (v == null || v.trim().isEmpty) ? 'Unknown' : v.trim();

class CarDetailsPage extends ConsumerWidget {
  const CarDetailsPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carAsync = ref.watch(carByIdProvider(id));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: carAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  err.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.error),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(carByIdProvider(id)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (car) => Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _HeroSection(car: car),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                      child: _CarDetailsContent(car: car),
                    ),
                  ),
                ],
              ),
            ),
            _BookCta(
              car: car,
              onBook: () => _openBookDialog(context, ref, car),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBookDialog(BuildContext context, WidgetRef ref, Car car) async {
    final api = ref.read(rentalsApiProvider);
    final created = await showDialog<Reservation>(
      context: context,
      builder: (context) => ReservationFormDialog(
        initialCar: car,
        onCreate: (req) => api.create(req),
      ),
    );
    if (!context.mounted) return;
    if (created != null) {
      ref.invalidate(myRentalsPagedProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip created. Complete payment to confirm.')),
      );
      if (created.id != null && created.id!.isNotEmpty) {
        context.go('/rentals/${created.id}?autopay=1');
      } else {
        context.go('/rentals');
      }
    }
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) {
    return const GradientHero(
      height: 220,
      icon: Icons.directions_car_rounded,
      iconSize: 80,
    );
  }
}

class _CarDetailsContent extends StatelessWidget {
  const _CarDetailsContent({required this.car});

  final Car car;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasRent = car.availableRent == true;
    final hasSale = car.availableSale == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_safeText(car.brand)} ${_safeText(car.model)}',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (car.year != null) ...[
          const SizedBox(height: 4),
          Text(
            'Year ${car.year}',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (hasRent)
              Chip(
                label: const Text('Rent'),
                backgroundColor: colorScheme.primaryContainer,
              ),
            if (hasSale)
              Chip(
                label: const Text('Sale'),
                backgroundColor: colorScheme.secondaryContainer,
              ),
            if (!hasRent && !hasSale)
              Chip(
                label: const Text('Unavailable'),
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Price',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (hasRent && car.priceRentDay != null)
                Text(
                  '\$${car.priceRentDay!.toStringAsFixed(0)} / day',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              if (!hasRent)
                Text(
                  'Not available to rent',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              if (hasRent && car.priceRentDay == null && car.priceSale != null)
                Text(
                  'Sale: \$${car.priceSale!.toStringAsFixed(0)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookCta extends StatelessWidget {
  const _BookCta({required this.car, required this.onBook});

  final Car car;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final canRent = car.availableRent == true;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: FilledButton(
          onPressed: canRent ? onBook : null,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(canRent ? 'Book now' : 'Not available for rent'),
        ),
      ),
    );
  }
}
