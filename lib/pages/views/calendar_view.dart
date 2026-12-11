import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../task_detail_page.dart';

/// Kalender & Deadline + Integrasi REST API Hari Libur Nasional (Modul F).
class CalendarView extends StatefulWidget {
  final NotesController notes;

  const CalendarView({super.key, required this.notes});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) {
    final next = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    final yearChanged = next.year != _focusedMonth.year;
    setState(() {
      _focusedMonth = next;
    });
    if (yearChanged) {
      widget.notes.loadHolidays(next.year);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedTasks = widget.notes.tasksForDate(_selectedDate);
      final selectedHolidays = widget.notes.holidaysForDate(_selectedDate);
      final monthHolidays = widget.notes.holidays
          .where(
            (h) =>
                h.date.year == _focusedMonth.year &&
                h.date.month == _focusedMonth.month,
          )
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      return LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;

          final calendarCard = _CalendarGridCard(
            focusedMonth: _focusedMonth,
            selectedDate: _selectedDate,
            notes: widget.notes,
            onChangeMonth: _changeMonth,
            onSelectDate: (date) => setState(() => _selectedDate = date),
          );

          final agendaPanel = Column(
            children: [
              _SelectedDayAgendaCard(
                selectedDate: _selectedDate,
                tasks: selectedTasks,
                holidays: selectedHolidays,
              ),
              const SizedBox(height: 12),
              _HolidayApiCard(
                month: _focusedMonth,
                holidays: monthHolidays,
                notes: widget.notes,
              ),
            ],
          );

          if (isWide) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: calendarCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: agendaPanel),
                  ],
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
            children: [
              calendarCard,
              const SizedBox(height: 14),
              agendaPanel,
            ],
          );
        },
      );
    });
  }
}

class _CalendarGridCard extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final NotesController notes;
  final ValueChanged<int> onChangeMonth;
  final ValueChanged<DateTime> onSelectDate;

  const _CalendarGridCard({
    required this.focusedMonth,
    required this.selectedDate,
    required this.notes,
    required this.onChangeMonth,
    required this.onSelectDate,
  });

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = (focusedMonth.weekday - 1) % 7; // Senin = 0
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final today = DateTime.now();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => onChangeMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '${_monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => onChangeMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                _WeekdayLabel('Sen'),
                _WeekdayLabel('Sel'),
                _WeekdayLabel('Rab'),
                _WeekdayLabel('Kam'),
                _WeekdayLabel('Jum'),
                _WeekdayLabel('Sab'),
                _WeekdayLabel('Min', isWeekend: true),
              ],
            ),
            const SizedBox(height: 6),
            ...List.generate(rows, (row) {
              return Row(
                children: List.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNum = cellIndex - leadingEmpty + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 46));
                  }

                  final cellDate =
                      DateTime(focusedMonth.year, focusedMonth.month, dayNum);
                  final isSelected = cellDate.year == selectedDate.year &&
                      cellDate.month == selectedDate.month &&
                      cellDate.day == selectedDate.day;
                  final isToday = cellDate.year == today.year &&
                      cellDate.month == today.month &&
                      cellDate.day == today.day;

                  final hasTasks = notes.tasksForDate(cellDate).isNotEmpty;
                  final hasHoliday = notes.holidaysForDate(cellDate).isNotEmpty;

                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onSelectDate(cellDate),
                      child: Container(
                        height: 46,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.primary
                              : (isToday
                                  ? colorScheme.primaryContainer
                                  : Colors.transparent),
                          borderRadius: BorderRadius.circular(10),
                          border: hasHoliday && !isSelected
                              ? Border.all(
                                  color: AppTheme.danger.withValues(alpha: 0.45),
                                )
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontWeight: isSelected || isToday
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : (hasHoliday || col == 6
                                        ? AppTheme.danger
                                        : null),
                              ),
                            ),
                            if (hasTasks || hasHoliday) ...[
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (hasTasks)
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                            : AppTheme.knitBrown,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  if (hasTasks && hasHoliday)
                                    const SizedBox(width: 3),
                                  if (hasHoliday)
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.amberAccent
                                            : AppTheme.danger,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            }),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              children: const [
                _LegendDot(color: AppTheme.knitBrown, label: 'Deadline Tugas'),
                _LegendDot(color: AppTheme.danger, label: 'Hari Libur'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String text;
  final bool isWeekend;

  const _WeekdayLabel(this.text, {this.isWeekend = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isWeekend ? AppTheme.danger : null,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11.5)),
      ],
    );
  }
}

class _SelectedDayAgendaCard extends StatelessWidget {
  final DateTime selectedDate;
  final List<GroupTaskItem> tasks;
  final List<dynamic> holidays;

  const _SelectedDayAgendaCard({
    required this.selectedDate,
    required this.tasks,
    required this.holidays,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Jadwal · ${NotesController.formatShortDate(selectedDate)}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            for (final h in holidays)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.danger.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      size: 18,
                      color: AppTheme.danger,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Libur Nasional: ${h.name}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (tasks.isEmpty)
              Text(
                'Tidak ada deadline tugas pada tanggal ini.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              )
            else
              ...tasks.map(
                (t) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  onTap: () => Get.to(() => TaskDetailPage(taskId: t.id)),
                  leading: Icon(
                    t.selesai
                        ? Icons.check_circle_rounded
                        : Icons.assignment_late_outlined,
                    color: t.selesai ? AppTheme.success : AppTheme.knitBrown,
                  ),
                  title: Text(
                    t.judul,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${t.penanggungJawab} · ${t.status.label}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HolidayApiCard extends StatelessWidget {
  final DateTime month;
  final List<dynamic> holidays;
  final NotesController notes;

  const _HolidayApiCard({
    required this.month,
    required this.holidays,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public_rounded, color: colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hari Libur (REST API)',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Muat ulang dari REST API',
                  onPressed: notes.isLoadingHolidays.value
                      ? null
                      : () => notes.loadHolidays(month.year),
                  icon: notes.isLoadingHolidays.value
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded, size: 20),
                ),
              ],
            ),
            Text(
              'Sumber: ${notes.holidaySourceLabel.value}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: notes.holidayFromApi.value
                        ? AppTheme.success
                        : colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 10),
            if (holidays.isEmpty)
              const Text('Tidak ada hari libur nasional pada bulan ini.')
            else
              ...holidays.map(
                (h) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.danger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${h.date.day}/${h.date.month}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.danger,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(h.name)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
