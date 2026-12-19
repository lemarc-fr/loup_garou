import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';

import '../../models/role.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fill_or_scroll.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/narrator_players_sheet.dart';
import '../../widgets/role_image.dart';
import 'role_selection_screen.dart';

/// Partie avec narrateur : il note la carte de chaque joueur, après avoir
/// distribué de vraies cartes. Sans cartes, le téléphone peut les tirer au
/// sort, puis montrer à chacun son rôle avant de revenir au narrateur.
class NarratorCardsScreen extends StatelessWidget {
  const NarratorCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final config = gp.draftConfig!;
    final cards = gp.draftCards;
    final done = cards.whereType<RoleId>().length;
    final complete = gp.draftCardsComplete;
    final left = gp.draftCardsLeft;
    final tableCards = [
      for (final e in left.entries)
        for (var i = 0; i < e.value; i++) e.key,
    ];

    void start({required bool revealOnPhone}) => gp.confirmNarratorCards(
        context.read<SettingsProvider>().settings,
        revealOnPhone: revealOnPhone);

    final separator = Divider(
      height: 1,
      thickness: 0.5,
      indent: screenGutter(context, regular: 12, compact: 10),
      endIndent: screenGutter(context, regular: 12, compact: 10),
    );

    return Scaffold(
      appBar: AppBar(
        title: FitWordsText(loc.narratorCardsTitle, maxLines: 1, minScale: 0.5),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: loc.narratorCardsClearTooltip,
            onPressed: done > 0 ? gp.clearDraftCards : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  screenGutter(context), 8, screenGutter(context), 4),
              child: Column(
                children: [
                  Text(
                    loc.narratorCardsInstruction,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.moonlight.withValues(alpha: 0.75)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          loc.narratorCardsProgress(done, cards.length),
                          style: theme.textTheme.titleMedium?.copyWith(
                              color: complete
                                  ? context.readable(AppColors.forest)
                                  : null),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: complete ? null : gp.drawMissingDraftCards,
                        icon: const Icon(Icons.casino_outlined),
                        label: Text(loc.narratorCardsDrawButton),
                      ),
                    ],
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
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < cards.length; i++) ...[
                          if (i > 0) separator,
                          _PlayerCardRow(
                            key: ValueKey('narratorCard-$i'),
                            number: i + 1,
                            name: gp.draftNames[i].trim(),
                            card: cards[i],
                            onTap: () => _pickCard(context, i),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (config.hasVoleur) ...[
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.style),
                        title: Text(complete
                            ? loc.narratorCardsTableCards(
                                tableCards.map(loc.roleName).join(', '))
                            : loc.narratorCardsTableHint),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(screenGutter(context, regular: 20),
                  12, screenGutter(context, regular: 20), 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed:
                        complete ? () => start(revealOnPhone: false) : null,
                    child: Text(loc.narratorStartGameButton),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed:
                        complete ? () => start(revealOnPhone: true) : null,
                    child: Text(loc.narratorRevealOnPhoneButton,
                        textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Choix de la carte du joueur [index], parmi celles qui restent.
  void _pickCard(BuildContext context, int index) {
    final gp = context.read<GameProvider>();
    final loc = AppLocalizations.of(context)!;
    final current = gp.draftCards[index];
    final left = gp.draftCardsLeft;
    // Même ordre que la répartition des rôles : les Loups, puis le village.
    final order = [
      ...RoleSelectionScreen.wolvesCamp,
      ...RoleSelectionScreen.villageCamp(withCupidon: true),
      RoleId.simpleVillageois,
    ];
    final roles = [
      for (final role in order)
        if ((gp.draftConfig!.roleCounts[role] ?? 0) > 0) role,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.nightAlt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                loc.narratorCardsPickerTitle(gp.draftNames[index].trim()),
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            for (final role in roles)
              Builder(builder: (_) {
                // Sa propre carte reste disponible pour ce joueur.
                final available =
                    (left[role] ?? 0) + (role == current ? 1 : 0);
                return ListTile(
                  leading: RoleImage(role: role, size: 40),
                  title: Text(loc.roleName(role)),
                  subtitle: Text(loc.narratorCardsLeft(available)),
                  selected: role == current,
                  enabled: available > 0,
                  onTap: () {
                    gp.setDraftCard(index, role);
                    Navigator.of(sheetContext).pop();
                  },
                );
              }),
            if (current != null)
              ListTile(
                leading: const Icon(Icons.backspace_outlined),
                title: Text(loc.narratorCardsRemoveCard),
                onTap: () {
                  gp.setDraftCard(index, null);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _PlayerCardRow extends StatelessWidget {
  final int number;
  final String name;
  final RoleId? card;
  final VoidCallback onTap;

  const _PlayerCardRow({
    super.key,
    required this.number,
    required this.name,
    required this.card,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final card = this.card;
    final muted = AppColors.moonlight.withValues(alpha: 0.6);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: screenGutter(context, regular: 12, compact: 10),
            vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text('$number',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
            ),
            if (card != null)
              RoleImage(role: card, size: 40)
            else
              Icon(Icons.help_outline, size: 40, color: muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium),
                  Text(
                    card != null
                        ? loc.roleName(card)
                        : loc.narratorCardsChoose,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: card != null
                            ? context.readable(card.info.accent)
                            : muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ),
    );
  }
}

/// Partie avec narrateur, quand chacun a découvert son rôle sur le
/// téléphone : le dernier joueur le rend au narrateur, qui vérifie les
/// cartes puis lance la première nuit.
class NarratorHandBackScreen extends StatefulWidget {
  const NarratorHandBackScreen({super.key});

  @override
  State<NarratorHandBackScreen> createState() => _NarratorHandBackScreenState();
}

class _NarratorHandBackScreenState extends State<NarratorHandBackScreen> {
  bool _narratorHasPhone = false;

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    if (!_narratorHasPhone) {
      return Scaffold(
        body: SafeArea(
          child: FillOrScroll(
            padding: EdgeInsets.symmetric(
                horizontal: screenGutter(context, regular: 28), vertical: 24),
            children: [
              const Icon(Icons.record_voice_over,
                  size: 72, color: AppColors.lantern),
              const SizedBox(height: 28),
              FitWordsText(loc.narratorHandBackTitle,
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(loc.narratorHandBackBody,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center),
              const SizedBox(height: 40),
              FilledButton.icon(
                onPressed: () => setState(() => _narratorHasPhone = true),
                icon: const Icon(Icons.check),
                label: Text(loc.narratorHandBackConfirmButton),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: FitWordsText(loc.narratorCardsTitle, maxLines: 1, minScale: 0.5),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(
                    horizontal: screenGutter(context, regular: 16, compact: 10),
                    vertical: 12),
                children: [
                  Text(loc.narratorPlayersIntro,
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  NarratorPlayersList(state: gp.state!),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(screenGutter(context, regular: 20),
                  12, screenGutter(context, regular: 20), 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: gp.startNarratedGame,
                  child: Text(loc.narratorStartNightButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
