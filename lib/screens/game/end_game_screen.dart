import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_image.dart';
import '../stats/stats_screen.dart';
import '../../models/role.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';

class EndGameScreen extends StatefulWidget {
  const EndGameScreen({super.key});

  @override
  State<EndGameScreen> createState() => _EndGameScreenState();
}

class _EndGameScreenState extends State<EndGameScreen> {
  bool _recorded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Enregistre le résultat une seule fois, après la première frame, pour
    // éviter d'appeler notifyListeners() pendant un build.
    if (!_recorded) {
      _recorded = true;
      final gp = context.read<GameProvider>();
      final stats = context.read<StatsProvider>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) stats.recordGameResult(gp.state!);
      });
    }
  }

  String _winnerLabel(AppLocalizations loc, Camp? w) {
    switch (w) {
      case null:
        return loc.endGameWinnerNobody;
      case Camp.village:
        return loc.endGameWinnerVillage;
      case Camp.loups:
        return loc.endGameWinnerWolves;
      case Camp.amoureux:
        return loc.endGameWinnerLovers;
      case Camp.seul:
        return loc.endGameWinnerSolo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final state = gp.state!;
    final result = state.result!;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final winners = result.winningPlayerIds.map(state.byId).toList();

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: FitWordsText(loc.endGameTitle, maxLines: 1, minScale: 0.5)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              screenGutter(context), 0, screenGutter(context), 20),
          child: Column(
            children: [
              // Le titre défile avec la liste des joueurs : sur un petit
              // écran, elle garde ainsi presque toute la hauteur.
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 24, bottom: 12),
                  children: [
                    Icon(Icons.emoji_events,
                        size: 72,
                        color: context.readableIcon(AppColors.lantern)),
                    const SizedBox(height: 20),
                    FitWordsText(
                      _winnerLabel(loc, result.winner),
                      style: theme.textTheme.displayMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    for (final p in state.players)
                      Card(
                        child: ListTile(
                          leading: RoleImage(role: p.role, size: 44),
                          title: Text(p.name),
                          subtitle: Text(loc.playerRoleLabel(p)),
                          trailing: winners.contains(p)
                              ? Icon(Icons.star,
                                  color: context.readableIcon(AppColors.lantern))
                              : (p.alive
                                  ? Icon(Icons.favorite,
                                      color:
                                          context.readableIcon(AppColors.forest))
                                  : Icon(Icons.close,
                                      color:
                                          context.readableIcon(AppColors.blood))),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StatsScreen()));
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: Text(loc.endGameViewStatsButton),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    gp.abandonGame();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.home),
                  label: Text(loc.endGameReturnHomeButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
