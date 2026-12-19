import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import '../../models/game_state.dart';
import 'package:thiercelieux/l10n/upcoming_step_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../models/role.dart';
import '../../providers/game_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/role_image.dart';
import 'collective_vote_screen.dart';
import 'village_vote_screen.dart';

class DayRevealScreen extends StatelessWidget {
  const DayRevealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final state = gp.state!;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final deaths = state.deathsThisWave.map(state.byId).toList();
    // Le meneur annonce au réveil qui le Corbeau a désigné cette nuit.
    final corbeau = VillageVoteScreen.corbeauNote(state, loc);
    final gutter = screenGutter(context);

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: FitWordsText(loc.dayRevealDayRises(state.day), maxLines: 1, minScale: 0.5)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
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
                    Icon(Icons.wb_sunny,
                        size: 64,
                        color: context.readableIcon(AppColors.lantern)),
                    const SizedBox(height: 16),
                    FitWordsText(
                      deaths.isEmpty
                          ? loc.dayRevealNoDeaths
                          : deaths.length > 1
                              ? loc.dayRevealMultipleDeaths
                              : loc.dayRevealSingleDeath,
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    for (final p in deaths)
                      Card(
                        child: ListTile(
                          leading: RoleImage(role: p.role, size: 48),
                          title: Text(p.name),
                          // Cause de la mort : selon le réglage.
                          subtitle: Text(state.settings.revealDeathCause &&
                                  p.deathCause != null
                              ? '${loc.playerRoleLabel(p)} — ${loc.deathCauseLabel(p.deathCause!)}'
                              : loc.playerRoleLabel(p)),
                        ),
                      ),
                    if (corbeau != null) ...[
                      const SizedBox(height: 12),
                      VoteNoteBox(note: corbeau),
                    ],
                    if (state.hasAliveRole(RoleId.montreurDours)) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.forest.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          gp.montreurDoursGrowls
                              ? loc.montreurDoursGrowlsText
                              : loc.montreurDoursCalmText,
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: gp.confirmDayReveal,
                  child: Text(loc.upcomingStepButton(
                      gp.upcomingStep(origin: FollowUpOrigin.nightDeaths))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
