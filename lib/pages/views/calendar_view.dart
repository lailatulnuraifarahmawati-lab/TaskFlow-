import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/tudoo_ui.dart';
import '../task_detail_page.dart';

/// 07 — Calendar: Agenda dan Deadline + Integrasi REST API Hari Libur.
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
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);
          final isWide = width >= 768;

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
              const SizedBox(height: AppSpacing.s12),
              _HolidayApiCard(
                month: _focusedMonth,
                holidays: monthHolidays,
                notes: widget.notes,
              ),
            ],
          );

          if (isWide) {
            return ListView(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: calendarCard),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(flex: 5, child: agendaPanel),
                  ],
                ),
              ],
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
            children: [
              calendarCard,
              const SizedBox(height: AppSpacing.s16),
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
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = (focusedMonth.weekday - 1) % 7;
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final today = DateTime.now();

    return TudooCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => onChangeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${_monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: () => onChangeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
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
          const SizedBox(height: AppSpacing.s8),
          ...List.generate(rows, (row) {
            return Row(
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final dayNum = cellIndex - leadingEmpty + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const Expanded(child: SizedBox(height: 44));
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
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    onTap: () => onSelectDate(cellDate),
                    child: Container(
                      height: 44,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryPurple
                            : (isToday
                                ? AppTheme.softLavender
                                : Colors.transparent),
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        border: hasHoliday && !isSelected
                            ? Border.all(
                                color: AppTheme.danger,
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
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppTheme.white
                                  : (hasHoliday || col == 6
                                      ? AppTheme.dangerInk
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
                                          ? AppTheme.white
                                          : AppTheme.primaryPurple,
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
                                          ? AppTheme.xpGold
                                          : AppTheme.dangerInk,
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
          const SizedBox(height: AppSpacing.s12),
          const Wrap(
            spacing: AppSpacing.s16,
            children: [
              _LegendDot(color: AppTheme.primaryPurple, label: 'Deadline Tugas'),
              _LegendDot(color: AppTheme.dangerInk, label: 'Hari Libur'),
            ],
          ),
        ],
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
          color: isWeekend ? AppTheme.dangerInk : null,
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
        const SizedBox(width: AppSpacing.s4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _SelectedDayAgendaCard extends StatelessWidget {
  final DateTime selectedDate;
  final List<GroupTaskItem> tasks;
  final List<HolidayItem> holidays;

  const _SelectedDayAgendaCard({
    required this.selectedDate,
    required this.tasks,
    required this.holidays,
  });

  @override
  Widget build(BuildContext context) {
    return TudooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Agenda · ${NotesController.formatShortDate(selectedDate)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          for (final h in holidays)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.s8),
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                color: AppTheme.danger.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    size: 18,
                    color: AppTheme.dangerInk,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      'Libur Nasional: ${h.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.dangerInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (tasks.isEmpty)
            Text(
              'Tidak ada deadline tugas pada tanggal ini.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            ...tasks.map(
              (t) => ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Get.to(() => TaskDetailPage(taskId: t.id)),
                leading: Icon(
                  t.selesai
                      ? Icons.check_circle_rounded
                      : Icons.schedule_rounded,
                  color: t.selesai
                      ? AppTheme.successInk
                      : AppTheme.primaryPurple,
                ),
                title: Text(
                  t.judul,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text('${t.penanggungJawab} · ${t.status.label}'),
              ),
            ),
        ],
      ),
    );
  }
}

class _HolidayApiCard extends StatelessWidget {
  final DateTime month;
  final List<HolidayItem> holidays;
  final NotesController notes;

  const _HolidayApiCard({
    required this.month,
    required this.holidays,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    return TudooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.public_rounded, color: AppTheme.primaryPurple),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  'Hari Libur Nasional',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang hari libur',
                onPressed: notes.isLoadingHolidays.value
                    ? null
                    : () => notes.loadHolidays(month.year),
                icon: notes.isLoadingHolidays.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          if (holidays.isEmpty)
            const Text('Tidak ada hari libur nasional pada bulan ini.')
          else
            ...holidays.map(
              (h) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                child: Row(
                  children: [
                    TudooBadge.danger('${h.date.day}/${h.date.month}'),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(child: Text(h.name)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
