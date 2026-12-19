import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';
import '../providers/game_provider.dart';
import '../services/narration_script.dart';
import '../theme/app_theme.dart';
import 'narration_host.dart';
import 'role_image.dart';

// Partie avec narrateur (voir GameState.narratorMode) : un meneur de jeu
// humain garde le téléphone. Les écrans lui montrent ce qu'il doit dire et
// qui il doit réveiller, au lieu de faire passer le téléphone.

/// Vrai pendant une partie avec narrateur (voir GameProvider.narratorInGame).
/// Faux hors d'une partie (écran affiché seul dans un test...).
bool isNarratorGame(BuildContext context) =>
    Provider.of<GameProvider?>(context, listen: false)?.narratorInGame ?? false;

/// Texte d'une phrase du narrateur, dans la langue de l'app (le même que
/// celui de son fichier audio).
String narrationCueText(AppLocalizations loc, NarrationCue cue) =>
    switch (cue) {
      NarrationCue.nightFalls => loc.narrationNightFalls,
      NarrationCue.dayBreaks => loc.narrationDayBreaks,
      // Version téléphone (« le téléphone va faire le tour ») : le narrateur
      // a sa propre phrase, voir LoversRevealScreen.
      NarrationCue.loversReveal => loc.narratorLoversScript,
      NarrationCue.wakeVoleur => loc.narrationWakeVoleur,
      NarrationCue.sleepVoleur => loc.narrationSleepVoleur,
      NarrationCue.wakeCupidon => loc.narrationWakeCupidon,
      NarrationCue.sleepCupidon => loc.narrationSleepCupidon,
      NarrationCue.wakeEnfantSauvage => loc.narrationWakeEnfantSauvage,
      NarrationCue.sleepEnfantSauvage => loc.narrationSleepEnfantSauvage,
      NarrationCue.wakeSalvateur => loc.narrationWakeSalvateur,
      NarrationCue.sleepSalvateur => loc.narrationSleepSalvateur,
      NarrationCue.wakeVoyante => loc.narrationWakeVoyante,
      NarrationCue.sleepVoyante => loc.narrationSleepVoyante,
      NarrationCue.wakeLoups => loc.narrationWakeLoups,
      NarrationCue.sleepLoups => loc.narrationSleepLoups,
      NarrationCue.wakeLoupBlanc => loc.narrationWakeLoupBlanc,
      NarrationCue.sleepLoupBlanc => loc.narrationSleepLoupBlanc,
      NarrationCue.wakeGrandMechantLoup => loc.narrationWakeGrandMechantLoup,
      NarrationCue.sleepGrandMechantLoup => loc.narrationSleepGrandMechantLoup,
      NarrationCue.wakeInfectPereDesLoups =>
        loc.narrationWakeInfectPereDesLoups,
      NarrationCue.sleepInfectPereDesLoups =>
        loc.narrationSleepInfectPereDesLoups,
      NarrationCue.wakeRenard => loc.narrationWakeRenard,
      NarrationCue.sleepRenard => loc.narrationSleepRenard,
      NarrationCue.wakeCorbeau => loc.narrationWakeCorbeau,
      NarrationCue.sleepCorbeau => loc.narrationSleepCorbeau,
      NarrationCue.wakeSorciere => loc.narrationWakeSorciere,
      NarrationCue.sleepSorciere => loc.narrationSleepSorciere,
    };

/// Les phrases à dire pour l'étape en cours : celles que le téléphone lirait
/// lui-même sans narrateur (voir NarrationScript), par exemple « Les
/// Loups-Garous se rendorment. » puis « Le Loup-Garou Blanc se réveille. »
/// Vide sauf si le réglage « Phrases à dire » est activé : le narrateur
/// sait ce qu'il fait (voir SettingId.narratorShowScript).
List<String> narratorLines(BuildContext context) {
  final state = Provider.of<GameProvider?>(context, listen: false)?.state;
  if (!(state?.settings.narratorShowScript ?? false)) return const [];
  final loc = AppLocalizations.of(context)!;
  final actions = CurrentNarration.of(context) ?? const <SoundAction>[];
  return [
    for (final action in actions)
      if (action is SpeakCue) narrationCueText(loc, action.cue),
  ];
}

/// Les joueurs que le narrateur réveille pour l'étape [phase] (vide si
/// personne en particulier).
List<Player> narratorPlayersFor(GameState s, GamePhase phase) {
  List<Player> withRole(RoleId role) => s.alivePlayersWithRole(role);
  List<Player> only(String? id) {
    final p = s.tryById(id);
    return p == null ? const [] : [p];
  }

  return switch (phase) {
    GamePhase.nightVoleur => withRole(RoleId.voleur),
    GamePhase.nightCupidon => withRole(RoleId.cupidon),
    GamePhase.nightLoversReveal => [
        for (final id in s.loversIds) ...only(id),
      ],
    GamePhase.nightEnfantSauvage ||
    GamePhase.nightEnfantSauvageCheck =>
      withRole(RoleId.enfantSauvage),
    GamePhase.nightEnfantSauvageMutation =>
      only(s.enfantSauvageNightMutationId),
    GamePhase.nightInfectedReveal => only(s.infectedRevealPendingId),
    GamePhase.nightSalvateur => withRole(RoleId.salvateur),
    GamePhase.nightVoyante => withRole(RoleId.voyante),
    GamePhase.nightLoups => s.aliveWolfPack,
    GamePhase.nightPetiteFille => withRole(RoleId.petiteFille),
    GamePhase.nightLoupBlanc => withRole(RoleId.loupBlanc),
    GamePhase.nightGrandMechantLoup => withRole(RoleId.grandMechantLoup),
    GamePhase.nightInfectPereDesLoups => withRole(RoleId.infectPereDesLoups),
    GamePhase.nightRenard => withRole(RoleId.renard),
    GamePhase.nightCorbeau => withRole(RoleId.corbeau),
    GamePhase.nightSorciere => withRole(RoleId.sorciere),
    GamePhase.chasseurRevange => only(s.chasseurRevengeTargetId),
    GamePhase.servanteDevouee => withRole(RoleId.servanteDevouee),
    GamePhase.jugeBegueDecision => withRole(RoleId.jugeBegue),
    // Il vient d'être éliminé : il choisit quand même qui votera demain.
    GamePhase.boucEmissaire => [
        for (final p in s.players)
          if (p.role == RoleId.boucEmissaire) p,
      ],
    _ => const [],
  };
}

