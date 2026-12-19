import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';

class PlayerCountScreen extends StatefulWidget {
  const PlayerCountScreen({super.key});

  @override
  State<PlayerCountScreen> createState() => _PlayerCountScreenState();
}

class _PlayerCountScreenState extends State<PlayerCountScreen> {
  late int _count;

  @override
  void initState() {
    super.initState();
    final gp = context.read<GameProvider>();
    _count = gp.draftPlayerCount;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gp = context.read<GameProvider>();
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
          title: FitWordsText(
              gp.draftNarratorMode ? loc.narratorGameTitle : loc.newGameTitle,
              maxLines: 1,
              minScale: 0.5)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenGutter(context)),
          child: Column(
            children: [
              Expanded(
                child: FillOrScroll(
                  children: [
                    FitWordsText(loc.playerCountHowMany,
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      loc.playerCountRangeDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.moonlight.withValues(alpha: 0.7)),
                      textAlign: TextAlign.center,
                    ),
                    if (gp.draftNarratorMode) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.lantern.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.lantern.withValues(alpha: 0.45)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.record_voice_over,
                                color: context.readableIcon(AppColors.lantern)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(loc.narratorModeExplanation,
                                  style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed:
                              _count > 5 ? () => setState(() => _count--) : null,
                          icon: const Icon(Icons.remove),
                          iconSize: 28,
                        ),
                        Container(
                          width: 110,
                          alignment: Alignment.center,
                          child: Text('$_count', style: theme.textTheme.displayLarge),
                        ),
                        IconButton.filledTonal(
                          onPressed:
                              _count < 24 ? () => setState(() => _count++) : null,
                          icon: const Icon(Icons.add),
                          iconSize: 28,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    gp.setDraftPlayerCount(_count);
                    gp.applyLoversMode(
                        randomLoversInsteadOfCupidon: context
                            .read<SettingsProvider>()
                            .randomLoversInsteadOfCupidon);
                    gp.goToRoleSelection();
                  },
                  child: Text(loc.continueButtonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
