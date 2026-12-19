import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../models/role.dart';
import '../../providers/game_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm.dart';
import '../game_flow_screen.dart';
import '../settings/game_settings_screen.dart';
import '../stats/stats_screen.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/night_scene.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: NightScene(horizon: 0.62)),
          SafeArea(
            // Défile au lieu de déborder sur un très petit écran (ou avec un
            // grand texte) ; sinon le titre reste en haut et les boutons en
            // bas, la lune et le loup visibles entre les deux.
            child: FillOrScroll(
              padding: EdgeInsets.symmetric(
                  horizontal: screenGutter(context, regular: 28)),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 24),
                    FitWordsText(loc.appTitle,
                        maxLines: 1,
                        style: theme.textTheme.displayLarge?.copyWith(
                          shadows: [
                            Shadow(
                                blurRadius: 16,
                                color: Colors.black.withValues(alpha: 0.6))
                          ],
                        ),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    FitWordsText(loc.homeSubtitle,
                        maxLines: 1,
                        minScale: 0.6,
                        style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.moonlight.withValues(alpha: 0.8)),
                        textAlign: TextAlign.center),
                  ],
                ),
                // La lune et le loup restent visibles ici.
                const SizedBox(height: 32),
                Column(
                  children: [
                    if (gameProvider.hasActiveGame) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const GameFlowScreen()),
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(loc.resumeGameButton),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _newGame(context, narrator: false),
                          icon: const Icon(Icons.refresh),
                          label: Text(loc.newGameButton),
                        ),
                      ),
                    ] else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _newGame(context, narrator: false),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(loc.newGameButton),
                        ),
                      ),
                    const SizedBox(height: 12),
                    // Un narrateur humain mène la partie, le téléphone
                    // l'aide (voir GameState.narratorMode).
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _newGame(context, narrator: true),
                        icon: const Icon(Icons.record_voice_over_outlined),
                        label: Text(loc.narratorGameButton),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const StatsScreen())),
                        icon: const Icon(Icons.bar_chart),
                        label: Text(loc.statsButton),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const GameSettingsScreen())),
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(loc.gameSettingsButton),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => _showRulesSheet(context),
                      icon: const Icon(Icons.menu_book, size: 18),
                      label: Text(loc.gameRulesButton),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Une nouvelle partie démarre toujours au choix du nombre de joueurs,
  /// même si une création avait été abandonnée en cours de route. Une
  /// partie en cours est d'abord abandonnée, après confirmation.
  /// [narrator] : partie menée par un narrateur humain.
  Future<void> _newGame(BuildContext context, {required bool narrator}) async {
    final gameProvider = context.read<GameProvider>();
    if (gameProvider.hasActiveGame) {
      final loc = AppLocalizations.of(context)!;
      final ok = await confirmAction(
        context,
        title: loc.abandonGameDialogTitle,
        message: loc.abandonGameDialogMessage,
        confirmLabel: loc.abandonGameConfirmLabel,
        destructive: true,
      );
      if (!ok) return;
    }
    gameProvider.startNewSetup(narrator: narrator);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameFlowScreen()),
    );
  }

  void _showRulesSheet(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.nightAlt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          children: [
            Text(loc.gameRulesRolesTitle,
                style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 16),
            for (final role in RoleId.values) ...[
              Text(loc.roleName(role),
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      color: AppColors.readableOn(
                          role.info.accent, AppColors.nightAlt))),
              const SizedBox(height: 4),
              Text(loc.roleDescription(role),
                  style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}
