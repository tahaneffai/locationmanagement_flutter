import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../catalog/data/car.dart';
import '../../catalog/providers/catalog_providers.dart';
import '../../payments/data/payment.dart' show paymentStatusLabel, Payment;
import '../../payments/data/payment_request.dart';
import '../../payments/providers/payments_providers.dart';
import '../data/reservation.dart';
import '../providers/rentals_providers.dart';

DateTime? _parseDate(String? s) {
  if (s == null || s.isEmpty) return null;
  try {
    return DateTime.parse(s);
  } catch (_) {
    return null;
  }
}

int _daysBetween(DateTime start, DateTime end) {
  final days = end.difference(start).inDays;
  return days < 1 ? 1 : days;
}

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
    ),
  );
}

String _formatDateString(String? s) {
  if (s == null || s.isEmpty) return '—';
  try {
    return DateFormat('dd MMM yyyy').format(DateTime.parse(s));
  } catch (_) {
    return s;
  }
}

class ReservationDetailsPage extends ConsumerStatefulWidget {
  const ReservationDetailsPage({
    super.key,
    required this.id,
    this.autopay = false,
  });

  final String id;
  final bool autopay;

  @override
  ConsumerState<ReservationDetailsPage> createState() =>
      _ReservationDetailsPageState();
}

class _ReservationDetailsPageState extends ConsumerState<ReservationDetailsPage> {
  bool _savingStatus = false;

  Future<void> _updateStatus(Reservation reservation, String status) async {
    setState(() => _savingStatus = true);
    try {
      await ref.read(rentalsApiProvider).updateStatus(reservation.id!, status);
      if (!mounted) return;
      ref.invalidate(rentalByIdProvider(widget.id));
      ref.invalidate(myRentalsPagedProvider);
      setState(() => _savingStatus = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status updated')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _savingStatus = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reservationAsync = ref.watch(rentalByIdProvider(widget.id));

    return Scaffold(
      body: reservationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  err.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(rentalByIdProvider(widget.id)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => context.go('/rentals'),
                  child: const Text('Back to My Trips'),
                ),
              ],
            ),
          ),
        ),
        data: (reservation) => _ReservationDetailsContent(
          reservation: reservation,
          savingStatus: _savingStatus,
          onUpdateStatus: _updateStatus,
          autopay: widget.autopay,
        ),
      ),
    );
  }
}

class _ReservationDetailsContent extends ConsumerWidget {
  const _ReservationDetailsContent({
    required this.reservation,
    required this.savingStatus,
    required this.onUpdateStatus,
    this.autopay = false,
  });

  final Reservation reservation;
  final bool savingStatus;
  final void Function(Reservation reservation, String status) onUpdateStatus;
  final bool autopay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentAsync = ref.watch(paymentForReservationProvider(reservation.id!));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusChip(status: reservation.status),
          const SizedBox(height: 24),
          paymentAsync.when(
            data: (payment) => _TripTimeline(
              reservation: reservation,
              payment: payment,
            ),
            loading: () => _TripTimeline(
              reservation: reservation,
              payment: null,
            ),
            error: (_, __) => _TripTimeline(
              reservation: reservation,
              payment: null,
            ),
          ),
          const SizedBox(height: 24),
          _TripSummaryCard(reservation: reservation),
          if (reservation.carId != null &&
              reservation.carId!.trim().isNotEmpty) ...[
            const SizedBox(height: 20),
            _CarSection(carId: reservation.carId!),
          ],
          const SizedBox(height: 24),
          _PaymentSection(
            reservation: reservation,
            paymentAsync: paymentAsync,
            autoStartPayment: autopay,
            onPayNow: (paymentId) async {
              await context.push('/payments/$paymentId');
              if (context.mounted) {
                ref.invalidate(rentalByIdProvider(reservation.id!));
                ref.invalidate(myRentalsPagedProvider);
                ref.invalidate(paymentForReservationProvider(reservation.id!));
              }
            },
            onRefreshPayment: () =>
                ref.invalidate(paymentForReservationProvider(reservation.id!)),
          ),
          const SizedBox(height: 24),
          _StatusActionsCard(
            reservation: reservation,
            saving: savingStatus,
            onUpdateStatus: onUpdateStatus,
          ),
        ],
      ),
    );
  }
}

