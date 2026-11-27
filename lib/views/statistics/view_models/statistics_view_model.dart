import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../tasks/models/task_model.dart';
import '../../tasks/services/task_service.dart';

enum StatisticsPeriod { today, week, month, custom }

class StatisticsViewModel extends ChangeNotifier {
  final TaskService _taskService;
  final FirebaseAuth _auth;

  StatisticsViewModel({TaskService? taskService, FirebaseAuth? auth})
    : _taskService = taskService ?? TaskService(),
      _auth = auth ?? FirebaseAuth.instance;

  StreamSubscription<List<TaskModel>>? _tasksSubscription;

  List<TaskModel> _tasks = [];

  StatisticsPeriod _selectedPeriod = StatisticsPeriod.today;

  DateTime? _customStartDate;
  DateTime? _customEndDate;

  bool _isLoading = true;
  String? _errorMessage;

  List<TaskModel> get tasks => _tasks;

  StatisticsPeriod get selectedPeriod => _selectedPeriod;

  DateTime? get customStartDate => _customStartDate;

  DateTime? get customEndDate => _customEndDate;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Initialize and listen to Firestore tasks
  void initialize() {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      _isLoading = false;
      _errorMessage = 'Please log in to view statistics.';
      notifyListeners();
      return;
    }

    _tasksSubscription = _taskService
        .watchTasks(userId)
        .listen(
          (tasks) {
            _tasks = tasks;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (error) {
            _isLoading = false;
            _errorMessage = 'Unable to load statistics.';
            notifyListeners();
          },
        );
  }

  // Change Statistics Period
  void changePeriod(StatisticsPeriod period) {
    if (_selectedPeriod == period) return;

    _selectedPeriod = period;
    notifyListeners();
  }

  // Apply Custom Date Range
  void setCustomDateRange(DateTime start, DateTime end) {
    _customStartDate = DateTime(start.year, start.month, start.day);

    _customEndDate = DateTime(end.year, end.month, end.day);

    _selectedPeriod = StatisticsPeriod.custom;

    notifyListeners();
  }

  // Normalize Date
  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get Period Start
  DateTime get periodStart {
    final now = DateTime.now();

    switch (_selectedPeriod) {
      case StatisticsPeriod.today:
        return _dateOnly(now);

      case StatisticsPeriod.week:
        final today = _dateOnly(now);
        return today.subtract(Duration(days: today.weekday - 1));

      case StatisticsPeriod.month:
        return DateTime(now.year, now.month, 1);

      case StatisticsPeriod.custom:
        return _customStartDate ?? _dateOnly(now);
    }
  }

  // Get Period End (Exclusive)
  DateTime get periodEnd {
    switch (_selectedPeriod) {
      case StatisticsPeriod.today:
        return periodStart.add(const Duration(days: 1));

      case StatisticsPeriod.week:
        return periodStart.add(const Duration(days: 7));

      case StatisticsPeriod.month:
        return DateTime(periodStart.year, periodStart.month + 1, 1);

      case StatisticsPeriod.custom:
        final end = _customEndDate ?? periodStart;
        return DateTime(end.year, end.month, end.day + 1);
    }
  }

  // Check if Date is Within Selected Period
  bool _isWithinPeriod(DateTime date) {
    return !date.isBefore(periodStart) && date.isBefore(periodEnd);
  }

  // Tasks Within Selected Period
  List<TaskModel> get periodTasks {
    return _tasks.where((task) => _isWithinPeriod(task.dueDate)).toList();
  }

  int get totalTasks => periodTasks.length;

  int get completedTasks {
    return periodTasks.where((task) => task.isCompleted).length;
  }

  int get pendingTasks => totalTasks - completedTasks;

  double get completionRate {
    if (totalTasks == 0) return 0;

    return completedTasks / totalTasks * 100;
  }

  // Completed Tasks Based on Completion Date
  List<TaskModel> get completedInPeriod {
    return _tasks.where((task) {
      final completedAt = task.completedAt;

      return task.isCompleted &&
          completedAt != null &&
          _isWithinPeriod(completedAt);
    }).toList();
  }

