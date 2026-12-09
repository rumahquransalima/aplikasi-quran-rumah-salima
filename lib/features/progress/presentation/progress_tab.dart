import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/di/repository_overrides.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../assessment/data/assessment_paging.dart';
import '../../assessment/data/assessment_repository.dart';
import '../../assessment/data/supabase_assessment_repository.dart';
import '../../assessment/domain/academic_period.dart';
import '../../assessment/domain/assessment.dart';
import '../../assessment/domain/student_option.dart';
import '../../assessment/presentation/widgets/predicate_badge.dart';
import '../../auth/domain/app_user.dart';
import '../domain/progress_analytics.dart';
import '../domain/student_progress_position.dart';
import 'widgets/attention_card.dart';
import 'widgets/branch_comparison_card.dart';
import 'widgets/my_position_card.dart';
import 'widgets/progress_filter_bar.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key, required this.user, this.repository});

  final AppUser user;
  final AssessmentRepository? repository;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  late final AssessmentRepository _repository;

  List<Assessment> _assessments = const [];
  List<Assessment> _previousAssessments = const [];
  List<AcademicPeriod> _periods = const [];
  List<StudentOption> _students = const [];
  StudentProgressPosition? _myPosition;
  bool _dataTruncated = false;
  bool _isLoading = true;
  bool _didApplyDefaultPeriod = false;
  String? _errorMessage;
  String? _selectedBranchId;
  String? _selectedPeriodId;
  AssessmentCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        RepositoryOverrides.assessment ??
        SupabaseAssessmentRepository();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_periods.isEmpty) {
        _periods = await _repository.fetchAcademicPeriods();
      }

      if (!_didApplyDefaultPeriod && _periods.isNotEmpty) {
        _didApplyDefaultPeriod = true;
        _selectedPeriodId = AcademicPeriod.defaultOf(_periods)?.id;
      }

      final period = _selectedPeriod;
      final previousPeriod = _previousPeriod;

      final currentFuture = _repository.fetchAllAssessmentsResult(
        AssessmentQuery(
          branchId: _selectedBranchId,
          from: period?.startDate,
          to: period?.endDate,
        ),
      );
      final previousFuture = previousPeriod == null
          ? Future<AssessmentFetchResult>.value(
              const AssessmentFetchResult(assessments: [], truncated: false),
            )
          : _repository
                .fetchAllAssessmentsResult(
                  AssessmentQuery(
                    branchId: _selectedBranchId,
                    from: previousPeriod.startDate,
                    to: previousPeriod.endDate,
                  ),
                )
                .catchError(
                  (_) => const AssessmentFetchResult(
                    assessments: [],
                    truncated: false,
                  ),
                );
      final rosterFuture = widget.user.isMahasantri
          ? Future<List<StudentOption>>.value(const [])
          : _repository.fetchStudents().catchError(
              (_) => const <StudentOption>[],
            );
      final positionFuture =
          widget.user.isMahasantri && widget.user.hasStudentProfile
          ? _repository
                .fetchMyProgressPosition(
                  from: period?.startDate,
                  to: period?.endDate,
                  category: _selectedCategory,
                )
                .catchError((_) => null)
          : Future<StudentProgressPosition?>.value(null);

      final current = await currentFuture;
      final previous = await previousFuture;
      final roster = await rosterFuture;
      final position = await positionFuture;

      if (mounted) {
        setState(() {
          _assessments = current.assessments;
          _previousAssessments = previous.assessments;
          _students = roster;
          _myPosition = position;
          _dataTruncated = current.truncated || previous.truncated;
        });
      }
    } on AssessmentRepositoryException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Data perkembangan gagal dimuat. Periksa koneksi internet Anda.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadPosition() async {
    if (!widget.user.isMahasantri || !widget.user.hasStudentProfile) {
      return;
    }
    final period = _selectedPeriod;
    try {
      final position = await _repository.fetchMyProgressPosition(
        from: period?.startDate,
        to: period?.endDate,
        category: _selectedCategory,
      );
      if (mounted) {
        setState(() => _myPosition = position);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _myPosition = null);
      }
    }
  }

  AcademicPeriod? get _selectedPeriod {
    for (final period in _periods) {
      if (period.id == _selectedPeriodId) {
        return period;
      }
    }
    return null;
  }

  AcademicPeriod? get _previousPeriod {
    final current = _selectedPeriod;
    if (current == null) {
      return null;
    }
    final index = _periods.indexWhere((period) => period.id == current.id);
    if (index < 0 || index + 1 >= _periods.length) {
      return null;
    }
    return _periods[index + 1];
  }

  bool get _showBranchFilter =>
      widget.user.isAdmin || widget.user.branches.length > 1;

  String get _subtitle {
    final user = widget.user;
    if (user.isAdmin) {
      return 'Ringkasan perkembangan seluruh cabang.';
    }
    if (user.isMusyrifah) {
      if (user.branches.length == 1) {
        return 'Perkembangan cabang ${user.branches.first.name}.';
      }
      return 'Perkembangan cabang tugas Anda.';
    }
    return 'Tren dan posisi pribadi Anda.';
  }

  String get _periodLabel => _selectedPeriod?.name ?? 'Semua periode';

  String get _branchLabel {
    for (final branch in widget.user.branches) {
      if (branch.id == _selectedBranchId) {
        return branch.name;
      }
    }
    return widget.user.isAdmin ? 'Semua cabang' : 'Semua cabang tugas';
  }

  String get _categoryLabel => _selectedCategory?.label ?? 'Semua kategori';

  bool get _hasActiveFilters {
    final defaultPeriodId = AcademicPeriod.defaultOf(_periods)?.id;
    return _selectedBranchId != null ||
        _selectedCategory != null ||
        _selectedPeriodId != defaultPeriodId;
  }

  List<Assessment> get _filtered {
    if (_selectedCategory == null) {
      return _assessments;
    }
    return _assessments
        .where((assessment) => assessment.category == _selectedCategory)
        .toList(growable: false);
  }

  List<Assessment> get _filteredPrevious {
    if (_selectedCategory == null) {
      return _previousAssessments;
    }
    return _previousAssessments
        .where((assessment) => assessment.category == _selectedCategory)
        .toList(growable: false);
  }

  Future<void> _pickPeriod() async {
    final selected = await showProgressFilterSheet<String?>(
      context: context,
      title: 'Pilih periode',
      selected: _selectedPeriodId,
      options: [
        const ProgressFilterOption<String?>(
          value: null,
          label: 'Semua periode',
        ),
        for (final period in _periods)
          ProgressFilterOption<String?>(value: period.id, label: period.name),
      ],
    );
    if (!mounted || selected == _selectedPeriodId) {
      return;
    }
    setState(() => _selectedPeriodId = selected);
    await _load();
  }

  Future<void> _pickBranch() async {
    final selected = await showProgressFilterSheet<String?>(
      context: context,
      title: 'Pilih cabang',
      selected: _selectedBranchId,
      options: [
        ProgressFilterOption<String?>(
          value: null,
          label: widget.user.isAdmin ? 'Semua cabang' : 'Semua cabang tugas',
        ),
        for (final branch in widget.user.branches)
          ProgressFilterOption<String?>(value: branch.id, label: branch.name),
      ],
    );
    if (!mounted || selected == _selectedBranchId) {
      return;
    }
    setState(() => _selectedBranchId = selected);
    await _load();
  }

  Future<void> _pickCategory() async {
    final selected = await showProgressFilterSheet<AssessmentCategory?>(
      context: context,
      title: 'Pilih kategori',
      selected: _selectedCategory,
      options: [
        const ProgressFilterOption<AssessmentCategory?>(
          value: null,
          label: 'Semua kategori',
        ),
        for (final category in AssessmentCategory.values)
          ProgressFilterOption<AssessmentCategory?>(
            value: category,
            label: category.label,
          ),
      ],
    );
    if (!mounted || selected == _selectedCategory) {
      return;
    }
    setState(() => _selectedCategory = selected);
    if (widget.user.isMahasantri) {
      await _loadPosition();
    }
  }

  Future<void> _resetFilters() async {
    setState(() {
      _selectedPeriodId = AcademicPeriod.defaultOf(_periods)?.id;
      _selectedBranchId = null;
      _selectedCategory = null;
    });
    await _load();
  }

  Widget _emptyState() {
    final user = widget.user;
    if (user.isMahasantri && !user.hasStudentProfile) {
      return const EmptyState(
        icon: Icons.person_off_outlined,
        title: 'Akun belum terhubung',
        message:
            'Akun Anda belum terhubung ke data mahasantri. Hubungi admin '
            'untuk menautkan akun.',
      );
    }

    final message = user.isAdmin
        ? 'Belum ada penilaian pada filter ini.'
        : user.isMusyrifah
        ? 'Belum ada penilaian santri cabang Anda pada filter ini.'
        : 'Belum ada penilaian untuk Anda pada filter ini.';

    return EmptyState(
      icon: Icons.query_stats_rounded,
      title: 'Belum ada data pada filter ini',
      message:
          '$message Grafik dan ringkasan akan muncul setelah penilaian '
          'pertama tercatat.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filtered;
    final defaultPeriodId = AcademicPeriod.defaultOf(_periods)?.id;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LAPORAN',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.goldInk,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.6,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Perkembangan',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 24,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        _subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Muat ulang',
                ),
              ],
            ),
            const SizedBox(height: 14),
            ProgressFilterBar(
              periodLabel: _periodLabel,
              onPeriodTap: _pickPeriod,
              branchLabel: _showBranchFilter ? _branchLabel : null,
              onBranchTap: _showBranchFilter ? _pickBranch : null,
              categoryLabel: _categoryLabel,
              onCategoryTap: _pickCategory,
              hasActiveFilters: _hasActiveFilters,
              onReset: _hasActiveFilters ? _resetFilters : null,
              periodIsActive: _selectedPeriodId != defaultPeriodId,
              branchIsActive: _selectedBranchId != null,
              categoryIsActive: _selectedCategory != null,
            ),
            if (_dataTruncated) ...[
              const SizedBox(height: 10),
              const ProgressTruncationBanner(),
            ],
            const SizedBox(height: 20),
            if (_isLoading)
              const ProgressSkeleton()
            else if (_errorMessage != null)
              _MessageCard(
                message: _errorMessage!,
                isError: true,
                onRetry: _load,
              )
            else if (widget.user.isMahasantri && !widget.user.hasStudentProfile)
              _emptyState()
            else if (filtered.isEmpty)
              _emptyState()
            else
              ..._contentForRole(filtered, _filteredPrevious),
          ],
        ),
      ),
    );
  }

  List<_SummaryItem> _summaryItems(List<Assessment> assessments) {
    final average = ProgressAnalytics.averageScore(assessments);
    final baseItems = [
      _SummaryItem(
        icon: Icons.fact_check_outlined,
        label: 'Penilaian',
        value: '${assessments.length}',
      ),
      _SummaryItem(
        icon: Icons.speed_rounded,
        label: 'Rata-rata',
        value: AppFormatters.score(average),
      ),
    ];

    if (widget.user.isAdmin) {
      final branchCount = assessments
          .map((assessment) => assessment.branchId)
          .toSet()
          .length;
      return [
        ...baseItems,
        _SummaryItem(
          icon: Icons.account_tree_outlined,
          label: 'Cabang',
          value: '$branchCount',
        ),
      ];
    }

    if (widget.user.isMusyrifah) {
      final assessedStudents = assessments
          .map((assessment) => assessment.studentId)
          .toSet()
          .length;
      return [
        ...baseItems,
        _SummaryItem(
          icon: Icons.groups_outlined,
          label: 'Santri dinilai',
          value: '$assessedStudents',
        ),
      ];
    }

    final dominant = ProgressAnalytics.dominantPredicate(assessments);
    return [
      ...baseItems,
      _SummaryItem(
        icon: Icons.military_tech_outlined,
        label: 'Dominan',
        value: dominant?.label ?? '-',
      ),
    ];
  }

  List<Widget> _contentForRole(
    List<Assessment> filtered,
    List<Assessment> filteredPrevious,
  ) {
    final period = _selectedPeriod;
    final anchor = ProgressAnalytics.trendAnchor(
      assessments: filtered,
      periodEnd: period?.endDate,
    );
    final rosterCounts = <String, int>{};
    for (final student in _students) {
      if (!student.isActive) {
        continue;
      }
      rosterCounts[student.branchId] =
          (rosterCounts[student.branchId] ?? 0) + 1;
    }
    final branchSummaries = ProgressAnalytics.branchSummaries(
      filtered,
      rosterCounts: rosterCounts,
    );

    final widgets = <Widget>[_SummaryRow(items: _summaryItems(filtered))];

    void addCard(Widget card) {
      widgets
        ..add(const SizedBox(height: 16))
        ..add(card);
    }

    void addPeriodComparison() {
      if (period == null) {
        return;
      }
      addCard(
        _PeriodComparisonCard(
          periodLabel: period.name,
          previousPeriodLabel: _previousPeriod?.name,
          current: filtered,
          previous: filteredPrevious,
        ),
      );
    }

    if (widget.user.isAdmin) {
      addCard(BranchComparisonCard(summaries: branchSummaries));
      addCard(_TrendCard(assessments: filtered, anchor: anchor));
      addCard(
        _RankingCard(
          assessments: filtered,
          title: 'Peringkat per Cabang',
          groupByBranch: _selectedBranchId == null,
        ),
      );
      addPeriodComparison();
      addCard(_PredicateCard(assessments: filtered));
      addCard(_CategoryBreakdownCard(assessments: filtered));
      return widgets;
    }

    if (widget.user.isMusyrifah) {
      if (_showBranchFilter) {
        addCard(BranchComparisonCard(summaries: branchSummaries));
      }
      final attention = ProgressAnalytics.studentsNeedingAttention(
        current: filtered,
        previous: filteredPrevious,
        roster: _students,
        branchId: _selectedBranchId,
      );
      addCard(AttentionCard(entries: attention, periodLabel: period?.name));
      addCard(_TrendCard(assessments: filtered, anchor: anchor));
      addCard(
        _RankingCard(
          assessments: filtered,
          title: 'Peringkat Cabang',
          groupByBranch: _showBranchFilter && _selectedBranchId == null,
        ),
      );
      addPeriodComparison();
      addCard(_PredicateCard(assessments: filtered));
      addCard(_CategoryBreakdownCard(assessments: filtered));
      return widgets;
    }

    addCard(MyPositionCard(position: _myPosition));
    addCard(_TrendCard(assessments: filtered, anchor: anchor));
    addPeriodComparison();
    addCard(_PredicateCard(assessments: filtered));
    addCard(_CategoryBreakdownCard(assessments: filtered));
    return widgets;
  }
}

