import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class CalendarGrid extends StatelessWidget {
  final int daysInMonth;
  final int startingWeekday;
  final int totalCalendarCells;
  final DateTime selectedDate;
  final DateTime displayedMonth;
  final bool Function(DateTime) isSelected;
  final bool Function(DateTime) isToday;
  final ValueChanged<DateTime> onDateSelected;
  final int Function(DateTime day) taskCountForDay;

  const CalendarGrid({
    super.key,
    required this.daysInMonth,
    required this.startingWeekday,
    required this.totalCalendarCells,
    required this.selectedDate,
    required this.displayedMonth,
    required this.isSelected,
    required this.isToday,
    required this.onDateSelected,
    required this.taskCountForDay,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      itemCount: totalCalendarCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 4,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final dayNumber = index - startingWeekday + 1;

        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }

        final date = DateTime(
          displayedMonth.year,
          displayedMonth.month,
          dayNumber,
        );

        final selected = isSelected(date);
        final today = isToday(date);
        final count = taskCountForDay(date);

        return GestureDetector(
          onTap: () => onDateSelected(date),
          child: Container(
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: today && !selected
                  ? Border.all(color: AppColors.primary, width: 1.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected || today
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: selected ? AppColors.white : AppColors.textPrimary,
                  ),
                ),

                if (count > 0)
                  Positioned(
                    top: 1,
                    right: 5,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 15,
                        minHeight: 15,
                      ),
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
