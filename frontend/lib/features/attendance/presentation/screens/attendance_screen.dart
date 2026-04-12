import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';

import 'package:emp_manage_system/core/core.dart';
import 'package:emp_manage_system/features/attendance/presentation/providers/attendance_provider.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  Future<void> _handlePunch() async {
    final summary = ref.read(todaySummaryProvider).value;
    final isPunchedIn = summary != null &&
        summary.punchInTime != null &&
        summary.punchOutTime == null;

    HapticFeedback.mediumImpact();

    try {
      if (isPunchedIn) {
        await ref.read(punchOutProvider.future);
        HapticFeedback.lightImpact();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: AppTheme.spacingSm),
                Text('Punched out successfully'),
              ],
            ),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
          ),
        );
      } else {
        await ref.read(punchInProvider.future);
        HapticFeedback.lightImpact();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: AppTheme.spacingSm),
                Text('Punched in successfully'),
              ],
            ),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
          ),
        );
      }
    } catch (e, stack) {
      if (!mounted) return;
      final error = ErrorHandler().handleError(e, stack);
      context.showError(error);
    }
  }

  List<DateTime> _getWeekDays() {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summaryAsync = ref.watch(todaySummaryProvider);
    final punchInAsync = ref.watch(punchInProvider);
    final punchOutAsync = ref.watch(punchOutProvider);
    final weekDays = _getWeekDays();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.invalidate(todaySummaryProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => _buildShimmerLoading(),
        error: (error, stack) {
          final appError = ErrorHandler().handleError(error, stack);
          return ErrorStateWidget(
            message: appError.message,
            onRetry: () => ref.invalidate(todaySummaryProvider),
          );
        },
        data: (summary) {
          final isPunchedIn =
              summary?.punchInTime != null && summary?.punchOutTime == null;
          final totalHours = summary?.totalHours ?? 0;
          final breakMinutes = summary?.breakMinutes ?? 0;
          final isPunching = punchInAsync.isLoading || punchOutAsync.isLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Punch clock card
                CustomCard(
                  variant: CustomCardVariant.elevated,
                  padding: const EdgeInsets.all(AppTheme.spacingLg),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'lib/assets/illustrations/empty_states/time_punching.jpg',
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            isPunchedIn ? 'Punched In' : 'Ready to Check In',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingLg),
                      // Punch button with ripple
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          if (isPunchedIn)
                            RippleAnimation(
                              color:
                                  AppTheme.successColor.withValues(alpha: 0.3),
                              ripplesCount: 3,
                              duration: const Duration(milliseconds: 1500),
                              minRadius: 60,
                              repeat: true,
                              child: const SizedBox(
                                width: 120,
                                height: 120,
                              ),
                            ),
                          GestureDetector(
                            onTap: isPunching ? null : _handlePunch,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isPunchedIn
                                    ? AppTheme.successGradient
                                    : AppTheme.primaryGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: (isPunchedIn
                                            ? AppTheme.successColor
                                            : AppTheme.primaryColor)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: isPunching
                                  ? const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          isPunchedIn
                                              ? Icons.logout_rounded
                                              : Icons.login_rounded,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          isPunchedIn
                                              ? 'PUNCH OUT'
                                              : 'PUNCH IN',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      Text(
                        DateFormat('EEEE, MMM d').format(DateTime.now()),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing2xs),
                      Text(
                        isPunchedIn && summary != null
                            ? 'Punched in at ${DateFormat('h:mm a').format(summary.punchInTime!)}'
                            : 'Tap to punch in',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isPunchedIn
                              ? AppTheme.successColor
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms).scale(
                    begin: const Offset(0.95, 0.95),
                    duration: 500.ms,
                    curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingMd),

                // Summary cards
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Total Hours',
                        value: '${totalHours.toStringAsFixed(1)}h',
                        icon: Icons.access_time_rounded,
                        color: AppTheme.infoColor,
                      )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 100.ms)
                          .slideY(
                              begin: 0.2,
                              duration: 400.ms,
                              curve: Curves.easeOut),
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: StatCard(
                        title: 'Break Time',
                        value: '${breakMinutes}m',
                        icon: Icons.coffee_rounded,
                        color: AppTheme.warningColor,
                      )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 200.ms)
                          .slideY(
                              begin: 0.2,
                              duration: 400.ms,
                              curve: Curves.easeOut),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // Week day selector
                Text(
                  'This Week',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 300.ms).slideX(
                    begin: -0.1, duration: 400.ms, curve: Curves.easeOut),
                const SizedBox(height: AppTheme.spacingMd),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: weekDays.length,
                    itemBuilder: (context, index) {
                      final day = weekDays[index];
                      final isToday = _isSameDay(day, DateTime.now());
                      final isSelected = _isSameDay(day, _selectedDate);

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedDate = day);
                        },
                        child: Container(
                          width: 56,
                          margin:
                              const EdgeInsets.only(right: AppTheme.spacingSm),
                          decoration: BoxDecoration(
                            gradient:
                                isSelected ? AppTheme.primaryGradient : null,
                            color: isSelected
                                ? null
                                : isToday
                                    ? AppTheme.primaryColor
                                        .withValues(alpha: 0.1)
                                    : theme.colorScheme.surface,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : isToday
                                      ? AppTheme.accentColor
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.1),
                              width: 2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppTheme.primaryColor
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                DateFormat('E').format(day).substring(0, 1),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : isToday
                                          ? AppTheme.primaryDark
                                          : AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : null,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(
                              duration: 300.ms, delay: (300 + index * 50).ms)
                          .scale(
                              begin: const Offset(0.9, 0.9),
                              duration: 300.ms,
                              curve: Curves.easeOut);
                    },
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),

                // Status card
                CustomCard(
                  variant: CustomCardVariant.outlined,
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPunchedIn
                              ? AppTheme.successColor
                              : AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingSm),
                      Text(
                        summary?.status?.toUpperCase() ?? 'NOT RECORDED',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isPunchedIn
                              ? AppTheme.successColor
                              : AppTheme.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(
                        label: DateFormat('MMM d').format(DateTime.now()),
                        variant: isPunchedIn
                            ? StatusBadgeVariant.success
                            : StatusBadgeVariant.neutral,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 700.ms).slideY(
                    begin: 0.1, duration: 400.ms, curve: Curves.easeOut),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkeletonPunchCardLoader(),
          SizedBox(height: AppTheme.spacingMd),
          SkeletonStatCardsLoader(cardCount: 2),
          SizedBox(height: AppTheme.spacingLg),
          SkeletonCardLoader(cardCount: 1, cardHeight: 80),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
