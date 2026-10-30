import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Shared quantity stepper (− qty +) used by every ticket-type row so the
/// increment/decrement logic lives in a single place with callbacks.
class TicketQuantityStepper extends StatelessWidget {
  const TicketQuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.maxQuantity,
  });

  final int quantity;

  /// Upper bound for a single ticket type (`null` = unlimited).
  final int? maxQuantity;

  /// Called only when the corresponding button is enabled.
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  bool get _canDecrement => quantity > 0;

  bool get _canIncrement =>
      maxQuantity == null || quantity < maxQuantity!;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepBox(
          icon: Icons.remove,
          isFilled: false,
          onPressed: _canDecrement ? onDecrement : null,
        ),
        SizedBox(
          width: 26,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textMain,
            ),
          ),
        ),
        _StepBox(
          icon: Icons.add,
          isFilled: true,
          onPressed: _canIncrement ? onIncrement : null,
        ),
      ],
    );
  }
}

/// Small square button used on both ends of [TicketQuantityStepper].
class _StepBox extends StatelessWidget {
  const _StepBox({
    required this.icon,
    required this.isFilled,
    required this.onPressed,
  });

  final IconData icon;
  final bool isFilled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Material(
        color: isFilled ? AppColors.primary : AppColors.inputFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: isFilled
              ? BorderSide.none
              : BorderSide(
                  color: onPressed == null
                      ? Colors.transparent
                      : AppColors.textSecondary,
                  width: 1,
                ),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(6),
          child: Icon(
            icon,
            size: 15,
            color: isFilled
                ? Colors.white
                : onPressed == null
                    ? AppColors.iconMuted
                    : AppColors.textMain,
          ),
        ),
      ),
    );
  }
}
