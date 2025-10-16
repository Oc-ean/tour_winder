import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tour_winder/utils/colors.dart';
import 'package:tour_winder/view_model/view_model.dart';

class CalendarWidget extends ConsumerWidget {
  final Function(DateTime)? onDateSelected;

  final DateTime now = DateTime.now();

  CalendarWidget({
    super.key,
    this.onDateSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        final isPortrait = screenHeight > screenWidth;

        final basePadding = screenWidth * 0.04; // 4% of screen width
        final padding = basePadding.clamp(8.0, 32.0);

        final monthYearFontSize = (screenWidth * 0.05).clamp(16.0, 28.0);
        final weekdayFontSize = (screenWidth * 0.035).clamp(12.0, 20.0);
        final dayFontSize = (screenWidth * 0.03).clamp(10.0, 18.0);

        final containerHeight = isPortrait
            ? screenHeight * 0.4 // 40% of screen height in portrait
            : screenHeight * 0.7; // 70% of screen height in landscape

        return Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(padding),
            height: containerHeight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildMonthYearHeader(monthYearFontSize),
                SizedBox(height: containerHeight * 0.02),
                const Divider(thickness: 1),
                SizedBox(height: containerHeight * 0.02),
                buildWeekdayHeader(weekdayFontSize),
                Expanded(
                  child: buildCalendarGrid(
                    dayFontSize,
                    isPortrait ? 10.0 : 20.0,
                    containerHeight,
                    selectedDate,
                    onDateSelected,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildMonthYearHeader(double fontSize) {
    return Text(
      DateFormat('MMMM, yyyy').format(now),
      style: GoogleFonts.nunito(
        fontSize: fontSize,
        color: splash,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.none,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget buildWeekdayHeader(double fontSize) {
    final weekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: weekdays
            .map((day) => Flexible(
                  child: Text(
                    day,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                      color: splash,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget buildCalendarGrid(
      double fontSize,
      double spacing,
      double containerHeight,
      DateTime selectedDate,
      Function(DateTime)? onDateSelected) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final firstWeekdayOfMonth = firstDayOfMonth.weekday;
    final startPadding = firstWeekdayOfMonth == 7 ? 0 : firstWeekdayOfMonth;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing / 2,
          ),
          itemCount: daysInMonth + startPadding,
          itemBuilder: (context, index) {
            if (index < startPadding) {
              return Container();
            }
            final dayNumber = index - startPadding + 1;
            final currentDate = DateTime(now.year, now.month, dayNumber);
            final isSelected = currentDate.isAtSameMomentAs(selectedDate);
            final isToday = dayNumber == now.day;
            return GestureDetector(
              onTap: () => onDateSelected?.call(currentDate),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: splash,
                    width: isSelected ? 2 : (isToday ? 1 : 0),
                  ),
                  color: isSelected ? splash.withOpacity(0.1) : null,
                ),
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    fontSize: fontSize,
                    color: splash,
                    decoration: TextDecoration.none,
                    fontWeight: isSelected || isToday
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