class _SummaryItem {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.items});

  final List<_SummaryItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const SizedBox(width: 10),
          Expanded(
            child: _MiniStat(
              icon: items[index].icon,
              label: items[index].label,
              value: items[index].value,
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.assessments, required this.anchor});

  final List<Assessment> assessments;
  final DateTime anchor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final trend = ProgressAnalytics.monthlyTrend(assessments, now: anchor);
    final hasScores = trend.any((point) => point.averageScore != null);
    final hasScoreGaps =
        hasScores && trend.any((point) => point.averageScore == null);
    final spanLabel = trend.isEmpty
        ? ''
        : AppFormatters.monthSpanLabel(trend.first.month, trend.last.month);

    // Bulan tanpa nilai dibiarkan kosong, bukan dipaksa menjadi 0, agar garis
    // tidak turun drastis dan menyesatkan.
    final spots = <FlSpot>[
      for (var index = 0; index < trend.length; index++)
        if (!hasScores)
          FlSpot(index.toDouble(), trend[index].assessmentCount.toDouble())
        else if (trend[index].averageScore == null)
          FlSpot.nullSpot
        else
          FlSpot(index.toDouble(), trend[index].averageScore!),
    ];

    final maxValue = hasScores
        ? 100.0
        : math
              .max(
                4,
                trend.map((point) => point.assessmentCount).fold(0, math.max),
              )
              .toDouble();
    final interval = hasScores
        ? 25.0
        : math.max(1, (maxValue / 4).ceil()).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hasScores ? 'Tren Nilai Rata-rata' : 'Tren Jumlah Penilaian',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '$spanLabel · ${hasScores ? 'nilai 0–100' : 'jumlah penilaian'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 200,
              child: LineChart(
                duration: AppMotion.isReduced(context)
                    ? Duration.zero
                    : AppMotion.slow,
                curve: AppMotion.standard,
                LineChartData(
                  minX: 0,
                  maxX: (trend.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxValue,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.8),
                      strokeWidth: 1,
                      dashArray: [4, 5],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: interval,
                        getTitlesWidget: (value, meta) => SideTitleWidget(
                          meta: meta,
                          child: Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= trend.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            space: 8,
                            fitInside: SideTitleFitInsideData.fromTitleMeta(
                              meta,
                            ),
                            child: Text(
                              AppFormatters.shortMonthLabel(trend[index].month),
                              style: TextStyle(
                                fontSize: 11,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: const LineTouchData(enabled: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.28,
                      color: colorScheme.primary,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          final isLatest = index == spots.length - 1;
                          return FlDotCirclePainter(
                            radius: isLatest ? 4.5 : 2.5,
                            color: isLatest
                                ? AppColors.gold
                                : colorScheme.primary,
                            strokeWidth: 1.5,
                            strokeColor: colorScheme.surfaceContainerLowest,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.22),
                            colorScheme.primary.withValues(alpha: 0.01),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasScoreGaps) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Bulan tanpa nilai ditampilkan sebagai garis terputus.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PredicateCard extends StatelessWidget {
  const _PredicateCard({required this.assessments});

  final List<Assessment> assessments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final distribution = ProgressAnalytics.predicateDistribution(assessments);
    final total = distribution.values.fold(0, (sum, value) => sum + value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Distribusi Predikat',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            if (total == 0)
              Text(
                'Belum ada penilaian berpredikat.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              SizedBox(
                height: 190,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      duration: AppMotion.isReduced(context)
                          ? Duration.zero
                          : AppMotion.slow,
                      curve: AppMotion.standard,
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 46,
                        sections: [
                          for (final entry in distribution.entries)
                            PieChartSectionData(
                              value: entry.value.toDouble(),
                              title: '${(entry.value / total * 100).round()}%',
                              showTitle: entry.value / total >= 0.08,
                              color: predicateColor(entry.key, colorScheme),
                              radius: 38,
                              titleStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cream.withValues(alpha: 0.95),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 24,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'penilaian',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final predicate in Predicate.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: predicateColor(predicate, colorScheme),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          predicate.label,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        '${distribution[predicate] ?? 0}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({required this.assessments});

  final List<Assessment> assessments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final counts = ProgressAnalytics.categoryCounts(assessments);
    final averages = ProgressAnalytics.categoryAverages(assessments);
    final total = assessments.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rincian Kategori',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Jumlah penilaian dan rata-rata nilai per kategori.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (final category in AssessmentCategory.values)
              if ((counts[category] ?? 0) > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${counts[category]} penilaian',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                AppFormatters.score(averages[category]),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emeraldDeep,
                                ),
                              ),
                              Text(
                                'rata-rata',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: total == 0
                              ? 0
                              : (counts[category] ?? 0) / total,
                          minHeight: 6,
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(99),
                          backgroundColor: colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _PeriodComparisonCard extends StatelessWidget {
  const _PeriodComparisonCard({
    required this.periodLabel,
    required this.previousPeriodLabel,
    required this.current,
    required this.previous,
  });

  final String periodLabel;
  final String? previousPeriodLabel;
  final List<Assessment> current;
  final List<Assessment> previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final comparison = ProgressAnalytics.comparePeriods(
      current: current,
      previous: previous,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perbandingan Periode',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            if (previousPeriodLabel == null)
              Text(
                'Belum ada periode sebelumnya untuk dibandingkan dengan '
                '“$periodLabel”.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              )
            else ...[
              Text(
                '$previousPeriodLabel → $periodLabel',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              _MetricRow(
                label: 'Jumlah penilaian',
                current: '${comparison.currentCount}',
                previous: '${comparison.previousCount}',
                delta: comparison.countDelta,
                deltaLabel: _signed(comparison.countDelta),
              ),
              const SizedBox(height: 10),
              _MetricRow(
                label: 'Rata-rata nilai',
                current: AppFormatters.score(comparison.currentAverage),
                previous: AppFormatters.score(comparison.previousAverage),
                delta: comparison.averageDelta,
                deltaLabel: comparison.averageDelta == null
                    ? '-'
                    : _signed(comparison.averageDelta!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _signed(num value) {
    final text = value is double ? AppFormatters.score(value) : '$value';
    return value > 0 ? '+$text' : text;
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.current,
    required this.previous,
    required this.delta,
    required this.deltaLabel,
  });

  final String label;
  final String current;
  final String previous;
  final num? delta;
  final String deltaLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final deltaColor = delta == null
        ? colorScheme.onSurfaceVariant
        : delta! > 0
        ? colorScheme.primary
        : delta! < 0
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Text(
                    current,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: deltaColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      deltaLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: deltaColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(
          'Sebelumnya: $previous',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RankingCard extends StatelessWidget {
  const _RankingCard({
    required this.assessments,
    this.title = 'Peringkat Nilai',
    this.groupByBranch = false,
  });

  final List<Assessment> assessments;
  final String title;
  final bool groupByBranch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Berdasarkan rata-rata nilai numerik pada filter ini.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (groupByBranch)
              ..._branchSections(context)
            else
              ..._flatSection(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _flatSection(BuildContext context) {
    final theme = Theme.of(context);
    final ranking = ProgressAnalytics.ranking(assessments, limit: 5);

    if (ranking.isEmpty) {
      return [
        Text(
          'Belum ada penilaian bernilai numerik untuk diperingkat.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ];
    }

    return [
      for (var index = 0; index < ranking.length; index++) ...[
        _RankingRow(index: index, entry: ranking[index]),
        if (index != ranking.length - 1) const Divider(height: 16),
      ],
    ];
  }

  List<Widget> _branchSections(BuildContext context) {
    final theme = Theme.of(context);
    final rowsByBranch = <String, List<Assessment>>{};
    for (final assessment in assessments) {
      rowsByBranch.putIfAbsent(assessment.branchId, () => []).add(assessment);
    }

    final sections = <Widget>[];
    final branchIds = rowsByBranch.keys.toList()
      ..sort((first, second) {
        final firstName = rowsByBranch[first]!.first.branchName;
        final secondName = rowsByBranch[second]!.first.branchName;
        return firstName.toLowerCase().compareTo(secondName.toLowerCase());
      });

    for (final branchId in branchIds) {
      final rows = rowsByBranch[branchId]!;
      final ranking = ProgressAnalytics.ranking(rows, limit: 3);
      if (ranking.isEmpty) {
        continue;
      }
      sections.add(
        Padding(
          key: ValueKey('ranking-branch-$branchId'),
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Text(
            rows.first.branchName,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.emeraldDeep,
            ),
          ),
        ),
      );
      for (var index = 0; index < ranking.length; index++) {
        sections.add(_RankingRow(index: index, entry: ranking[index]));
        if (index != ranking.length - 1) {
          sections.add(const Divider(height: 12));
        }
      }
      if (branchId != branchIds.last) {
        sections.add(const Divider(height: 20));
      }
    }

    if (sections.isEmpty) {
      sections.add(
        Text(
          'Belum ada penilaian bernilai numerik untuk diperingkat.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      );
    }

    return sections;
  }
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({required this.index, required this.entry});

  final int index;
  final StudentRankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTopThree = index < 3;

    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: index == 0
                ? AppColors.goldSoft.withValues(alpha: 0.62)
                : isTopThree
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${index + 1}',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: index == 0
                  ? AppColors.goldInk
                  : isTopThree
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.studentName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${entry.assessmentCount} penilaian',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Text(
          AppFormatters.score(entry.averageScore),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.message,
    this.isError = false,
    this.onRetry,
  });

  final String message;
  final bool isError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isError
            ? colorScheme.errorContainer
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isError
              ? colorScheme.errorContainer
              : colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isError
                  ? colorScheme.onErrorContainer
                  : colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            ),
          ],
        ],
      ),
    );
  }
}
