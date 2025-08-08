import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/bet.dart';
import '../../state/bets_provider.dart';
import '../widgets/header_banner.dart';
import '../widgets/filters_bar.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<BetsProvider>().load());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BetsProvider>();
    final items = provider.bets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tip & Co Sport'),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const StatisticsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: const HeaderBanner()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _KpiCard(
                        title: 'ROI',
                        value: provider.roi * 100,
                        suffix: '%',
                      ),
                      _KpiCard(
                        title: 'WinRate',
                        value: provider.winRate * 100,
                        suffix: '%',
                      ),
                      _KpiCard(
                        title: 'Balance',
                        value: provider.totalProfitUnits,
                        suffix: 'u',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _KpiCard(
                        title: 'Staked',
                        value: provider.totalStaked,
                        suffix: 'u',
                      ),
                      _KpiCard(
                        title: 'Avg Odds',
                        value: provider.averageOdds,
                        suffix: '',
                      ),
                      _KpiCard(
                        title: 'Tips',
                        value: provider.totalBets.toDouble(),
                        suffix: '',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const FiltersBar(),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.sports_soccer, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No tips yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Add your first tip to start tracking',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final bet = items[index];
                return Dismissible(
                  key: ValueKey(bet.id),
                  background: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade700,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 16),
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                    ),
                  ),
                  onDismissed: (_) => provider.deleteBet(bet.id),
                  child: _BetTile(bet: bet),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Tip'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.suffix,
  });

  final String title;
  final double value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${value.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              if (suffix.isNotEmpty)
                Text(
                  suffix,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BetTile extends StatelessWidget {
  const _BetTile({required this.bet});

  final Bet bet;

  @override
  Widget build(BuildContext context) {
    final DateFormat df = DateFormat('dd MMM yyyy');
    final bool isWin = bet.outcome == BetOutcome.win;
    final Color color = isWin ? Colors.greenAccent : Colors.redAccent;

    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isWin ? Icons.trending_up : Icons.trending_down,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          bet.event,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${df.format(bet.date)} • Odds ${bet.odds.toStringAsFixed(2)} • Stake ${bet.stake.toStringAsFixed(2)}u',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.6)),
          ),
          child: Text(
            isWin
                ? 'WIN +${((bet.odds - 1) * bet.stake).toStringAsFixed(2)}u'
                : 'LOSS -${bet.stake.toStringAsFixed(2)}u',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
