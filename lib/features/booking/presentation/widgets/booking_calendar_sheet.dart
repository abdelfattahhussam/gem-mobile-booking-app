import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Opens the GEM date-picker dialog and returns the selected raw slot-date
/// key (same format as `VisitSlot.date`), or `null` when dismissed.
///
/// [availableDateKeys] are the raw catalog slot dates (e.g. "2025-12-30"):
/// only those days are selectable; past days and days without a slot are
/// disabled. Nothing about months, day numbers or times is hard-coded.
///
/// With [birthMode] the same visual calendar selects a date of birth
/// instead: every day from 1900-01-01 up to today is selectable and month
/// navigation is bounded to that range (used by sign-up and Personal Info;
/// no separate picker widget exists for it).
Future<String?> showBookingCalendarDialog(
  BuildContext context, {
  required Set<String> availableDateKeys,
  String? selectedDateKey,
  bool birthMode = false,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: const Color(0x26000000),
    builder: (context) {
      return Stack(
        children: [
          // Soft blur behind the calendar, per the Figma reference.
          Positioned.fill(
            child: IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          Center(
            child: BookingCalendarSheet(
              availableDateKeys: availableDateKeys,
              selectedDateKey: selectedDateKey,
              birthMode: birthMode,
            ),
          ),
        ],
      );
    },
  );
}

/// Extension local to this file: month anchoring stays inside the allowed
/// range in birth mode (1900..today), no-op in booking mode.
extension _MonthClamp on DateTime {
  DateTime clampDate(DateTime min, DateTime max) {
    if (isBefore(min)) return min;
    if (isAfter(max)) return max;
    return this;
  }
}

/// GEM admission date-picker: 343x318 glass card with an orange month
/// navigation header and a generated day grid. The very same shell also
/// serves as the date-of-birth picker in [birthMode].
class BookingCalendarSheet extends StatefulWidget {
  const BookingCalendarSheet({
    super.key,
    this.availableDateKeys = const <String>{},
    this.selectedDateKey,
    this.birthMode = false,
  });

  final Set<String> availableDateKeys;
  final String? selectedDateKey;

  /// True for date-of-birth selection: any day from 1900-01-01 up to
  /// today is selectable; month navigation is bounded to that range.
  final bool birthMode;

  @override
  State<BookingCalendarSheet> createState() => _BookingCalendarSheetState();
}

class _BookingCalendarSheetState extends State<BookingCalendarSheet> {
  late DateTime _displayedMonth;

  /// Today's date with the time part stripped.
  late final DateTime _today;

  /// (year, month, day) tuples for future slot days from the catalog.
  /// Empty in [BookingCalendarSheet.birthMode].
  late final Set<(int, int, int)> _availableDays;

  /// (year, month) pairs from [_availableDays] used for month navigation.
  late final Set<(int, int)> _availableMonths;

  static final DateTime _earliest = DateTime(1900);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();    _today = DateTime(now.year, now.month, now.day);
    _availableDays = <(int, int, int)>{
      for (final key in widget.availableDateKeys)
        if (DateTime.tryParse(key) case final DateTime parsed?)
          if (!DateTime(parsed.year, parsed.month, parsed.day).isBefore(_today))
            (parsed.year, parsed.month, parsed.day),
    };
    _availableMonths = <(int, int)>{
      for (final (y, m, _) in _availableDays) (y, m),
    };
    final selected = widget.selectedDateKey != null
        ? DateTime.tryParse(widget.selectedDateKey!)
        : null;
    final anchor =
        selected ?? (_firstAvailableDate() ?? _today);
    _displayedMonth = widget.birthMode
        ? DateTime(anchor.year, anchor.month).clampDate(_earliest, _today)
        : DateTime(anchor.year, anchor.month);
  }

  DateTime? _firstAvailableDate() {
    DateTime? earliest;
    for (final (y, m, d) in _availableDays) {
      final date = DateTime(y, m, d);
      if (earliest == null || date.isBefore(earliest)) {
        earliest = date;
      }
    }
    return earliest;
  }

  bool _hasAvailableInMonth(DateTime month) =>
      _availableMonths.contains((month.year, month.month));

  bool get _canGoPrev {
    if (widget.birthMode) {
      return _displayedMonth.isAfter(DateTime(_earliest.year, _earliest.month));
    }
    return _hasAvailableInMonth(
      DateTime(_displayedMonth.year, _displayedMonth.month - 1),
    );
  }

  bool get _canGoNext {
    if (widget.birthMode) {
      return _displayedMonth.isBefore(
        DateTime(_today.year, _today.month),
      );
    }
    return _hasAvailableInMonth(
      DateTime(_displayedMonth.year, _displayedMonth.month + 1),
    );
  }

  /// Whether a day may be selected in the current mode. In birth mode any
  /// day from 1900 up to today works; in booking mode only future days
  /// covered by a catalog slot are enabled.
  bool _isDaySelectable(DateTime date) {
    if (widget.birthMode) {
      final day = DateTime(date.year, date.month, date.day);
      return !day.isBefore(_earliest) && !day.isAfter(_today);
    }
    if (date.isBefore(_today)) {
      return false;
    }
    return _availableDays.contains((date.year, date.month, date.day));
  }

  void _go(int direction) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + direction,
      );
    });
  }

  /// Localized "December, 2025" with an English fallback (intl symbols for
  /// the active locale may be unavailable).
  String _formatMonthTitle() {
    final locale = Localizations.localeOf(context).toString();
    try {
      return DateFormat('MMMM, yyyy', locale).format(_displayedMonth);
    } catch (_) {
      return DateFormat('MMMM, yyyy', 'en').format(_displayedMonth);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xCCFFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFF1F1F1)),
      ),
      elevation: 6,
      shadowColor: const Color(0x33000000),
      child: SizedBox(
        width: 343,
        height: 318,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              _MonthHeader(
                title: _formatMonthTitle(),
                canGoPrev: _canGoPrev,
                canGoNext: _canGoNext,
                onPrev: () => _go(-1),
                onNext: () => _go(1),
              ),
              const SizedBox(height: 4),
              const _WeekdayHeader(),
              const Spacer(),
              _DayGrid(
                cells: _buildMonthCells(),
                isSelectableDate: _isDaySelectable,
                selectedDateKey: widget.selectedDateKey,
                onSelect: (key) => Navigator.of(context).pop(key),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Real month matrix: leading previous-month days, this month's days, and
  /// trailing fill so every row holds exactly seven cells.
  List<_CalendarCell> _buildMonthCells() {
    final month = _displayedMonth;
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final cells = <_CalendarCell>[];

    // Offset for a Sunday-first grid (Dart weekday: Mon=1..Sun=7).
    final leading = firstOfMonth.weekday % 7;
    final previousMonth = DateTime(month.year, month.month, 0);
    for (var i = 0; i < leading; i++) {
      final day = previousMonth.day - leading + 1 + i;
      cells.add(_CalendarCell(
        DateTime(previousMonth.year, previousMonth.month, day),
        isOutside: true,
      ));
    }
    for (var day = 1; day <= daysInMonth; day++) {
      cells.add(_CalendarCell(
        DateTime(month.year, month.month, day),
        isOutside: false,
      ));
    }
    while (cells.length % 7 != 0) {
      final nextDayIndex = cells.length - leading - daysInMonth + 1;
      cells.add(_CalendarCell(
        DateTime(month.year, month.month + 1, nextDayIndex),
        isOutside: true,
      ));
    }
    return cells;
  }
}

// ---------------------------------------------------------------------
// Internal building blocks
// ---------------------------------------------------------------------

/// One calendar grid cell descriptor.
@immutable
class _CalendarCell {
  const _CalendarCell(this.date, {required this.isOutside});

  final DateTime date;

  /// Whether the day belongs to the displayed month (leading/trailing pad
  /// days come from adjacent months and are never interactive).
  final bool isOutside;
}

/// Header row: orange chevron circles with the centered month title.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.title,
    required this.canGoPrev,
    required this.canGoNext,
    required this.onPrev,
    required this.onNext,
  });

  final String title;
  final bool canGoPrev;
  final bool canGoNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ChevronCircle(
          icon: Icons.chevron_left,
          onPressed: canGoPrev ? onPrev : null,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.fieldLabel.copyWith(fontSize: 16),
          ),
        ),
        _ChevronCircle(
          icon: Icons.chevron_right,
          onPressed: canGoNext ? onNext : null,
        ),
      ],
    );
  }
}

