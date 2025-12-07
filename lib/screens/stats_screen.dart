import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/timer_session.dart';
import '../providers/timer_providers.dart';
import '../providers/stats_providers.dart';
import '../utils/date_utils.dart';

/// 통계 화면
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  bool _isWeekly = true;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = _isWeekly
        ? PlannerDateUtils.getStartOfWeek(now)
        : PlannerDateUtils.getStartOfMonth(now);
    final endDate = _isWeekly
        ? PlannerDateUtils.getEndOfWeek(now)
        : PlannerDateUtils.getEndOfMonth(now);

    final sessionsAsync = ref.watch(
      timerSessionsByDateRangeProvider(
        (start: startDate, end: endDate),
      ),
    );
    final statsAsync = ref.watch(userStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('학습 통계'),
        actions: [
          ToggleButtons(
            isSelected: [_isWeekly, !_isWeekly],
            onPressed: (index) {
              setState(() {
                _isWeekly = index == 0;
              });
            },
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('주간'),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('월간'),
              ),
            ],
          ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) {
          final chartData = _prepareChartData(sessions, _isWeekly);
          final totalMinutes = sessions
              .where((s) => s.mode == TimerMode.focus)
              .fold<int>(0, (sum, s) => sum + s.durationInMinutes);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 총 학습 시간 카드
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '총 학습 시간',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          PlannerDateUtils.formatTime(totalMinutes),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // 통계 카드
                statsAsync.when(
                  data: (stats) => Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  '연속 학습일',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${stats.streak}일',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  _isWeekly ? '주간 총 시간' : '월간 총 시간',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  PlannerDateUtils.formatTime(
                                    _isWeekly
                                        ? stats.weeklyTotal
                                        : stats.monthlyTotal,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 24),
                // 차트
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isWeekly ? '주간 학습 시간' : '월간 학습 시간',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: chartData.isEmpty
                              ? const Center(
                                  child: Text('데이터가 없습니다'),
                                )
                              : BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    maxY: chartData.isEmpty
                                        ? 100
                                        : chartData
                                                .map((e) => e.y)
                                                .reduce((a, b) => a > b ? a : b) *
                                            1.2,
                                    barTouchData: BarTouchData(
                                      enabled: true,
                                      touchTooltipData: BarTouchTooltipData(
                                        getTooltipColor: (group) => Colors.blue,
                                        tooltipRoundedRadius: 8,
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      show: true,
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            if (value.toInt() >=
                                                chartData.length) {
                                              return const Text('');
                                            }
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                top: 8,
                                              ),
                                              child: Text(
                                                chartData[value.toInt()].x,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            return Text(
                                              '${value.toInt()}분',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                    ),
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                    ),
                                    borderData: FlBorderData(show: false),
                                    barGroups: chartData
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                          final index = entry.key;
                                          final data = entry.value;
                                          return BarChartGroupData(
                                            x: index,
                                            barRods: [
                                              BarChartRodData(
                                                toY: data.y,
                                                color: Colors.blue,
                                                width: 20,
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  top: Radius.circular(4),
                                                ),
                                              ),
                                            ],
                                          );
                                        })
                                        .toList(),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('오류: $error'),
            ],
          ),
        ),
      ),
    );
  }

  List<({String x, double y})> _prepareChartData(
    List<TimerSession> sessions,
    bool isWeekly,
  ) {
    final focusSessions = sessions.where((s) => s.mode == TimerMode.focus);
    final Map<String, int> dataMap = {};

    for (final session in focusSessions) {
      final date = PlannerDateUtils.formatDate(session.startTime);
      dataMap[date] = (dataMap[date] ?? 0) + session.durationInMinutes;
    }

    if (isWeekly) {
      final now = DateTime.now();
      final startOfWeek = PlannerDateUtils.getStartOfWeek(now);
      final List<({String x, double y})> result = [];
      for (int i = 0; i < 7; i++) {
        final date = startOfWeek.add(Duration(days: i));
          final dateStr = PlannerDateUtils.formatDate(date);
        final minutes = dataMap[dateStr] ?? 0;
        result.add((
          x: '${date.month}/${date.day}',
          y: minutes.toDouble(),
        ));
      }
      return result;
    } else {
      final now = DateTime.now();
      final startOfMonth = PlannerDateUtils.getStartOfMonth(now);
      final endOfMonth = PlannerDateUtils.getEndOfMonth(now);
      final List<({String x, double y})> result = [];
      
      // 주 단위로 그룹화
      for (int week = 0; week < 5; week++) {
        final weekStart = startOfMonth.add(Duration(days: week * 7));
        if (weekStart.isAfter(endOfMonth)) break;
        
        int weekTotal = 0;
        for (int day = 0; day < 7; day++) {
          final date = weekStart.add(Duration(days: day));
          if (date.isAfter(endOfMonth)) break;
          final dateStr = PlannerDateUtils.formatDate(date);
          weekTotal += dataMap[dateStr] ?? 0;
        }
        
        result.add((
          x: '${weekStart.month}/${weekStart.day}',
          y: weekTotal.toDouble(),
        ));
      }
      return result;
    }
  }
}

