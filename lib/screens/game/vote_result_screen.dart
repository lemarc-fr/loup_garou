import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import '../../models/game_state.dart';
import 'package:thiercelieux/l10n/upcoming_step_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_image.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';

class VoteResultScreen extends StatelessWidget {
  const VoteResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final state = gp.state!;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final deaths = state.deathsThisWave.map(state.byId).toList();

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: FitWordsText(loc.voteResultTitle, maxLines: 1, minScale: 0.5)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              screenGutter(context), 0, screenGutter(context), 20),
          child: Column(
            children: [
              // Tout ce qui s'annonce défile au besoin ; le bouton reste
              // visible en bas.
              Expanded(
                child: FillOrScroll(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.gavel,
                        size: 64, color: context.readableIcon(AppColors.blood)),
                    const SizedBox(height: 16),
                    FitWordsText(
                      deaths.isEmpty
                          ? loc.voteResultNoDeaths
                          : loc.voteResultVillageHasVoted,
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    // Égalité : comment elle a été réglée.
                    if (state.lastVoteTie case final tie?) ...[
                      const SizedBox(height: 12),
                      Text(
                        switch (tie) {
                          VoteTieRule.boucEmissaire => loc.voteResultTieBouc,
                          VoteTieRule.mayorDecides => loc.voteResultTieMayor,
                          VoteTieRule.nobodyEliminated ||
                          VoteTieRule.runoff =>
                            loc.voteResultTieNobody,
                        },
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 24),
                    for (final p in deaths)
                      Card(
                        child: ListTile(
                          leading: RoleImage(role: p.role, size: 48),
                          title: Text(p.name),
                          subtitle: Text(loc.playerRoleLabel(p)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: gp.confirmVoteResult,
                  // Pas de "La nuit tombe à nouveau" si le vote vient de
                  // terminer la partie, ou si une suite (Chasseur, maire...)
                  // doit encore être jouée.
                  child: Text(loc.upcomingStepButton(
                      gp.upcomingStep(origin: FollowUpOrigin.voteDeaths))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
