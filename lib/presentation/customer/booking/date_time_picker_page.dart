import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:book_eat/l10n/app_localizations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../providers/restaurant_provider.dart';

class DateTimePickerPage extends ConsumerStatefulWidget {
  final String restaurantId;

  const DateTimePickerPage({super.key, required this.restaurantId});

  @override
  ConsumerState<DateTimePickerPage> createState() =>
      _DateTimePickerPageState();
}

class _DateTimePickerPageState extends ConsumerState<DateTimePickerPage> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  int _pax = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hoursAsync =
        ref.watch(operatingHoursProvider(widget.restaurantId));

    // Get day of week (1=Mon, 7=Sun)
    final dayOfWeek = _selectedDate.weekday;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.selectDateTime),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date section
            Text(l10n.selectDate,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),

            // Date picker strip
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 14, // Next 14 days
                itemBuilder: (context, index) {
                  final date =
                      DateTime.now().add(Duration(days: index));
                  final isSelected =
                      date.day == _selectedDate.day &&
                          date.month == _selectedDate.month &&
                          date.year == _selectedDate.year;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                        _selectedTimeSlot = null;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 64,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _dayName(date.weekday),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.onSurfaceMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.onSurface,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _monthName(date.month),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white70
                                  : AppColors.onSurfaceMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            // Number of guests
            Text(l10n.numberOfGuests,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed:
                        _pax > 1 ? () => setState(() => _pax--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 20),
                  Text(
                    '$_pax',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.guests,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.onSurfaceMuted),
                  ),
                  const SizedBox(width: 20),
                  IconButton(
                    onPressed:
                        _pax < 20 ? () => setState(() => _pax++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Time slots
            Text(l10n.selectTime,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),

            hoursAsync.when(
              data: (hours) {
                final todayHours = hours
                    .where((h) => h.dayOfWeek == dayOfWeek)
                    .toList();

                if (todayHours.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.event_busy_rounded,
                              size: 40,
                              color: AppColors.onSurfaceMuted),
                          const SizedBox(height: 12),
                          Text(
                            l10n.closed,
                            style: TextStyle(
                                color: AppColors.onSurfaceMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final slots = todayHours.first.generateTimeSlots();

                if (slots.isEmpty) {
                  return Center(
                    child: Text(l10n.noSlotsAvailable),
                  );
                }

                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: slots.map((slot) {
                    final isSelected = _selectedTimeSlot == slot;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedTimeSlot = slot);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                          ),
                        ),
                        child: Text(
                          slot,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
                color: AppColors.surfaceVariant, width: 0.5),
          ),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _selectedTimeSlot != null
                ? () {
                    context.push(
                      '/booking/table/${widget.restaurantId}',
                      extra: {
                        'date': _selectedDate
                            .toIso8601String()
                            .split('T')[0],
                        'timeSlot': _selectedTimeSlot!,
                        'pax': _pax,
                      },
                    );
                  }
                : null,
            child: Text(l10n.next),
          ),
        ),
      ),
    );
  }

  String _dayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }
}
