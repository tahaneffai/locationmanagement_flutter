import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../../catalog/data/car.dart';
import '../../catalog/providers/catalog_providers.dart';
import '../data/reservation.dart';
import '../data/reservation_request.dart';

String _carLabel(Car car) {
  final b = car.brand ?? '';
  final m = car.model ?? '';
  final y = car.year != null ? ' (${car.year})' : '';
  return '$b $m$y'.trim().isEmpty ? 'Car ${car.id ?? '?'}' : '$b $m$y'.trim();
}

/// Dialog to create a reservation. On success pops with true.
/// Uses currentUserProvider for userId and allCarsProvider for car selection.
/// [initialCar] preselects the car (e.g. when opening from car details).
class ReservationFormDialog extends ConsumerStatefulWidget {
  const ReservationFormDialog({
    super.key,
    required this.onCreate,
    this.initialCar,
  });

  final Future<Reservation> Function(ReservationRequest request) onCreate;
  final Car? initialCar;

  @override
  ConsumerState<ReservationFormDialog> createState() =>
      _ReservationFormDialogState();
}

class _ReservationFormDialogState extends ConsumerState<ReservationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  Car? _selectedCar;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedCar = widget.initialCar;
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = _startDate!.add(const Duration(days: 1));
  }

  int get _durationDays {
    if (_startDate == null || _endDate == null) return 0;
    final days = _endDate!.difference(_startDate!).inDays;
    return days < 1 ? 1 : days;
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate == null || _endDate!.isBefore(picked)) {
          _endDate = picked.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final first = _startDate ?? DateTime.now();
    final initial = _endDate ?? first.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(first) || initial.isAtSameMomentAs(first)
          ? initial
          : first.add(const Duration(days: 1)),
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Unable to identify your account. Try logging out and back in.')),
      );
      return;
    }
    if (_selectedCar?.id == null || _selectedCar!.id!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a car')),
      );
      return;
    }
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select start date')),
      );
      return;
    }
    if (_endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select end date')),
      );
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('End date must be on or after start date')),
      );
      return;
    }
    final req = ReservationRequest(
      userId: userId,
      carId: _selectedCar!.id!,
      startDate: _startDate!,
      endDate: _endDate!,
    );
    setState(() => _loading = true);
    try {
      final created = await widget.onCreate(req);
      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.of(context).pop(created);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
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
    final userAsync = ref.watch(currentUserProvider);
    final carsAsync = ref.watch(allCarsProvider);
    final userId = ref.watch(currentUserIdProvider);

    final userLoaded = userAsync.valueOrNull;
    final userEmail = userLoaded?['email'] as String?;
    final canSubmit = userId != null &&
        userId.isNotEmpty &&
        _selectedCar?.id != null &&
        _startDate != null &&
        _endDate != null &&
        !_endDate!.isBefore(_startDate!);

    return AlertDialog(
      title: const Text('New reservation'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                userAsync.when(
                  loading: () => const ListTile(
                    leading: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text('Loading user…'),
                  ),
                  error: (_, __) => InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Account',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    child: Text(
                      userId != null && userId.isNotEmpty
                          ? 'Signed in'
                          : 'Unable to load account',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  data: (_) => InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Account',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    child: Text(
                      userEmail?.isNotEmpty == true
                          ? userEmail!
                          : (userId ?? '—'),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                carsAsync.when(
                  loading: () => const ListTile(
                    leading: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text('Loading cars…'),
                  ),
                  error: (err, _) => ListTile(
                    title: Text(
                      'Could not load cars',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  data: (cars) {
                    final list = List<Car>.from(cars);
                    if (widget.initialCar != null &&
                        list.every((c) => c.id != widget.initialCar!.id)) {
                      list.insert(0, widget.initialCar!);
                    }
                    final validCars = list.where((c) => c.id != null && c.id!.isNotEmpty).toList();
                    if (validCars.isEmpty) {
                      return const ListTile(
                        title: Text('No cars available'),
                      );
                    }
                    final match = _selectedCar?.id != null
                        ? validCars.where((c) => c.id == _selectedCar!.id)
                        : <Car>[];
                    final valueInList = match.isEmpty ? null : match.first;
                    return DropdownButtonFormField<Car?>(
                      initialValue: valueInList,
                      decoration: const InputDecoration(
                        labelText: 'Car',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: [
                        const DropdownMenuItem<Car?>(
                          value: null,
                          child: Text('Select a car'),
                        ),
                        ...validCars.map((c) => DropdownMenuItem<Car?>(
                              value: c,
                              child: Text(_carLabel(c)),
                            )),
                      ],
                      onChanged: (value) => setState(() => _selectedCar = value),
                      validator: (value) {
                        if (value == null) return 'Select a car';
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Start date'),
                  subtitle: Text(
                    _startDate == null
                        ? 'Tap to select'
                        : '${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickStartDate,
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('End date'),
                  subtitle: Text(
                    _endDate == null
                        ? 'Tap to select'
                        : '${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickEndDate,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Summary',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _selectedCar != null
                            ? _carLabel(_selectedCar!)
                            : 'No car selected',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        'Duration: $_durationDays day${_durationDays == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_selectedCar?.priceRentDay != null &&
                          _startDate != null &&
                          _endDate != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Estimated total: \$${(_durationDays * _selectedCar!.priceRentDay!).toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: (_loading || !canSubmit) ? null : _save,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }
}