/// Round chevron button used on both ends of the month header.
class _ChevronCircle extends StatelessWidget {
  const _ChevronCircle({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFFF1F1F1)),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null ? AppColors.iconMuted : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// Sunday-first weekday captions row, localized through intl with an
/// English fallback.
class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  String _weekdayLabel(BuildContext context, int offsetFromSunday) {
    final locale = Localizations.localeOf(context).toString();
    // A fixed Sunday (January 7th, 2024) anchors every header position.
    final day = DateTime(2024, 1, 7).add(Duration(days: offsetFromSunday));
    try {
      return DateFormat('E', locale).format(day);
    } catch (_) {
      return DateFormat('E', 'en').format(day);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Text(
                _weekdayLabel(context, i),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTextStyles.cairoFontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Generated day grid: equal-width cells via `Row + Expanded` rows, laid
/// out in a Column, so no day counts or dates are hard-coded.
class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.cells,
    required this.isSelectableDate,
    required this.selectedDateKey,
    required this.onSelect,
  });

  final List<_CalendarCell> cells;

  /// Mode-agnostic day selection rule provided by the sheet (booking slots
  /// or date-of-birth range).
  final bool Function(DateTime date) isSelectableDate;
  final String? selectedDateKey;
  final ValueChanged<String> onSelect;

