import 'package:flutter/material.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../providers/game_provider.dart';
import '../../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';

class NightIntroScreen extends StatelessWidget {
  const NightIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.read<GameProvider>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: FillOrScroll(
          padding: EdgeInsets.symmetric(
              horizontal: screenGutter(context, regular: 28), vertical: 28),
          children: [
            const Icon(Icons.dark_mode, size: 72, color: AppColors.lantern),
            const SizedBox(height: 28),
            FitWordsText(
              gp.state!.night == 1
                  ? loc.nightIntroFirstNight
                  : loc.nightIntroOtherNights(gp.state!.night),
              style: theme.textTheme.displayMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              loc.nightIntroSleepInstruction,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
                onPressed: gp.advanceGeneric,
                child: Text(loc.nightIntroEveryoneAsleepButton)),
          ],
        ),
      ),
    );
  }
}
