import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../models/role.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/role_image.dart';
import '../settings/game_settings_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  /// Une carte par camp. Le Loup-Garou Blanc (seul contre tous) et
  /// l'Enfant Sauvage (villageois qui peut rejoindre la meute) sont rangés
  /// avec les Loups : ils se réveillent avec eux, ou peuvent le faire.
  static const wolvesCamp = [
    RoleId.loupGarou,
    RoleId.loupBlanc,
    RoleId.infectPereDesLoups,
    RoleId.grandMechantLoup,
    RoleId.enfantSauvage,
  ];

  /// Les rôles du village. Cupidon n'y figure pas en mode « Amoureux tirés
  /// au sort ».
  static List<RoleId> villageCamp({required bool withCupidon}) => [
        RoleId.voyante,
        RoleId.sorciere,
        RoleId.chasseur,
        RoleId.salvateur,
        RoleId.corbeau,
        RoleId.renard,
        RoleId.jugeBegue,
        RoleId.servanteDevouee,
        RoleId.boucEmissaire,
        RoleId.ancien,
        RoleId.idiotDuVillage,
        RoleId.montreurDours,
        if (withCupidon) RoleId.cupidon,
        RoleId.petiteFille,
        RoleId.voleur,
      ];

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final theme = Theme.of(context);
    final config = gp.draftConfig!;
    final loc = AppLocalizations.of(context)!;
    // Mode "Amoureux tirés au sort" : Cupidon n'est pas proposé, une case
    // à cocher le remplace en tête de liste. Jamais avec un narrateur : il
    // fait jouer un vrai Cupidon.
    final randomLoversMode =
        context.watch<SettingsProvider>().randomLoversInsteadOfCupidon &&
            !gp.draftNarratorMode;

    final othersSum = config.roleCounts.entries
        .where((e) => e.key != RoleId.simpleVillageois)
        .fold(0, (sum, e) => sum + e.value);
    final remaining = config.expectedTotalCards - othersSum;

    void change(RoleId role, int by) {
      gp.incrementRole(role, by: by);
      gp.recomputeVillagers();
    }

    return Scaffold(
      appBar: AppBar(
        title: FitWordsText(loc.roleSelectionTitle, maxLines: 1, minScale: 0.5),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: loc.gameSettingsTooltip,
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GameSettingsScreen()),
              );
              // Le mode de formation des Amoureux a pu changer.
              if (context.mounted) {
                gp.applyLoversMode(
                    randomLoversInsteadOfCupidon: context
                        .read<SettingsProvider>()
                        .randomLoversInsteadOfCupidon);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  screenGutter(context), 8, screenGutter(context), 8),
              child: Column(
                children: [
                  Text(
                    '${loc.roleSelectionPlayerCount(config.playerCount)}'
                        '${config.hasVoleur ? loc.roleSelectionVoleurExtraCards : ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.moonlight.withValues(alpha: 0.7)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  FitWordsText(
                    remaining < 0
                        ? loc.roleSelectionTooManyRoles(remaining.abs())
                        : loc.roleSelectionAutoVillagers(remaining),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: context.readable(
                          remaining < 0 ? AppColors.blood : AppColors.forest),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                    horizontal: screenGutter(context, regular: 16, compact: 10),
                    vertical: 12),
                children: [
                  if (randomLoversMode) ...[
                    Card(
                      child: CheckboxListTile(
                        value: config.randomLovers,
                        onChanged: (v) => gp.setRandomLovers(v ?? false),
                        secondary: Icon(Icons.favorite,
                            color: context.readableIcon(AppColors.amethyst)),
                        title: Text(loc.roleSelectionRandomLovers,
                            style: theme.textTheme.titleMedium),
                        subtitle: Text(loc.roleSelectionRandomLoversHint),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  _CampCard(
                    title: loc.campWolves,
                    icon: Icons.dark_mode,
                    accent: AppColors.blood,
                    roles: wolvesCamp,
                    counts: config.roleCounts,
                    onChange: change,
                  ),
                  const SizedBox(height: 10),
                  _CampCard(
                    title: loc.campVillagers,
                    icon: Icons.cottage_outlined,
                    accent: AppColors.forest,
                    roles: villageCamp(withCupidon: !randomLoversMode),
                    counts: config.roleCounts,
                    // Les Simples Villageois complètent la distribution tout
                    // seuls : ils comptent parmi les cartes du village.
                    extraCards: config.roleCounts[RoleId.simpleVillageois] ?? 0,
                    onChange: change,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(screenGutter(context, regular: 20),
                  12, screenGutter(context, regular: 20), 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: gp.draftConfigValid ? () => gp.goToNames() : null,
                  child: Text(loc.continueButtonLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La carte d'un camp : son nom et son nombre de cartes en en-tête, puis
/// chacun de ses rôles, séparés par une fine ligne horizontale.
class _CampCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<RoleId> roles;
  final Map<RoleId, int> counts;

  /// Cartes du camp absentes de [roles] (les Simples Villageois).
  final int extraCards;
  final void Function(RoleId role, int by) onChange;

  const _CampCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.roles,
    required this.counts,
    required this.onChange,
    this.extraCards = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final narrow = isNarrowScreen(context);
    final readableAccent = context.readable(accent);
    final cards =
        roles.fold(extraCards, (sum, role) => sum + (counts[role] ?? 0));
    final separator = Divider(
      height: 1,
      thickness: 0.5,
      indent: narrow ? 10 : 12,
      endIndent: narrow ? 10 : 12,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: accent.withValues(alpha: 0.16),
            padding: EdgeInsets.fromLTRB(narrow ? 10 : 14, 12, 14, 12),
            child: Row(
              children: [
                Icon(icon, color: context.readableIcon(accent)),
                const SizedBox(width: 10),
                Expanded(
                  child: FitWordsText(
                    title,
                    maxLines: 1,
                    minScale: 0.6,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(color: readableAccent),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  loc.roleSelectionCampCardCount(cards),
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: readableAccent),
                ),
              ],
            ),
          ),
          for (final (i, role) in roles.indexed) ...[
            if (i > 0) separator,
            _RoleCountRow(
              key: ValueKey('roleCount-${role.name}'),
              role: role,
              count: counts[role] ?? 0,
              onRemove:
                  (counts[role] ?? 0) > 0 ? () => onChange(role, -1) : null,
              onAdd: (role.info.unique && (counts[role] ?? 0) >= 1)
                  ? null
                  : () => onChange(role, 1),
            ),
          ],
        ],
      ),
    );
  }
}

/// Un rôle de la répartition : son nom et le nombre de cartes sur la
/// première ligne, sa description complète en dessous, sur toute la
/// largeur de la carte. Les boutons -/+ ne prennent ainsi la place que
/// d'une ligne, et le nom reste lisible même sur un écran de 320 points.
class _RoleCountRow extends StatelessWidget {
  final RoleId role;
  final int count;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  const _RoleCountRow({
    super.key,
    required this.role,
    required this.count,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final narrow = isNarrowScreen(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(narrow ? 10 : 12, 10, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoleImage(role: role, size: narrow ? 40 : 48),
          SizedBox(width: narrow ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  // Le nom est centré sur la hauteur de l'image.
                  constraints: BoxConstraints(minHeight: narrow ? 40 : 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: FitWordsText(
                          loc.roleName(role),
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: narrow ? 16 : 18, height: 1.2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _StepButton(icon: Icons.remove, onPressed: onRemove),
                      SizedBox(
                        width: 28,
                        child: Text('$count',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge),
                      ),
                      _StepButton(icon: Icons.add, onPressed: onAdd),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    loc.roleDescription(role),
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.moonlight.withValues(alpha: 0.72)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(40),
        maximumSize: const Size.square(40),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
