import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import '../models/player.dart';
import 'fit_words_text.dart';
import 'narrator_support.dart';

/// Grille de tuiles-joueurs, utilisée partout où quelqu'un doit "pointer"
/// un joueur : cible de la voyante, victime des loups, vote, etc.
class PlayerGridSelector extends StatelessWidget {
  final List<Player> players;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final Set<String> disabledIds;
  final Set<String> highlightedIds; // ex : amoureux déjà choisis

  const PlayerGridSelector({
    super.key,
    required this.players,
    required this.onSelect,
    this.selectedId,
    this.disabledIds = const {},
    this.highlightedIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Tuiles de hauteur fixe, deux lignes de nom : trois colonnes dès 320
    // points de large, et une partie à 18 joueurs tient presque sur un
    // écran. La hauteur suit l'agrandissement du texte du téléphone.
    final lineHeight = MediaQuery.textScalerOf(context).scale(16) * 1.35;
    // Partie avec narrateur : il tient seul le téléphone, la carte de chaque
    // joueur s'affiche sous son prénom.
    final narrator = isNarratorGame(context);
    final loc = narrator ? AppLocalizations.of(context) : null;
    final roleLineHeight =
        narrator ? MediaQuery.textScalerOf(context).scale(12) * 1.4 + 2 : 0.0;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: players.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 2 * lineHeight + 22 + roleLineHeight,
      ),
      itemBuilder: (context, index) {
        final p = players[index];
        final selected = p.id == selectedId;
        final disabled = disabledIds.contains(p.id);
        final highlighted = highlightedIds.contains(p.id);

        return Material(
          color: selected
              ? theme.colorScheme.primary
              : highlighted
                  ? theme.colorScheme.primary.withValues(alpha: 0.25)
                  : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: disabled ? null : () => onSelect(p.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      selected ? theme.colorScheme.primary : theme.dividerColor,
                  width: selected ? 2 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Opacity(
                opacity: disabled ? 0.35 : 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FitWordsText(
                      p.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      minScale: 0.7,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.25,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? theme.colorScheme.onPrimary : null,
                      ),
                    ),
                    if (loc != null)
                      Text(
                        // Nom court : « Villageois », « Loup Blanc »...
                        loc.roleShortName(p.role),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          height: 1.4,
                          color: (selected
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface)
                              .withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
