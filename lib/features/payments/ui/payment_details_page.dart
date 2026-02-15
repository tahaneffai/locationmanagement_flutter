import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../rentals/providers/rentals_providers.dart';
import '../data/payment.dart';
import '../providers/payments_providers.dart';

String _shortId(String? id) {
  if (id == null || id.isEmpty) return '—';
  if (id.length <= 12) return id;
  return '${id.substring(0, 8)}...';
}

String _formatDateTimeString(String? s) {
  if (s == null || s.isEmpty) return '—';
  try {
    return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(s));
  } catch (_) {
    return s;
  }
}

class PaymentDetailsPage extends ConsumerStatefulWidget {
  const PaymentDetailsPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<PaymentDetailsPage> createState() =>
      _PaymentDetailsPageState();
}

class _PaymentDetailsPageState extends ConsumerState<PaymentDetailsPage> {
  bool _completing = false;

  Future<void> _completePayment() async {
    final payment = ref.read(paymentByIdProvider(widget.id)).valueOrNull;
    final referenceId = payment?.referenceId;
    setState(() => _completing = true);
    try {
      await ref.read(paymentsApiProvider).completePayment(widget.id);
      if (!mounted) return;
      ref.invalidate(paymentByIdProvider(widget.id));
      ref.invalidate(paymentsPagedProvider);
      if (referenceId != null && referenceId.isNotEmpty) {
        ref.invalidate(paymentForReservationProvider(referenceId));
        ref.invalidate(rentalByIdProvider(referenceId));
        ref.invalidate(myRentalsPagedProvider);
      }
      setState(() => _completing = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment completed')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _completing = false);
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
    final paymentAsync = ref.watch(paymentByIdProvider(widget.id));

    return Scaffold(
      body: paymentAsync.when(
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
                  onPressed: () => ref.invalidate(paymentByIdProvider(widget.id)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/rentals');
                    }
                  },
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
        data: (payment) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Chip(
                        label: Text(
                          paymentStatusLabel(payment.status),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        backgroundColor: _statusColor(context, payment.status),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      if (payment.amount != null) ...[
                        const SizedBox(height: 24),
                        Text(
                          '\$${payment.amount!.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                        if (payment.currency != null &&
                            payment.currency!.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            payment.currency!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Reference',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${payment.referenceType ?? '—'} · ${_shortId(payment.referenceId)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (payment.createdAt != null &&
                          payment.createdAt!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Created ${_formatDateTimeString(payment.createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (payment.status?.toUpperCase() == 'PENDING')
                FilledButton(
                  onPressed: _completing ? null : _completePayment,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _completing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete payment'),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No further actions available.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context, String? status) {
    if (status == null) return Theme.of(context).colorScheme.surfaceContainerHighest;
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return Theme.of(context).colorScheme.primaryContainer;
      case 'FAILED':
        return Theme.of(context).colorScheme.errorContainer;
      case 'PENDING':
        return Theme.of(context).colorScheme.secondaryContainer;
      default:
        return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }
}
