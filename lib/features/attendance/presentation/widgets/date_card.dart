import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sajilni/core/theme/app_colors.dart';
import 'package:sajilni/core/utils/responsive.dart';
import 'package:sajilni/core/widgets/glass_card.dart';

class DateCard extends StatefulWidget {
  const DateCard({
    super.key,
    this.initialDate,
    this.onDateChanged,
  });

  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateChanged;

  @override
  State<DateCard> createState() => _DateCardState();
}

class _DateCardState extends State<DateCard> {
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime.now();
  }

  @override
  void didUpdateWidget(covariant DateCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null &&
        widget.initialDate != oldWidget.initialDate &&
        widget.initialDate != selectedDate) {
      selectedDate = widget.initialDate!;
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('ar'),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
      widget.onDateChanged?.call(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = Responsive.isCompact(context);
    final formattedDate = DateFormat('d MMMM yyyy', 'ar').format(selectedDate);
    final dayName = DateFormat('EEEE', 'ar').format(selectedDate);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _pickDate,
      child: GlassCard(
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'التاريخ المختار',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.expand_more, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    spacing: 6,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formattedDate,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: compact ? 17 : 20,
                          ),
                        ),
                      ),
                      Text(
                        dayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: compact ? 14 : 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_month, color: AppColors.primaryLight),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
