import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/bets_repository.dart';
import 'state/bets_provider.dart';
import 'ui/screens/add_bet_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/app_theme.dart';

void main() {
  runApp(const TipCoSportApp());
}

class TipCoSportApp extends StatelessWidget {
  const TipCoSportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BetsProvider(BetsRepository())),
      ],
      child: MaterialApp(
        title: 'Tip & Co Sport',
        theme: AppTheme.buildTheme(),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          '/add': (_) => const AddBetScreen(),
        },
      ),
    );
  }
}
