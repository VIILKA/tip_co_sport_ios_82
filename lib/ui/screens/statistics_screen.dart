import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/bet.dart';
import '../../state/bets_provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BetsProvider>();
    final bets = provider.bets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Performance'),
            Tab(text: 'Trends'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(bets: bets),
          _PerformanceTab(bets: bets),
          _TrendsTab(bets: bets),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.bets});

  final List<Bet> bets;

  @override
  Widget build(BuildContext context) {
    if (bets.isEmpty) {
      return const Center(
        child: Text('No data available', style: TextStyle(fontSize: 16)),
      );
    }

    final wins = bets.where((b) => b.outcome == BetOutcome.win).length;
    final losses = bets.where((b) => b.outcome == BetOutcome.loss).length;
    final totalStaked = bets.fold(0.0, (s, b) => s + b.stake);
    final totalProfit = bets.fold(0.0, (s, b) => s + b.profitUnits);
    final avgOdds = bets.fold(0.0, (s, b) => s + b.odds) / bets.length;
    final roi = totalStaked > 0 ? totalProfit / totalStaked : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildMetricCard(
            'Win/Loss Ratio',
            '${wins}/${losses}',
            '${((wins / bets.length) * 100).toStringAsFixed(1)}%',
            Icons.pie_chart,
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            'Total Staked',
            '${totalStaked.toStringAsFixed(2)}u',
            '${bets.length} tips',
            Icons.account_balance_wallet,
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            'Total Profit',
            '${totalProfit.toStringAsFixed(2)}u',
            '${(roi * 100).toStringAsFixed(1)}% ROI',
            Icons.trending_up,
          ),
          const SizedBox(height: 12),
          _buildMetricCard(
            'Average Odds',
            avgOdds.toStringAsFixed(2),
            '${bets.length} tips',
            Icons.analytics,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    String subtitle,
    IconData icon,
  ) {
    return Builder(
      builder: (context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PerformanceTab extends StatelessWidget {
  const _PerformanceTab({required this.bets});

  final List<Bet> bets;

  @override
  Widget build(BuildContext context) {
    if (bets.isEmpty) {
      return const Center(
        child: Text('No data available', style: TextStyle(fontSize: 16)),
      );
    }

    final wins = bets.where((b) => b.outcome == BetOutcome.win).length;
    final losses = bets.where((b) => b.outcome == BetOutcome.loss).length;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: wins.toDouble(),
                    title:
                        'Wins\n${((wins / bets.length) * 100).toStringAsFixed(1)}%',
                    color: Colors.green,
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: losses.toDouble(),
                    title:
                        'Losses\n${((losses / bets.length) * 100).toStringAsFixed(1)}%',
                    color: Colors.red,
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildPerformanceStats(bets),
        ],
      ),
    );
  }

  Widget _buildPerformanceStats(List<Bet> bets) {
    final winBets = bets.where((b) => b.outcome == BetOutcome.win).toList();
    final lossBets = bets.where((b) => b.outcome == BetOutcome.loss).toList();

    final avgWinOdds = winBets.isEmpty
        ? 0.0
        : winBets.fold(0.0, (s, b) => s + b.odds) / winBets.length;
    final avgLossOdds = lossBets.isEmpty
        ? 0.0
        : lossBets.fold(0.0, (s, b) => s + b.odds) / lossBets.length;

    return Column(
      children: [
        _buildStatRow('Average Win Odds', avgWinOdds.toStringAsFixed(2)),
        _buildStatRow('Average Loss Odds', avgLossOdds.toStringAsFixed(2)),
        _buildStatRow('Biggest Win', _getBiggestWin(bets)),
        _buildStatRow('Biggest Loss', _getBiggestLoss(bets)),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _getBiggestWin(List<Bet> bets) {
    final wins = bets.where((b) => b.outcome == BetOutcome.win).toList();
    if (wins.isEmpty) return '0.00u';
    final biggest = wins.reduce(
      (a, b) => a.profitUnits > b.profitUnits ? a : b,
    );
    return '${biggest.profitUnits.toStringAsFixed(2)}u';
  }

  String _getBiggestLoss(List<Bet> bets) {
    final losses = bets.where((b) => b.outcome == BetOutcome.loss).toList();
    if (losses.isEmpty) return '0.00u';
    final biggest = losses.reduce(
      (a, b) => a.profitUnits < b.profitUnits ? a : b,
    );
    return '${biggest.profitUnits.toStringAsFixed(2)}u';
  }
}

class _TrendsTab extends StatelessWidget {
  const _TrendsTab({required this.bets});

  final List<Bet> bets;

  @override
  Widget build(BuildContext context) {
    if (bets.isEmpty) {
      return const Center(
        child: Text('No data available', style: TextStyle(fontSize: 16)),
      );
    }

    final sortedBets = List<Bet>.from(bets)
      ..sort((a, b) => a.date.compareTo(b.date));

    final balanceData = <FlSpot>[];
    double cumulative = 0.0;
    for (int i = 0; i < sortedBets.length; i++) {
      cumulative += sortedBets[i].profitUnits;
      balanceData.add(FlSpot(i.toDouble(), cumulative));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Balance Trend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: (sortedBets.length / 5).clamp(
                        1.0,
                        double.infinity,
                      ),
                      getTitlesWidget: (value, meta) {
                        final int idx = value.toInt();
                        if (idx < 0 || idx >= sortedBets.length) {
                          return const SizedBox.shrink();
                        }
                        final DateFormat df = DateFormat('dd/MM');
                        return Text(df.format(sortedBets[idx].date));
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: true),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  LineChartBarData(
                    color: Theme.of(context).colorScheme.primary,
                    isCurved: true,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    spots: balanceData,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