  // Daily Completion by Hour
  List<int> get todayCompletionData {
    final counts = List<int>.filled(24, 0);

    for (final task in completedInPeriod) {
      counts[task.completedAt!.hour]++;
    }

    return counts;
  }

  // Weekly Completion
  List<int> get weeklyCompletionData {
    final counts = List<int>.filled(7, 0);

    for (final task in completedInPeriod) {
      final dayIndex = task.completedAt!.weekday - 1;

      if (dayIndex >= 0 && dayIndex < counts.length) {
        counts[dayIndex]++;
      }
    }

    return counts;
  }

  // Monthly Completion
  List<int> get monthlyCompletionData {
    final daysInMonth = DateTime(
      periodStart.year,
      periodStart.month + 1,
      0,
    ).day;

    final numberOfWeeks = ((daysInMonth - 1) ~/ 7) + 1;

    final counts = List<int>.filled(numberOfWeeks, 0);

    for (final task in completedInPeriod) {
      final weekIndex = (task.completedAt!.day - 1) ~/ 7;

      if (weekIndex >= 0 && weekIndex < counts.length) {
        counts[weekIndex]++;
      }
    }

    return counts;
  }

  // Custom Date Completion
  List<int> get customCompletionData {
    final start = periodStart;
    final end = periodEnd;

    final numberOfDays = end.difference(start).inDays;

    final counts = List<int>.filled(numberOfDays, 0);

    for (final task in completedInPeriod) {
      final completedDate = _dateOnly(task.completedAt!);
      final dayIndex = completedDate.difference(start).inDays;

      if (dayIndex >= 0 && dayIndex < counts.length) {
        counts[dayIndex]++;
      }
    }

    return counts;
  }

  // Completion Chart Data
  List<int> get completionChartData {
    switch (_selectedPeriod) {
      case StatisticsPeriod.today:
        return todayCompletionData;

      case StatisticsPeriod.week:
        return weeklyCompletionData;

      case StatisticsPeriod.month:
        return monthlyCompletionData;

      case StatisticsPeriod.custom:
        return customCompletionData;
    }
  }

  // Tasks by Priority
  Map<String, int> get priorityData {
    return {
      'High': periodTasks
          .where((task) => task.priority.toLowerCase() == 'high')
          .length,
      'Medium': periodTasks
          .where((task) => task.priority.toLowerCase() == 'medium')
          .length,
      'Low': periodTasks
          .where((task) => task.priority.toLowerCase() == 'low')
          .length,
    };
  }

  // Weekly Productivity
  List<double> get weeklyProductivityData {
    final result = List<double>.filled(7, 0);

    for (int i = 0; i < 7; i++) {
      final dayStart = periodStart.add(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));

      final dayTasks = _tasks.where((task) {
        return !task.dueDate.isBefore(dayStart) &&
            task.dueDate.isBefore(dayEnd);
      }).toList();

      if (dayTasks.isEmpty) continue;

      final completed = dayTasks.where((task) => task.isCompleted).length;

      result[i] = completed / dayTasks.length * 100;
    }

    return result;
  }

  // Productivity Data
  List<double> get productivityData {
    if (_selectedPeriod == StatisticsPeriod.week) {
      return weeklyProductivityData;
    }

    if (_selectedPeriod == StatisticsPeriod.today) {
      return [completionRate];
    }

    final start = periodStart;
    final end = periodEnd;

    final numberOfDays = end.difference(start).inDays;

    final result = <double>[];

    for (int i = 0; i < numberOfDays; i++) {
      final dayStart = start.add(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));

      final dayTasks = _tasks.where((task) {
        return !task.dueDate.isBefore(dayStart) &&
            task.dueDate.isBefore(dayEnd);
      }).toList();

      if (dayTasks.isEmpty) {
        result.add(0);
      } else {
        final completed = dayTasks.where((task) => task.isCompleted).length;

        result.add(completed / dayTasks.length * 100);
      }
    }

    return result;
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}