class _TripTimeline extends StatelessWidget {
  const _TripTimeline({
    required this.reservation,
    required this.payment,
  });

  final Reservation reservation;
  final Payment? payment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = reservation.status?.toUpperCase();
    final paid = (payment?.status?.toUpperCase() ?? '') == 'SUCCESS';
    final confirmed = status == 'CONFIRMED' || status == 'COMPLETED';
    final completed = status == 'COMPLETED';

    const steps = ['Booked', 'Paid', 'Confirmed', 'Completed'];
    final stepDone = [true, paid, confirmed, completed];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (int i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 36),
                      color: stepDone[i - 1]
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                    ),
                  ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: stepDone[i]
                              ? colorScheme.primary
                              : colorScheme.surfaceContainerHighest,
                        ),
                        child: stepDone[i]
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: colorScheme.onPrimary,
                              )
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: stepDone[i]
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    Color bg;
    switch (status?.toUpperCase()) {
      case 'PENDING':
        bg = colorScheme.secondaryContainer;
        break;
      case 'CONFIRMED':
        bg = colorScheme.primaryContainer;
        break;
      case 'COMPLETED':
        bg = colorScheme.tertiaryContainer;
        break;
      case 'CANCELLED':
        bg = colorScheme.errorContainer;
        break;
      default:
        bg = colorScheme.surfaceContainerHighest;
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        label: Text(reservationStatusLabel(status)),
        backgroundColor: bg,
      ),
    );
  }
}

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip dates',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_formatDateString(reservation.startDate)} – ${_formatDateString(reservation.endDate)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (reservation.totalAmount != null) ...[
              const SizedBox(height: 16),
              Text(
                'Total',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${reservation.totalAmount!.toStringAsFixed(2)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _carTitle(Car car) {
  final b = car.brand?.trim() ?? '';
  final m = car.model?.trim() ?? '';
  final t = '$b $m'.trim();
  return t.isEmpty ? 'Car' : t;
}

class _CarSection extends ConsumerWidget {
  const _CarSection({required this.carId});

  final String carId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final carAsync = ref.watch(carByIdProvider(carId));

    return carAsync.when(
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 16),
              Text(
                'Loading car...',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
      error: (_, __) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Could not load car',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => ref.invalidate(carByIdProvider(carId)),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (car) => Card(
        child: InkWell(
          onTap: () => context.push('/catalog/${car.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.directions_car_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _carTitle(car),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (car.year != null)
                        Text(
                          '${car.year}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentSection extends ConsumerStatefulWidget {
  const _PaymentSection({
    required this.reservation,
    required this.paymentAsync,
    required this.onPayNow,
    required this.onRefreshPayment,
    this.autoStartPayment = false,
  });

  final Reservation reservation;
  final AsyncValue<Payment?> paymentAsync;
  final Future<void> Function(String paymentId) onPayNow;
  final VoidCallback onRefreshPayment;
  final bool autoStartPayment;

  @override
  ConsumerState<_PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends ConsumerState<_PaymentSection> {
  bool _creatingPayment = false;
  bool _autoPayTriggered = false;
  bool _autoNavigateToPaymentTriggered = false;

  Future<void> _createPayment() async {
    if (_creatingPayment) return;
    final reservation = widget.reservation;
    final id = reservation.id;
    if (id == null) return;
    setState(() => _creatingPayment = true);
    try {
      double amount = 0;
      if (reservation.totalAmount != null && reservation.totalAmount! > 0) {
        amount = reservation.totalAmount!;
      } else {
        final start = _parseDate(reservation.startDate);
        final end = _parseDate(reservation.endDate);
        final durationDays = (start != null && end != null)
            ? _daysBetween(start, end)
            : 1;
        Car? car;
        if (reservation.carId != null && reservation.carId!.isNotEmpty) {
          try {
            car = await ref.read(
              carByIdProvider(reservation.carId!).future,
            );
          } catch (_) {}
        }
        final rentDayPrice = car?.priceRentDay ?? 0;
        amount = durationDays * rentDayPrice;
      }
      if (amount <= 0) {
        if (mounted) {
          _showSnack(context, 'Cannot create payment: missing amount',
              isError: true);
        }
        return;
      }
      final api = ref.read(paymentsApiProvider);
      final created = await api.createPayment(
        PaymentRequest(
          referenceId: id,
          referenceType: 'PURCHASE',
          amount: amount,
        ),
      );
      if (!mounted) return;
      ref.invalidate(paymentForReservationProvider(id));
      final paymentId = created.id;
      if (paymentId != null) {
        context.push('/payments/$paymentId');
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      if (mounted) _showSnack(context, msg.isNotEmpty ? msg : 'Payment creation failed', isError: true);
    } finally {
      if (mounted) setState(() => _creatingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final reservation = widget.reservation;
    final paymentAsync = widget.paymentAsync;
    final onPayNow = widget.onPayNow;
    final onRefreshPayment = widget.onRefreshPayment;
    final status = reservation.status?.toUpperCase();
    final isReservationPending = status == 'PENDING';

    return paymentAsync.when(
      loading: () => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 16),
              Text(
                'Checking payment...',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (payment) {
        final autoStart = widget.autoStartPayment;
        if (payment == null || payment.id == null) {
          if (!isReservationPending) return const SizedBox.shrink();
          if (autoStart && !_autoPayTriggered && !_creatingPayment) {
            _autoPayTriggered = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _createPayment();
            });
          }
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Payment required',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete payment to continue.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: _creatingPayment ? null : _createPayment,
                    icon: _creatingPayment
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_card, size: 20),
                    label: Text(_creatingPayment ? 'Creating...' : 'Generate payment'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _creatingPayment ? null : onRefreshPayment,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            ),
          );
        }
        if (widget.autoStartPayment &&
            payment.id != null &&
            (payment.status?.toUpperCase() ?? '') == 'PENDING' &&
            isReservationPending &&
            !_autoNavigateToPaymentTriggered) {
          _autoNavigateToPaymentTriggered = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.push('/payments/${payment.id}');
          });
        }
        final paymentStatus = payment.status?.toUpperCase();
        final isPaymentPending = paymentStatus == 'PENDING';
        final isPaymentFailed = paymentStatus == 'FAILED';
        final isPaymentSuccess = paymentStatus == 'SUCCESS';

        if (isPaymentSuccess) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Payment received',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your reservation will be confirmed shortly.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (isPaymentFailed && isReservationPending) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: colorScheme.error,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Payment failed',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async => await onPayNow(payment.id!),
                    icon: const Icon(Icons.payment),
                    label: const Text('Retry payment'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (isPaymentFailed && !isReservationPending) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: colorScheme.error,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Payment: ${paymentStatusLabel(payment.status)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }

        if (isPaymentPending && isReservationPending) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Complete your payment',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (payment.amount != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '\$${payment.amount!.toStringAsFixed(2)}'
                      '${payment.currency != null && payment.currency!.isNotEmpty ? ' ${payment.currency}' : ''}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async => await onPayNow(payment.id!),
                    icon: const Icon(Icons.payment),
                    label: const Text('Pay now'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.payment,
                  color: colorScheme.onSurfaceVariant,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Payment: ${paymentStatusLabel(payment.status)}',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusActionsCard extends StatelessWidget {
  const _StatusActionsCard({
    required this.reservation,
    required this.saving,
    required this.onUpdateStatus,
  });

  final Reservation reservation;
  final bool saving;
  final void Function(Reservation reservation, String status) onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = reservation.status?.toUpperCase();

    if (status == 'CANCELLED' || status == 'COMPLETED') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'No further actions available.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    if (status == 'PENDING') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.tonalIcon(
                onPressed: saving
                    ? null
                    : () => onUpdateStatus(reservation, 'CANCELLED'),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel trip'),
                style: FilledButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (status == 'CONFIRMED') {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: saving
                    ? null
                    : () => onUpdateStatus(reservation, 'COMPLETED'),
                icon: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.done_all),
                label: const Text('Mark as completed'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: saving
                    ? null
                    : () => onUpdateStatus(reservation, 'CANCELLED'),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel trip'),
                style: FilledButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
