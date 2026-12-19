import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/vote_mode_chooser.dart';
import 'collective_vote_screen.dart';
import 'village_vote_screen.dart';

class DebateScreen extends StatelessWidget {
  const DebateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.read<GameProvider>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final corbeau = VillageVoteScreen.corbeauNote(gp.state!, loc);
    final gutter = screenGutter(context, regular: 28);

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: FitWordsText(loc.debateTitle, maxLines: 1, minScale: 0.5)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FillOrScroll(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    Icon(Icons.forum,
                        size: 72,
                        color: context.readableIcon(AppColors.forest)),
                    const SizedBox(height: 24),
                    FitWordsText(
                      loc.debateVillageDebates,
                      style: theme.textTheme.displayMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      loc.debateInstruction,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    // Le village débat en connaissant la cible du Corbeau.
                    if (corbeau != null) ...[
                      const SizedBox(height: 20),
                      VoteNoteBox(note: corbeau),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Le débat se termine par le choix du mode de vote du village.
              VoteModeChooser(onChosen: gp.confirmDebate),
            ],
          ),
        ),
      ),
    );
  }
}
