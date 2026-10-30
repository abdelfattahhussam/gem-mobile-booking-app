import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Opens the Figma time-selection popup and returns the id of the chosen
/// time option, or `null` when dismissed.
Future<String?> showBookingTimePopup(
  BuildContext context, {
  required List<({String id, String title})> options,
  String? selectedId,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: const Color(0x26000000),
    builder: (context) {
      return Stack(
        children: [
          // Soft blur behind the popup, matching the calendar reference.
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
            child: BookingTimePopup(
              options: options,
              selectedId: selectedId,
            ),
          ),
        ],
      );
    },
  );
}

/// GEM time-selection popup (343x296): glass card with a vertical list of
/// 40px rounded time rows separated by 16px — orange filled when selected,
/// orange outlined when not. Options come only from the caller (catalog
/// slots); nothing is hard-coded.
class BookingTimePopup extends StatelessWidget {
  const BookingTimePopup({
    super.key,
    required this.options,
    this.selectedId,
  });

  final List<({String id, String title})> options;
  final String? selectedId;

  /// Rows that fit the 296px design height before scrolling kicks in:
  /// padding 16x2 + 5 rows of 40 + 4 gaps of 16 = 296.
  static const int _maxVisibleRows = 5;

  @override
  Widget build(BuildContext context) {
    final body = options.length <= _maxVisibleRows
        ? Column(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                _TimeOption(
                  id: options[i].id,
                  title: options[i].title,
                  isSelected: options[i].id == selectedId,
                ),
              ],
            ],
          )
        : ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: options.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final option = options[index];
              return _TimeOption(
                id: option.id,
                title: option.title,
                isSelected: option.id == selectedId,
              );
            },
          );

    return Material(
      color: const Color(0x80FFFFFF), // white 50%
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      shadowColor: const Color(0x1F000000),
      child: SizedBox(
        width: 343,
        height: 296,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: body,
        ),
      ),
    );
  }
}

/// Single time row: 311x40 behind the 16px padding, Cairo 600/16 centered.
class _TimeOption extends StatelessWidget {
  const _TimeOption({
    required this.id,
    required this.title,
    required this.isSelected,
  });

  final String id;
  final String title;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Material(
        color: isSelected ? AppColors.primary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isSelected
              ? BorderSide.none
              : const BorderSide(color: AppColors.primary),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).pop(id),
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTextStyles.cairoFontFamily,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 1.0,
                color: isSelected ? AppColors.onPrimary : AppColors.textMain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