  bool _matchesSelected(DateTime date) {
    final parsed = selectedDateKey == null
        ? null
        : DateTime.tryParse(selectedDateKey!);
    if (parsed == null) return false;
    return parsed.year == date.year &&
        parsed.month == date.month &&
        parsed.day == date.day;
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var i = 0; i + 7 <= cells.length; i += 7)
          Row(
            children: [
              for (final cell in cells.sublist(i, i + 7))
                Expanded(
                  child: _DayCell(
                    cell: cell,
                    isSelected: _matchesSelected(cell.date),
                    isToday: cell.date == today,
                    isSelectable: !cell.isOutside &&
                        isSelectableDate(cell.date),
                    onTap: cell.isOutside || !isSelectableDate(cell.date)
                        ? null
                        : () => onSelect(_dateKey(cell.date)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Single day: orange filled square (radius 8) for the selected day, an
/// orange outline for today, muted text for disabled/outside days.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.cell,
    required this.isSelected,
    required this.isToday,
    required this.isSelectable,
    required this.onTap,
  });

  final _CalendarCell cell;
  final bool isSelected;
  final bool isToday;
  final bool isSelectable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: 34,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: !isSelected && isToday
            ? Border.all(color: AppColors.primary, width: 1.4)
            : null,
      ),
      child: Text(
        '${cell.date.day}',
        style: TextStyle(
          fontFamily: AppTextStyles.cairoFontFamily,
          fontSize: 13,
          fontWeight: isSelected || isToday
              ? FontWeight.w700
              : FontWeight.w500,
          color: _textColor(),
        ),
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        child: content,
      );
    }
    return Center(child: content);
  }

  Color _textColor() {
    if (isSelected) {
      return Colors.white;
    }
    if (isToday) {
      return AppColors.primary;
    }
    if (cell.isOutside || !isSelectable) {
      return AppColors.iconMuted;
    }
    return AppColors.textMain;
  }
}
