import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../core/theme/app_colors.dart';
import 'view_models/statistics_view_model.dart';

class StatisticsView extends StatefulWidget {
  const StatisticsView({super.key});

  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<StatisticsView> {
  late final StatisticsViewModel _viewModel;

  DateTime? _draftStartDate;
  DateTime? _draftEndDate;

  @override
  void initState() {
    super.initState();
    _viewModel = StatisticsViewModel();
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _viewModel,
          builder: (context, child) {
            if (_viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_viewModel.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildPeriodSelector(),
                  const SizedBox(height: 22),
                  _buildSummaryCards(),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Tasks Completed',
                    'Track your daily achievements',
                  ),
                  const SizedBox(height: 14),
                  _buildTasksChart(),
                  const SizedBox(height: 26),
                  _buildSectionTitle(
                    'Weekly Productivity',
                    'Your productivity overview',
                  ),
                  const SizedBox(height: 14),
                  _buildProductivityChart(),
                  const SizedBox(height: 26),
                  _buildSectionTitle(
                    'Tasks by Priority',
                    'Distribution of your tasks',
                  ),
                  const SizedBox(height: 14),
                  _buildPriorityChart(),
                  const SizedBox(height: 26),
                  _buildSectionTitle(
                    'Completion Overview',
                    'Completed vs pending tasks',
                  ),
                  const SizedBox(height: 14),
                  _buildCompletionOverview(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Keep track of your study progress',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  // Period Filter
  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_list_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Filter Statistics',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonHideUnderline(
            child: DropdownButton<StatisticsPeriod>(
              value: _viewModel.selectedPeriod,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
              ),
              items: const [
                DropdownMenuItem(
                  value: StatisticsPeriod.today,
                  child: Text('This Day'),
                ),
                DropdownMenuItem(
                  value: StatisticsPeriod.week,
                  child: Text('This Week'),
                ),
                DropdownMenuItem(
                  value: StatisticsPeriod.month,
                  child: Text('This Month'),
                ),
                DropdownMenuItem(
                  value: StatisticsPeriod.custom,
                  child: Text('Custom Date'),
                ),
              ],
              onChanged: (period) {
                if (period == null) return;

                if (period == StatisticsPeriod.custom) {
                  final now = DateTime.now();

                  setState(() {
                    _draftStartDate =
                        _viewModel.customStartDate ??
                        DateTime(now.year, now.month, now.day);

                    _draftEndDate =
                        _viewModel.customEndDate ??
                        DateTime(now.year, now.month, now.day);
                  });
                }

                _viewModel.changePeriod(period);
              },
            ),
          ),

          // Custom Date Filter
          if (_viewModel.selectedPeriod == StatisticsPeriod.custom) ...[
            const Divider(height: 20),
            const SizedBox(height: 8),

            Text(
              'Choose Date Range',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _dateField(
                    title: 'FROM DATE',
                    date: _draftStartDate,
                    onTap: () => _selectDate(isStart: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dateField(
                    title: 'TO DATE',
                    date: _draftEndDate,
                    onTap: () => _selectDate(isStart: false),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              'Quick Selection',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _quickDateChip('Last 7 Days', () => _applyQuickRange(7)),
                _quickDateChip('Last 30 Days', () => _applyQuickRange(30)),
                _quickDateChip('This Month', _applyThisMonth),
                _quickDateChip('Last Month', _applyLastMonth),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: _applyCustomRange,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Apply Filter',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],

          // Applied Date Range
          if (_viewModel.selectedPeriod == StatisticsPeriod.custom &&
              _viewModel.customStartDate != null &&
              _viewModel.customEndDate != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 15,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Applied: ${_formatDate(_viewModel.customStartDate!)} - '
                    '${_formatDate(_viewModel.customEndDate!)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Date Field
  Widget _dateField({
    required String title,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    date == null ? 'Select date' : _formatDate(date),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: date == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Quick Date Selection Chip
  Widget _quickDateChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Select Start or End Date
  Future<void> _selectDate({required bool isStart}) async {
    final now = DateTime.now();

    final currentDate = isStart
        ? (_draftStartDate ?? now)
        : (_draftEndDate ?? now);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialEntryMode: DatePickerEntryMode.input,
      helpText: isStart ? 'Select Start Date' : 'Select End Date',
    );

    if (!mounted || pickedDate == null) return;

    setState(() {
      if (isStart) {
        _draftStartDate = pickedDate;
      } else {
        _draftEndDate = pickedDate;
      }
    });
  }

  // Last 7 Days / Last 30 Days
  void _applyQuickRange(int days) {
    final today = DateTime.now();
    final endDate = DateTime(today.year, today.month, today.day);
    final startDate = endDate.subtract(Duration(days: days - 1));

    setState(() {
      _draftStartDate = startDate;
      _draftEndDate = endDate;
    });
  }

  // This Month
  void _applyThisMonth() {
    final today = DateTime.now();

    setState(() {
      _draftStartDate = DateTime(today.year, today.month, 1);
      _draftEndDate = DateTime(today.year, today.month, today.day);
    });
  }

  // Last Month
  void _applyLastMonth() {
    final today = DateTime.now();

    final firstDayOfLastMonth = DateTime(today.year, today.month - 1, 1);

    final lastDayOfLastMonth = DateTime(today.year, today.month, 0);

    setState(() {
      _draftStartDate = firstDayOfLastMonth;
      _draftEndDate = lastDayOfLastMonth;
    });
  }

  // Apply Custom Date Range
  void _applyCustomRange() {
    if (_draftStartDate == null || _draftEndDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both start and end dates.'),
        ),
      );
      return;
    }

    if (_draftEndDate!.isBefore(_draftStartDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after start date.')),
      );
      return;
    }

    _viewModel.setCustomDateRange(_draftStartDate!, _draftEndDate!);
  }

  // Summary Cards
  Widget _buildSummaryCards() {
    final total = _viewModel.totalTasks;
    final completed = _viewModel.completedTasks;
    final pending = _viewModel.pendingTasks;
    final rate = _viewModel.completionRate.round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'Total Tasks',
                value: '$total',
                icon: Icons.assignment_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                title: 'Completed',
                value: '$completed',
                icon: Icons.check_circle_outline,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'Pending',
                value: '$pending',
                icon: Icons.pending_actions_outlined,
                color: const Color(0xFFE6A23C),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                title: 'Completion Rate',
                value: '$rate%',
                icon: Icons.trending_up_rounded,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  // Section Title
  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _chartContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  // Tasks Chart Values
  List<int> get _tasksChartValues {
    switch (_viewModel.selectedPeriod) {
      case StatisticsPeriod.today:
        final hourlyData = _viewModel.todayCompletionData;

        return List.generate(6, (index) {
          return hourlyData
              .skip(index * 4)
              .take(4)
              .fold<int>(0, (sum, value) => sum + value);
        });

      case StatisticsPeriod.week:
        return _viewModel.weeklyCompletionData;

      case StatisticsPeriod.month:
        return _viewModel.monthlyCompletionData;

      case StatisticsPeriod.custom:
        return _viewModel.customCompletionData;
    }
  }

  // Tasks Chart Labels
  List<String> get _tasksChartLabels {
    switch (_viewModel.selectedPeriod) {
      case StatisticsPeriod.today:
        return ['12 AM', '4 AM', '8 AM', '12 PM', '4 PM', '8 PM'];

      case StatisticsPeriod.week:
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

      case StatisticsPeriod.month:
        return List.generate(
          _viewModel.monthlyCompletionData.length,
          (index) => 'Week ${index + 1}',
        );

      case StatisticsPeriod.custom:
        return List.generate(_viewModel.customCompletionData.length, (index) {
          final date = _viewModel.periodStart.add(Duration(days: index));
          return '${date.day}/${date.month}';
        });
    }
  }

  // Tasks Completed Chart
  Widget _buildTasksChart() {
    final values = _tasksChartValues;
    final labels = _tasksChartLabels;

    final maxValue = values.isEmpty ? 0 : values.reduce(math.max);

    return _chartContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Completed Tasks',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Icon(Icons.bar_chart_rounded, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 24),
          if (values.every((value) => value == 0))
            _emptyChartMessage()
          else
            SizedBox(
              height: 175,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(values.length, (index) {
                  final barHeight = maxValue == 0
                      ? 0.0
                      : (values[index] / maxValue) * 125;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${values[index]}',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: barHeight,
                          width: 17,
                          decoration: BoxDecoration(
                            color: index == values.length - 1
                                ? AppColors.accent
                                : AppColors.primary.withValues(alpha: 0.75),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          labels[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  // Productivity Chart Labels
  List<String> get _productivityLabels {
    switch (_viewModel.selectedPeriod) {
      case StatisticsPeriod.today:
        return ['Today'];

      case StatisticsPeriod.week:
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

      case StatisticsPeriod.month:
        return List.generate(
          _viewModel.productivityData.length,
          (index) => '${index + 1}',
        );

      case StatisticsPeriod.custom:
        return List.generate(_viewModel.productivityData.length, (index) {
          final date = _viewModel.periodStart.add(Duration(days: index));
          return '${date.day}/${date.month}';
        });
    }
  }

  // Weekly Productivity Chart
  Widget _buildProductivityChart() {
    final values = _viewModel.productivityData;
    final labels = _productivityLabels;

    return _chartContainer(
      child: Column(
        children: List.generate(values.length, (index) {
          final value = values[index].clamp(0.0, 100.0);

          return Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(
              children: [
                SizedBox(
                  width: 55,
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: value / 100,
                      minHeight: 9,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 35,
                  child: Text(
                    '${value.round()}%',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // Tasks by Priority Chart
  Widget _buildPriorityChart() {
    final priorityData = _viewModel.priorityData;

    final values = [
      priorityData['High'] ?? 0,
      priorityData['Medium'] ?? 0,
      priorityData['Low'] ?? 0,
    ];

    final total = values.fold<int>(0, (sum, value) => sum + value);

    const colors = [Color(0xFFE57373), Color(0xFFF5B942), Color(0xFF43B581)];

    const labels = ['High', 'Medium', 'Low'];

    return _chartContainer(
      child: Column(
        children: [
          SizedBox(
            height: 175,
            child: Center(
              child: SizedBox(
                height: 155,
                width: 155,
                child: CustomPaint(
                  painter: _DonutChartPainter(values: values, colors: colors),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Total Tasks',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(3, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      color: colors[index],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      '${labels[index]} Priority',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '${values[index]} tasks',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Completion Overview
  Widget _buildCompletionOverview() {
    final completed = _viewModel.completedTasks;
    final pending = _viewModel.pendingTasks;
    final total = _viewModel.totalTasks;

    final completedRatio = total == 0 ? 0.0 : completed / total;
    final pendingRatio = total == 0 ? 0.0 : pending / total;

    return _chartContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Task Status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '$total Tasks',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: total == 0
                ? Container(height: 13, color: AppColors.border)
                : Row(
                    children: [
                      Expanded(
                        flex: completed,
                        child: Container(height: 13, color: AppColors.accent),
                      ),
                      Expanded(
                        flex: pending,
                        child: Container(
                          height: 13,
                          color: const Color(0xFFE6A23C),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          _statusLegend(
            'Completed',
            completed,
            '${(completedRatio * 100).round()}%',
            AppColors.accent,
          ),
          const SizedBox(height: 12),
          _statusLegend(
            'Pending',
            pending,
            '${(pendingRatio * 100).round()}%',
            const Color(0xFFE6A23C),
          ),
        ],
      ),
    );
  }

  Widget _statusLegend(
    String title,
    int count,
    String percentage,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        Text(
          '$count tasks',
          style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
        ),
        const SizedBox(width: 15),
        Text(
          percentage,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _emptyChartMessage() {
    return SizedBox(
      height: 130,
      child: Center(
        child: Text(
          'No completed tasks in this period yet.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// Donut Chart Painter
class _DonutChartPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  _DonutChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (sum, value) => sum + value);

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    if (total == 0) {
      paint.color = AppColors.border;
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint);
      return;
    }

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;

      final sweepAngle = (values[i] / total) * 2 * math.pi;

      paint.color = colors[i];

      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return !listEquals(oldDelegate.values, values) ||
        !listEquals(oldDelegate.colors, colors);
  }
}
