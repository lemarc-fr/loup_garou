import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import '../models/game_state.dart' show VoteMode;
import 'narrator_support.dart';

/// Choix du mode de vote, affiché juste avant un vote (élection du maire,
/// vote du village) : à main levée (tout le monde vote en même temps, le
/// résultat est saisi une fois) ou en secret (le téléphone passe de main en
/// main). Deux boutons pleine largeur : leur libellé suffit à les
/// distinguer, et ils tiennent sur les écrans les plus étroits.
class VoteModeChooser extends StatelessWidget {
  final ValueChanged<VoteMode> onChosen;

  const VoteModeChooser({super.key, required this.onChosen});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // Même taille de texte et même hauteur que le bouton plein : les deux
    // choix se valent.
    final secretStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      textStyle: Theme.of(context)
          .elevatedButtonTheme
          .style
          ?.textStyle
          ?.resolve(const {}),
    );

    // Partie avec narrateur : il garde le téléphone, la table vote à main
    // levée et il saisit le résultat.
    final narrator = isNarratorGame(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () => onChosen(VoteMode.collective),
          icon: const Icon(Icons.front_hand_outlined),
          label: Text(loc.voteModeCollectiveButton),
        ),
        if (!narrator) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: secretStyle,
            onPressed: () => onChosen(VoteMode.secret),
            icon: const Icon(Icons.lock_outline),
            label: Text(loc.voteModeSecretButton),
          ),
        ],
      ],
    );
  }
}