/// Le rôle appelé à l'étape [phase] d'une partie avec narrateur : il ouvre
/// l'en-tête de l'écran (voir NarratorRoleHeader). Null pour une étape
/// publique, ou dont l'écran est à montrer à un joueur (voir
/// RoleScreenFrame.showTo).
RoleId? narratorRoleFor(GamePhase phase) => switch (phase) {
      GamePhase.nightVoleur => RoleId.voleur,
      GamePhase.nightCupidon => RoleId.cupidon,
      GamePhase.nightEnfantSauvage => RoleId.enfantSauvage,
      GamePhase.nightSalvateur => RoleId.salvateur,
      GamePhase.nightVoyante => RoleId.voyante,
      GamePhase.nightLoups => RoleId.loupGarou,
      GamePhase.nightPetiteFille => RoleId.petiteFille,
      GamePhase.nightLoupBlanc => RoleId.loupBlanc,
      GamePhase.nightGrandMechantLoup => RoleId.grandMechantLoup,
      GamePhase.nightInfectPereDesLoups => RoleId.infectPereDesLoups,
      GamePhase.nightRenard => RoleId.renard,
      GamePhase.nightCorbeau => RoleId.corbeau,
      GamePhase.nightSorciere => RoleId.sorciere,
      GamePhase.chasseurRevange => RoleId.chasseur,
      GamePhase.servanteDevouee => RoleId.servanteDevouee,
      GamePhase.jugeBegueDecision => RoleId.jugeBegue,
      GamePhase.boucEmissaire => RoleId.boucEmissaire,
      _ => null,
    };

/// En-tête d'un écran de rôle d'une partie avec narrateur (voir
/// RoleScreenFrame) : le rôle appelé et les joueurs qui l'ont, ceux qu'il
/// réveille ; puis, si le réglage le demande, les phrases à dire.
class NarratorRoleHeader extends StatelessWidget {
  final RoleId role;
  final Color accent;

  const NarratorRoleHeader(
      {super.key, required this.role, required this.accent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final state = context.read<GameProvider>().state!;
    final players = narratorPlayersFor(state, state.phase);
    final lines = narratorLines(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              RoleImage(role: role, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: players.isEmpty
                    ? Text(loc.narratorNobody,
                        style: theme.textTheme.bodyMedium)
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final p in players)
                            Chip(
                              // La carte de chacun quand elle diffère du
                              // rôle appelé (Loup Blanc parmi les loups...).
                              avatar: p.role == role
                                  ? null
                                  : RoleImage(role: p.role, size: 22),
                              label: Text(p.name),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        if (lines.isNotEmpty) ...[
          const SizedBox(height: 10),
          NarratorScriptCard(lines: lines, accent: accent),
        ],
      ],
    );
  }
}

/// Bandeau d'un écran de résultat d'une partie avec narrateur : il tourne
/// le téléphone vers [to] (un rôle ou un joueur), qui lit le résultat.
class NarratorShowBanner extends StatelessWidget {
  final String to;
  final Color accent;

  const NarratorShowBanner({super.key, required this.to, required this.accent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.visibility, color: context.readableIcon(accent)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(loc.narratorShowTo(to),
                style: theme.textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

/// Bulle « À dire » : les phrases que le narrateur prononce à voix haute.
/// Rien n'est affiché sans phrase.
class NarratorScriptCard extends StatelessWidget {
  final List<String> lines;
  final Color accent;

  const NarratorScriptCard({
    super.key,
    required this.lines,
    this.accent = AppColors.lantern,
  });

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.record_voice_over, color: context.readableIcon(accent)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.narratorSayLabel,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: context.readable(accent))),
                for (final line in lines) ...[
                  const SizedBox(height: 4),
                  Text(
                    loc.narratorQuote(line),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontStyle: FontStyle.italic, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Les joueurs concernés par une étape, avec leur carte : le narrateur sait
/// qui doit ouvrir les yeux.
class NarratorPlayerChips extends StatelessWidget {
  final List<Player> players;

  const NarratorPlayerChips({super.key, required this.players});

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(loc.narratorConcernedPlayers(players.length),
            style: theme.textTheme.labelLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in players)
              Chip(
                avatar: RoleImage(role: p.role, size: 24),
                label: Text(p.name),
              ),
          ],
        ),
      ],
    );
  }
}
