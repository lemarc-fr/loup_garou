import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final theme = Theme.of(context);
    final config = gp.draftConfig!;
    final loc = AppLocalizations.of(context)!;
    // Mode "Amoureux tirés au sort" : Cupidon n'est pas proposé, une case
    // à cocher le remplace en tête de liste.
    final randomLoversMode =
        context.watch<SettingsProvider>().randomLoversInsteadOfCupidon;

    final adjustableOrder = [
      // Camp des Loups
      RoleId.loupGarou,
      RoleId.loupBlanc,
      RoleId.infectPereDesLoups,
      RoleId.grandMechantLoup,
      // Camp du Village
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
      if (!randomLoversMode) RoleId.cupidon,
      RoleId.petiteFille,
      RoleId.enfantSauvage,
      RoleId.voleur,
    ];

    final othersSum = config.roleCounts.entries
        .where((e) => e.key != RoleId.simpleVillageois)
        .fold(0, (sum, e) => sum + e.value);
    final remaining = config.expectedTotalCards - othersSum;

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
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                    horizontal: screenGutter(context, regular: 16, compact: 10),
                    vertical: 12),
                itemCount: adjustableOrder.length + (randomLoversMode ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (randomLoversMode) {
                    if (index == 0) {
                      return Card(
                        child: CheckboxListTile(
                          value: config.randomLovers,
                          onChanged: (v) => gp.setRandomLovers(v ?? false),
                          secondary: Icon(Icons.favorite,
                              color: context.readableIcon(AppColors.amethyst)),
                          title: Text(loc.roleSelectionRandomLovers,
                              style: theme.textTheme.titleMedium),
                          subtitle: Text(loc.roleSelectionRandomLoversHint),
                        ),
                      );
                    }
                    index -= 1;
                  }
                  final role = adjustableOrder[index];
                  final count = config.roleCounts[role] ?? 0;
                  return _RoleCountCard(
                    role: role,
                    count: count,
                    onRemove: count > 0
                        ? () {
                            gp.incrementRole(role, by: -1);
                            gp.recomputeVillagers();
                          }
                        : null,
                    onAdd: (role.info.unique && count >= 1)
                        ? null
                        : () {
                            gp.incrementRole(role, by: 1);
                            gp.recomputeVillagers();
                          },
                  );
                },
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

/// Un rôle de la répartition : son nom et le nombre de cartes sur la
/// première ligne, sa description complète en dessous, sur toute la
/// largeur de la carte. Les boutons -/+ ne prennent ainsi la place que
/// d'une ligne, et le nom reste lisible même sur un écran de 320 points.
class _RoleCountCard extends StatelessWidget {
  final RoleId role;
  final int count;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  const _RoleCountCard({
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

    return Card(
      child: Padding(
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
