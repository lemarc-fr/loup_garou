import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';

import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'role_image.dart';

/// Ouvre l'aide-mémoire du narrateur : la carte de chaque joueur et ce que
/// le village ignore (Amoureux, infecté, modèle de l'Enfant Sauvage...).
/// Fond "nuit", comme le résumé de la partie.
void showNarratorPlayersSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.nightAlt,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) =>
        Theme(data: AppTheme.night, child: const NarratorPlayersSheet()),
  );
}

class NarratorPlayersSheet extends StatelessWidget {
  const NarratorPlayersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>().state!;
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              const Icon(Icons.badge_outlined, color: AppColors.lantern),
              const SizedBox(width: 10),
              Expanded(
                child: Text(loc.narratorCardsTitle,
                    style: theme.textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(loc.narratorPlayersIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          NarratorPlayersList(state: state),
        ],
      ),
    );
  }
}

/// La carte de chaque joueur, dans l'ordre de la table, avec ce que seul le
/// narrateur sait. Une colonne, à placer dans une zone qui défile.
class NarratorPlayersList extends StatelessWidget {
  final GameState state;

  const NarratorPlayersList({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final table = state.voleurTableCards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in state.players) _PlayerRow(player: p, state: state),
        if (table.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                for (final card in table) ...[
                  RoleImage(role: card, size: 32),
                  const SizedBox(width: 6),
                ],
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    loc.narratorCardsTableCards(
                        table.map(loc.roleName).join(', ')),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final Player player;
  final GameState state;

  const _PlayerRow({required this.player, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final p = player;
    final dead = !p.alive;
    final accent = AppColors.readableOn(p.role.info.accent, AppColors.nightAlt);
    final image = RoleImage(role: p.role, size: 44);
    final lover = state.tryById(p.loverId);
    final wildChild = state.tryById(p.mentorOf);
    final lastProtected =
        state.salvateurProtectedId ?? state.salvateurLastProtectedId;

    final badges = <_Badge>[
      if (dead)
        _Badge(
          Icons.close,
          p.deathCause == null
              ? loc.narratorBadgeDead
              : loc.deathCauseLabel(p.deathCause!),
          AppColors.blood,
        ),
      if (p.isMayor)
        _Badge(Icons.workspace_premium, loc.narratorBadgeMayor,
            AppColors.lantern),
      if (lover != null)
        _Badge(Icons.favorite, loc.narratorBadgeLover(lover.name),
            AppColors.amethyst),
      if (p.infected)
        _Badge(Icons.coronavirus, loc.narratorBadgeInfected, AppColors.blood),
      if (wildChild != null)
        _Badge(Icons.child_care, loc.narratorBadgeWildChildModel(wildChild.name),
            AppColors.forest),
      if (p.alive && lastProtected == p.id)
        _Badge(Icons.shield, loc.narratorBadgeProtected, AppColors.forest),
      if (p.alive && state.corbeauCursedId == p.id)
        _Badge(Icons.campaign, loc.narratorBadgeCursed, AppColors.amethyst),
      if (p.alive && state.disenfranchisedPlayerIds.contains(p.id))
        _Badge(Icons.do_not_disturb_on, loc.narratorBadgeNoVote,
            AppColors.moonlight),
    ];

    final roleDetail = p.formerRole != null
        ? loc.narratorFormerRole(loc.roleName(p.formerRole!))
        : p.card != p.role
            ? loc.narratorCardLabel(loc.roleName(p.card))
            : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.night.withValues(alpha: dead ? 0.3 : 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.nightLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          dead ? Opacity(opacity: 0.4, child: image) : image,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: dead ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  roleDetail == null
                      ? loc.roleName(p.role)
                      : '${loc.roleName(p.role)} · $roleDetail',
                  style: theme.textTheme.bodyMedium?.copyWith(color: accent),
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 4, children: badges),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    final readable = AppColors.readableOn(color, AppColors.nightAlt);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: readable),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: readable),
            ),
          ),
        ],
      ),
    );
  }
}
