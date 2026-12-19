import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/game_config.dart';
import '../models/game_progress.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';

class VoteTally {
  final String? winner;
  final List<String> tiedCandidates;
  const VoteTally({this.winner, required this.tiedCandidates});
  bool get isTie => winner == null && tiedCandidates.length > 1;
}

/// Ce qui se passera quand le groupe validera un écran qui déclenche la
/// résolution des suites d'une mort (récapitulatif de la nuit, résultat du
/// vote, perte des pouvoirs...). Sert à libeller le bouton de cet écran :
/// "La nuit tombe à nouveau" n'a aucun sens si la partie vient de se
/// terminer, ou si le Chasseur doit encore tirer.
enum UpcomingStep {
  /// Une condition de victoire est remplie : la partie se termine.
  gameOver,

  /// Une conséquence d'une mort doit encore être jouée (riposte du
  /// Chasseur, succession du maire, Servante Dévouée...).
  followUp,

  /// Le Juge Bègue a demandé que le vote soit rejoué.
  revote,

  /// Fin du vote : la nuit suivante commence.
  nightFalls,

  /// Fin du récapitulatif de la nuit : la journée commence.
  dayStarts,
}

/// Toute la logique de partie vit ici, séparée de l'UI et du provider.
/// Chaque méthode mute le [GameState] passé en paramètre ; c'est au
/// GameProvider d'appeler notifyListeners() ensuite.
///
/// Il n'y a plus de file générique d'actions en attente ("pending
/// actions"). À la place : chaque mort, dans [_applyDeath], pose un flag
/// précis sur le GameState (chasseurRevengeTargetId,
/// mayorSuccessionNeededFor, enfantSauvageTransformedId, ...) et
/// [_resolveFollowUps] regarde ces flags, dans un ordre fixe, pour
/// décider de la prochaine phase — un simple enchaînement de "if", pas de
/// queue générique à maintenir.
class GameEngine {
  /// Hasard de la partie (distribution des cartes, Amoureux tirés au sort,
  /// Petite Fille surprise). Injectable pour rejouer une partie à
  /// l'identique dans les tests.
  final Random _rng;
  static const uuid = Uuid();

  GameEngine({Random? random}) : _rng = random ?? Random();

  /// Le hasard de la partie, pour les tirages faits hors du moteur (cartes
  /// tirées au sort à la demande du narrateur).
  Random get random => _rng;

  // ---------------------------------------------------------------------
  // Initialisation
  // ---------------------------------------------------------------------

  /// [cards] : la carte de chaque joueur (même ordre que [playerNames]),
  /// notée par le narrateur qui a distribué de vraies cartes ; tirées au
  /// sort si null. Les cartes de la composition qui restent vont au centre
  /// de la table, pour le Voleur. [narratorMode] : voir
  /// GameState.narratorMode.
  GameState initGame(
    GameConfig config,
    List<String> playerNames,
    GameSettings settings, {
    List<RoleId>? cards,
    bool narratorMode = false,
  }) {
    final pool = <RoleId>[];
    config.roleCounts.forEach((role, count) {
      for (var i = 0; i < count; i++) {
        pool.add(role);
      }
    });

    final List<RoleId> assignable;
    final List<RoleId> tableCards;
    if (cards != null) {
      if (cards.length != playerNames.length) {
        throw ArgumentError('Une carte par joueur attendue');
      }
      final left = [...pool];
      for (final card in cards) {
        if (!left.remove(card)) {
          throw ArgumentError('Carte absente de la composition : $card');
        }
      }
      assignable = cards;
      tableCards = left;
    } else {
      pool.shuffle(_rng);
      final hasVoleur = config.hasVoleur;
      tableCards = hasVoleur ? pool.sublist(pool.length - 2) : <RoleId>[];
      assignable = hasVoleur ? pool.sublist(0, pool.length - 2) : pool;
    }

    final players = <Player>[
      for (var i = 0; i < playerNames.length; i++)
        Player(id: uuid.v4(), name: playerNames[i], role: assignable[i]),
    ];

    final state = GameState(
      id: uuid.v4(),
      startedAt: DateTime.now(),
      config: config,
      players: players,
      settings: settings.copy(),
      phase: GamePhase.roleReveal,
      narratorMode: narratorMode,
    );
    state.voleurTableCards = tableCards;

    // Amoureux tirés au sort (sans Cupidon) : ils l'apprennent en
    // découvrant leur rôle (voir RoleRevealScreen).
    if (config.randomLovers && players.length >= 2) {
      final shuffled = [...players]..shuffle(_rng);
      _linkLovers(state, shuffled[0].id, shuffled[1].id);
    }
    return state;
  }

  void _linkLovers(GameState s, String playerId1, String playerId2) {
    s.loversIds = [playerId1, playerId2];
    s.byId(playerId1).loverId = playerId2;
    s.byId(playerId2).loverId = playerId1;
  }

  void startFirstNight(GameState s) {
    s.night = 1;
    s.currentWave = 'night';
    _resetNightTempData(s);
    s.salvateurLastProtectedId = null;
    _startRound(s, 'night', 1);
    s.phaseQueue = buildNightQueue(s);
    _seedRoundSteps(s, s.phaseQueue);
    s.phaseIndex = 0;
    _goToPhase(s, s.phaseQueue[0]);
  }

  // ---------------------------------------------------------------------
  // Résumé "live" de la partie (nuits/jours + étapes) — voir game_progress.dart
  // ---------------------------------------------------------------------

  /// Phases purement transitoires, qui ne représentent aucune information
  /// utile pour le résumé (déjà représentées par le titre "Nuit X" / "Jour X",
  /// ou juste un écran neutre "tu peux te rendormir").
  static const _untrackedPhases = {
    GamePhase.nightIntro,
    GamePhase.nightGoBackToSleep,
    GamePhase.nightEnfantSauvageMutation,
    // Secret : l'infection ne doit pas apparaître dans le résumé.
    GamePhase.nightInfectedReveal,
  };

  /// Ajoute un événement public au compte rendu du round en cours.
  void _logEvent(GameState s, RoundEvent event) {
    if (s.rounds.isNotEmpty) s.rounds.last.events.add(event);
  }

  /// Décompte du vote secret qu'on valide (null après un vote collectif).
  Map<String, int>? _takeVoteCounts(GameState s) {
    final counts = s.lastVoteCounts;
    s.lastVoteCounts = null;
    return counts;
  }

  void _startRound(GameState s, String wave, int number) {
    // Referme l'étape "current" laissée en suspens par le round précédent
    // (le dernier rôle de la nuit, le résultat du vote, ...) avant d'en
    // commencer un nouveau.
    if (s.rounds.isNotEmpty) {
      for (final step in s.rounds.last.steps) {
        if (step.status == StepStatus.current) step.status = StepStatus.done;
      }
    }
    s.rounds.add(RoundRecord(wave: wave, number: number));
  }

  /// Pré-remplit le round en cours avec toutes les étapes "à venir" de
  /// [phases] (celle d'une nuit via buildNightQueue, ou d'un jour via
  /// buildDayQueue) — déjà filtrées selon la présence/vivacité des rôles
  /// au moment où le round démarre. Permet d'afficher un résumé "avec les
  /// étapes à venir" plutôt qu'un simple journal du passé.
  void _seedRoundSteps(GameState s, List<GamePhase> phases) {
    if (s.rounds.isEmpty) return;
    final round = s.rounds.last;
    for (final phase in phases) {
      if (_untrackedPhases.contains(phase)) continue;
      round.steps.add(StepRecord(phase, StepStatus.pending));
    }
  }

  /// Change la phase courante ET journalise l'étape dans le round en cours.
  /// - Si [phase] existe déjà comme étape "à venir" (pré-remplie), elle
  ///   passe simplement à "current" à sa place.
  /// - Sinon (suite dynamique déclenchée par une mort : riposte du
  ///   Chasseur, succession du maire, ...), elle est insérée juste après
  ///   l'étape qui vient de se terminer, pas à la fin de la liste.
  /// - endGame referme le round : les étapes encore "pending" ne se
  ///   produiront jamais, elles sont retirées plutôt que laissées en
  ///   attente indéfiniment.
  void _goToPhase(GameState s, GamePhase phase) {
    s.phase = phase;
    if (_untrackedPhases.contains(phase) || s.rounds.isEmpty) return;
    final round = s.rounds.last;

    var insertAt = round.steps.length;
    for (var i = 0; i < round.steps.length; i++) {
      if (round.steps[i].status == StepStatus.current) {
        round.steps[i].status = StepStatus.done;
        insertAt = i + 1;
        break;
      }
    }

    if (phase == GamePhase.endGame) {
      round.steps.removeWhere((st) => st.status == StepStatus.pending);
      round.steps.add(StepRecord(phase, StepStatus.done));
      return;
    }

    final existingIndex = round.steps.indexWhere(
        (st) => st.phase == phase && st.status == StepStatus.pending);
    if (existingIndex != -1) {
      round.steps[existingIndex].status = StepStatus.current;
      return;
    }

    round.steps.insert(insertAt, StepRecord(phase, StepStatus.current));
  }

  /// Journalise une étape de la file de nuit que [advance] saute sans
  /// jamais l'afficher (voir _shouldSkipPhase) — typiquement la Sorcière
  /// quand l'option correspondante l'empêche de jouer. L'étape était déjà
  /// pré-remplie en "pending" : on la fait passer directement à "skipped".
  void _logSkippedPhase(GameState s, GamePhase phase) {
    if (_untrackedPhases.contains(phase) || s.rounds.isEmpty) return;
    final round = s.rounds.last;
    final idx = round.steps.indexWhere(
        (st) => st.phase == phase && st.status == StepStatus.pending);
    if (idx != -1) {
      round.steps[idx].status = StepStatus.skipped;
    } else {
      round.steps.add(StepRecord(phase, StepStatus.skipped));
    }
  }

  // ---------------------------------------------------------------------
  // Construction de la file de nuit
  // ---------------------------------------------------------------------

  /// Construit la file des phases d'une nuit. Après chaque bloc "un rôle
  /// (ou un petit groupe de rôles liés) se réveille et agit", on insère
  /// une transition [GamePhase.nightGoBackToSleep] : un écran neutre,
  /// sans nom ni rôle, qui donne un point de fermeture clair avant que le
  /// téléphone ne parte vers le rôle suivant (lequel reste de toute façon
  /// protégé par son propre PassDeviceGate). Elle n'est PAS ajoutée après
  /// nightIntro (qui est déjà l'écran d'ouverture de la nuit) ni après le
  /// tout dernier bloc si la nuit ne comporte aucun rôle actif.
  ///
  /// Partie avec narrateur : pas de transition, le téléphone ne passe pas.
  /// Le narrateur va d'un écran de rôle au suivant.
  List<GamePhase> buildNightQueue(GameState s) {
    final q = <GamePhase>[GamePhase.nightIntro];

    void addSleep() {
      if (!s.narratorMode) q.add(GamePhase.nightGoBackToSleep);
    }

    if (s.night == 1) {
      if (s.hasAliveRole(RoleId.voleur)) {
        q.add(GamePhase.nightVoleur);
        addSleep();
      }
      if (s.hasAliveRole(RoleId.cupidon)) {
        q.add(GamePhase.nightCupidon);
        addSleep();
        // Pas de "tu peux te rendormir" après : chaque passage de la
        // révélation se termine déjà par "je me rendors".
        q.add(GamePhase.nightLoversReveal);
      }
      if (s.hasAliveRole(RoleId.enfantSauvage)) {
        q.add(GamePhase.nightEnfantSauvage);
        addSleep();
      }
    } else if (s.hasAliveRole(RoleId.enfantSauvage)) {
      // Les nuits suivantes, l'Enfant Sauvage se réveille brièvement pour
      // confirmer qu'il est toujours humain. Si son modèle était mort, sa
      // mutation aurait déjà eu lieu instantanément (voir _applyDeath) et
      // son rôle ne serait plus enfantSauvage — donc hasAliveRole serait
      // déjà faux et cette phase ne serait pas ajoutée.
      q.add(GamePhase.nightEnfantSauvageCheck);
      addSleep();
    }

    if (s.hasAliveRole(RoleId.salvateur)) {
      q.add(GamePhase.nightSalvateur);
      addSleep();
    }
    if (s.hasAliveRole(RoleId.voyante)) {
      q.add(GamePhase.nightVoyante);
      addSleep();
    }
    final mutated = s.tryById(s.enfantSauvageNightMutationId);
    if (mutated != null && mutated.alive && mutated.role == RoleId.loupGarou) {
      q.add(GamePhase.nightEnfantSauvageMutation);
      addSleep();
    }
    if (s.tryById(s.infectedRevealPendingId)?.alive ?? false) {
      q.add(GamePhase.nightInfectedReveal);
      addSleep();
    }
    // Faux tours (réglage) : un rôle vivant qui n'a plus rien à faire est
    // quand même appelé (voir GameState.isFakeTurn).
    final fakeTurns = s.settings.fakeTurnsForPowerlessRoles;

    if (s.wolfPackAwake) {
      q.add(GamePhase.nightLoups);
      // La Petite Fille espionne PENDANT le tour des loups : sa phase se
      // joue donc juste après, une fois la victime des loups connue.
      // if (s.hasAliveRole(RoleId.petiteFille)) q.add(GamePhase.nightPetiteFille);
      if (s.hasAliveRole(RoleId.loupBlanc) && s.night > 1 && s.night.isEven) {
        q.add(GamePhase.nightLoupBlanc);
      }
      if (s.hasAliveRole(RoleId.grandMechantLoup) &&
          (s.wolfPackIntact || fakeTurns)) {
        q.add(GamePhase.nightGrandMechantLoup);
      }
      if (s.hasAliveRole(RoleId.infectPereDesLoups) &&
          (!s.infectPereDesLoupsUsed || fakeTurns)) {
        q.add(GamePhase.nightInfectPereDesLoups);
      }
      // Un seul "tu peux te rendormir" pour tout le bloc des loups (et
      // des rôles qui se réveillent juste après eux) : ces sous-phases
      // s'enchaînent sans qu'on remette tout le monde à dormir entre
      // chacune.
      addSleep();
    }

    if (s.hasAliveRole(RoleId.renard) && (!s.renardPowerLost || fakeTurns)) {
      q.add(GamePhase.nightRenard);
      addSleep();
    }
    if (s.hasAliveRole(RoleId.corbeau)) {
      q.add(GamePhase.nightCorbeau);
      addSleep();
    }

    final sorciereEncorePuissante = !s.sorciereVieUsed || !s.sorciereMortUsed;
    if (s.hasAliveRole(RoleId.sorciere) &&
        (sorciereEncorePuissante || fakeTurns) &&
        s.wolfPackAwake) {
      q.add(GamePhase.nightSorciere);
      addSleep();
    }

    return q;
  }

  /// Construit la file "à venir" d'un jour, dès qu'il commence : le
  /// réveil, éventuellement l'élection du maire (si aucun maire n'est
  /// encore en poste), le débat, éventuellement le Juge Bègue (s'il est
  /// vivant et n'a pas encore utilisé son pouvoir), puis le vote.
  /// Les suites déclenchées par une mort (riposte du Chasseur, succession
  /// du maire, ...) n'en font PAS partie : elles dépendent de qui meurt et
  /// sont insérées dynamiquement par [_goToPhase] au moment où elles
  /// surviennent réellement.
  List<GamePhase> buildDayQueue(GameState s) {
    final q = <GamePhase>[GamePhase.dayReveal];
    if (s.mayorId == null) {
      q.addAll([
        GamePhase.mayorElectionExplain,
        GamePhase.mayorElection,
        GamePhase.mayorReveal,
      ]);
    }
    q.add(GamePhase.debate);
    if (s.hasAliveRole(RoleId.jugeBegue) && !s.jugeBegueUsed) {
      q.add(GamePhase.jugeBegueDecision);
    }
    q.add(GamePhase.villageVote);
    return q;
  }

  void _resetNightTempData(GameState s) {
    s.loupsVictimId = null;
    s.grandMechantLoupSecondVictimId = null;
    s.infectedTonightId = null;
    s.loupBlancVictimId = null;
    s.salvateurLastProtectedId = s.salvateurProtectedId;
    s.salvateurProtectedId = null;
    s.petiteFilleTriedTonight = false;
    s.petiteFilleCaughtTonight = false;
    s.finalNightVictimId = null;
    s.sorciereSavedIdTonight = null;
    s.sorciereKilledIdTonight = null;
    s.renardTargetIds = [];
    s.renardFoundWolfLastQuery = null;
    s.corbeauCursedId = null;
    s.deathsThisWave = [];
  }

  // ---------------------------------------------------------------------
  // Progression générique dans la file de phases de la nuit
  // ---------------------------------------------------------------------

  void advance(GameState s) {
    s.phaseIndex++;
    while (s.phaseIndex < s.phaseQueue.length &&
        _shouldSkipPhase(s, s.phaseQueue[s.phaseIndex])) {
      _logSkippedPhase(s, s.phaseQueue[s.phaseIndex]);
      s.phaseIndex++;
    }
    if (s.phaseIndex < s.phaseQueue.length) {
      _goToPhase(s, s.phaseQueue[s.phaseIndex]);
      return;
    }
    if (s.currentWave == 'night') {
      _finishNight(s);
    }
  }

 /// Avance dans la file du jour à partir de l'index courant, en sautant
  /// les étapes devenues invalides entre-temps (voir _shouldSkipDayPhase) —
  /// contrairement à [advance], ne déclenche jamais la fin de nuit : le
  /// vote du village (dernier de la file) est toujours résolu directement
  /// par resolveVillageVote, pas via cette méthode.
  void _advanceDay(GameState s) {
    while (s.phaseIndex < s.phaseQueue.length &&
        _shouldSkipDayPhase(s, s.phaseQueue[s.phaseIndex])) {
      _logSkippedPhase(s, s.phaseQueue[s.phaseIndex]);
      s.phaseIndex++;
    }
    if (s.phaseIndex < s.phaseQueue.length) {
      _goToPhase(s, s.phaseQueue[s.phaseIndex]);
    }
  }

  void advance2(GameState s) {
    s.phaseIndex++;
    _advanceDay(s);
  }

  bool _shouldSkipPhase(GameState s, GamePhase phase) {
    // Avec les faux tours, la Sorcière empêchée de jouer est appelée quand
    // même (voir GameState.isFakeTurn) : son absence la trahirait.
    if (phase == GamePhase.nightSorciere &&
        !s.settings.fakeTurnsForPowerlessRoles &&
        !s.settings.allowWitchToPlayIfWerewolfDeathCause &&
        s.hasAliveRole(RoleId.sorciere)) {
      final sorciere = s.alivePlayersWithRole(RoleId.sorciere).first;
      return s.finalNightVictimId == sorciere.id;
    }
    return false;
  }

/// Comme [_shouldSkipPhase] mais pour la file du jour : une étape ajoutée
  /// à buildDayQueue() peut devenir invalide entre-temps si un événement
  /// (riposte du Chasseur, ...) change l'état avant qu'on l'atteigne — par
  /// exemple le Juge Bègue meurt avant son tour.
  bool _shouldSkipDayPhase(GameState s, GamePhase phase) {
    if (phase == GamePhase.jugeBegueDecision) {
      return !s.hasAliveRole(RoleId.jugeBegue) || s.jugeBegueUsed;
    }
    return false;
  }

  // ---------------------------------------------------------------------
  // Actions de nuit
  // ---------------------------------------------------------------------

  void resolveVoleur(GameState s, RoleId? chosenTableCard) {
    if (chosenTableCard != null) {
      final voleur = s.alivePlayersWithRole(RoleId.voleur).first;
      final idx = s.voleurTableCards.indexOf(chosenTableCard);
      if (idx != -1) {
        s.voleurTableCards[idx] = RoleId.voleur;
        voleur.role = chosenTableCard;
        voleur.card = chosenTableCard;
        // La file de la nuit a été construite avant l'échange : le rôle
        // pris sur la table (Cupidon, Voyante, Loup-Garou...) joue dès
        // cette nuit si le réglage le permet.
        if (s.settings.voleurPlaysNewRoleFirstNight) _rebuildRestOfNight(s);
      }
    }
    advance(s);
  }

  /// Reconstruit la suite de la nuit en cours après un changement de rôle,
  /// en gardant telles quelles les étapes déjà jouées (jusqu'à l'écran
  /// courant inclus).
  void _rebuildRestOfNight(GameState s) {
    final played = s.phaseQueue.sublist(0, s.phaseIndex + 1);
    final rest = buildNightQueue(s).skip(1).toList(); // sans nightIntro
    s.phaseQueue = [
      ...played,
      if (!s.narratorMode) GamePhase.nightGoBackToSleep,
      ...rest,
    ];
    // Résumé live : les étapes « à venir » pré-remplies ne sont plus les
    // bonnes.
    if (s.rounds.isNotEmpty) {
      s.rounds.last.steps.removeWhere((st) => st.status == StepStatus.pending);
    }
    _seedRoundSteps(s, rest);
  }

  void resolveCupidon(GameState s, String playerId1, String playerId2) {
    _linkLovers(s, playerId1, playerId2);
    advance(s);
  }

  /// Tout le monde est passé par l'écran de révélation des Amoureux.
  void confirmLoversReveal(GameState s) => advance(s);

  /// L'Enfant Sauvage choisit son modèle. On se contente d'écrire l'id de
  /// l'Enfant Sauvage sur le champ [Player.mentorOf] du modèle choisi :
  /// c'est la seule donnée dont [_applyDeath] a besoin pour déclencher la
  /// mutation en Loup-Garou le jour où ce modèle meurt — pas besoin d'une
  /// file d'actions en attente pour ça, juste ce champ et un "if".
  void resolveEnfantSauvageMentor(GameState s, String modelId) {
    final enfant = s.alivePlayersWithRole(RoleId.enfantSauvage).first;
    s.byId(modelId).mentorOf = enfant.id;
    advance(s);
  }

  void resolveSalvateur(GameState s, String protectedId) {
    s.salvateurProtectedId = protectedId;
    advance(s);
  }

  /// Fin d'un faux tour (voir GameState.isFakeTurn) : le rôle appelé n'a
  /// rien fait.
  void confirmFakeTurn(GameState s) => advance(s);

  /// La voyante n'altère aucun état — l'écran affiche juste le rôle en direct.
  void confirmVoyanteDone(GameState s) => advance(s);

  void confirmEnfantSauvageCheck(GameState s) => advance(s);

  void confirmEnfantSauvageNightMutation(GameState s) {
    s.enfantSauvageNightMutationId = null;
    advance(s);
  }

  /// L'infecté a appris en secret qu'il rejoint la meute.
  void confirmInfectedReveal(GameState s) {
    s.infectedRevealPendingId = null;
    advance(s);
  }

  /// [victimId] == null quand les loups n'ont personne à dévorer : il ne
  /// reste que des loups et le réglage leur interdit de s'entre-dévorer.
  void setLoupsVictim(GameState s, String? victimId) {
    s.loupsVictimId = victimId;
    s.finalNightVictimId =
        (victimId == s.salvateurProtectedId) ? null : victimId;
    advance(s);
  }

  /// [tried] = la petite fille a choisi d'entrouvrir les yeux cette nuit.
  /// Se joue après les Loups : si elle se fait surprendre, elle prend la
  /// place de la victime désignée, même si celle-ci avait été protégée
  /// par le Salvateur.
  void resolvePetiteFille(GameState s, {required bool tried}) {
    s.petiteFilleTriedTonight = tried;
    s.petiteFilleCaughtTonight = false;
    if (tried) {
      final caught = _rng.nextDouble() < 0.3; // 30% de risque d'être repérée
      s.petiteFilleCaughtTonight = caught;
      if (caught) {
        final pf = s.alivePlayersWithRole(RoleId.petiteFille).first;
        s.finalNightVictimId = pf.id;
      }
    }
    advance(s);
  }

  /// [targetId] == null si le Loup Blanc choisit de ne pas utiliser son
  /// pouvoir cette nuit-là.
  void resolveLoupBlanc(GameState s, String? targetId) {
    s.loupBlancVictimId = targetId;
    advance(s);
  }

  void resolveGrandMechantLoup(GameState s, String? secondVictimId) {
    s.grandMechantLoupSecondVictimId = secondVictimId;
    advance(s);
  }

  /// Convertit la victime des Loups en Loup-Garou au lieu de la tuer. Une
  /// victime protégée par le Salvateur n'est infectée que si le réglage le
  /// permet ; sinon rien ne se passe et le pouvoir reste disponible.
  void resolveInfectPereDesLoups(GameState s, bool infect) {
    if (infect && !s.infectPereDesLoupsUsed && s.loupsVictimId != null) {
      final victim = s.tryById(s.loupsVictimId);
      final protectedBySalvateur = victim?.id == s.salvateurProtectedId;
      if (victim != null &&
          victim.alive &&
          !s.isWolfPackMember(victim) &&
          (!protectedBySalvateur ||
              s.settings.infectCanInfectProtectedVictim)) {
        s.infectPereDesLoupsUsed = true;
        s.infectedTonightId = victim.id;
        if (s.finalNightVictimId == victim.id) {
          s.finalNightVictimId = null;
        }
      }
    }
    advance(s);
  }

  void resolveRenard(GameState s, List<String> targetIds) {
    s.renardTargetIds = targetIds;
    final foundWolf = s.renardTrioHasWolf(targetIds);
    s.renardFoundWolfLastQuery = foundWolf;
    if (!foundWolf) {
      // Aucun loup dans le trio : le Renard perd définitivement son flair,
      // mais sait que ces trois joueurs sont innocents.
      s.renardPowerLost = true;
    }
    advance(s);
  }

  /// [targetId] == null si le Corbeau ne maudit personne cette nuit.
  void resolveCorbeau(GameState s, String? targetId) {
    s.corbeauCursedId = targetId;
    advance(s);
  }

  void resolveSorciere(
      GameState s, {
        bool useVie = false,
        String? poisonTargetId,
      }) {
    // Elle sauve la victime qu'on lui a montrée ; si le Salvateur la
    // protégeait déjà, la potion est perdue.
    final victim = s.sorciereSeesVictimId;
    if (useVie && !s.sorciereVieUsed && victim != null) {
      s.sorciereVieUsed = true;
      s.sorciereSavedIdTonight = victim;
      if (s.finalNightVictimId == victim) s.finalNightVictimId = null;
    }
    if (poisonTargetId != null && !s.sorciereMortUsed) {
      s.sorciereMortUsed = true;
      s.sorciereKilledIdTonight = poisonTargetId;
    }
    advance(s);
  }

  void resolveRenardCenter(GameState s, String centerId) {
    resolveRenard(s, s.renardTrioAround(centerId));
  }

  // ---------------------------------------------------------------------
  // Fin de nuit → jour
  // ---------------------------------------------------------------------

  void _finishNight(GameState s) {
    if (s.finalNightVictimId != null) {
      _applyDeath(s, s.finalNightVictimId!, DeathCause.devoreParLesLoups);
    }
    // Le Salvateur protège contre toute attaque de loup cette nuit : celle
    // de la meute (déjà écartée dans setLoupsVictim), du Grand Méchant Loup
    // et du Loup-Garou Blanc.
    bool attackable(String? id) => id != null && id != s.salvateurProtectedId;
    if (attackable(s.grandMechantLoupSecondVictimId)) {
      _applyDeath(
          s, s.grandMechantLoupSecondVictimId!, DeathCause.devoreParLesLoups);
    }
    if (attackable(s.loupBlancVictimId)) {
      _applyDeath(s, s.loupBlancVictimId!, DeathCause.tueParLoupBlanc);
    }
    if (s.sorciereKilledIdTonight != null) {
      _applyDeath(s, s.sorciereKilledIdTonight!, DeathCause.potionDeMort);
    }
    final infected = s.tryById(s.infectedTonightId);
    if (infected != null && infected.alive) {
      // Il rejoint la meute, en gardant son rôle ou non (réglage), et
      // l'apprendra en secret au début de la nuit suivante.
      if (s.settings.infectedKeepsPower) {
        infected.infected = true;
      } else {
        infected.formerRole ??= infected.role;
        infected.role = RoleId.loupGarou;
      }
      s.infectedRevealPendingId = infected.id;
    }

    s.currentWave = 'day';
    s.day += 1;
    _startRound(s, 'day', s.day);
    s.phaseQueue = buildDayQueue(s);
    _seedRoundSteps(s, s.phaseQueue);
    s.phaseIndex = 0;
    _goToPhase(s, GamePhase.dayReveal);
  }

  /// À appeler quand le groupe a fini de lire le récapitulatif des morts
  /// de la nuit.
  void confirmDayReveal(GameState s) {
    s.followUpOrigin = FollowUpOrigin.nightDeaths;
    _resolveFollowUps(s);
  }

  void _afterNightDeathsResolved(GameState s) {
    s.deathsThisWave = [];
    s.phaseIndex = 1; // index 0 (dayReveal) déjà affiché ; la file du jour
    // a déjà été entièrement construite dans _finishNight.
    _advanceDay(s);
  }

  // ---------------------------------------------------------------------
  // Suites déclenchées par une mort
  // ---------------------------------------------------------------------

  /// Regarde, dans un ordre fixe, si une conséquence d'une mort est
  /// encore en attente (riposte du Chasseur, succession du maire,
  /// mutation de l'Enfant Sauvage, perte de pouvoirs du village, Servante
  /// Dévouée, Bouc Émissaire, Idiot du Village). S'il y en a une, bascule
  /// sur la phase correspondante et s'arrête là : c'est la méthode de
  /// résolution appelée ensuite par l'UI qui rappellera cette fonction
  /// pour vérifier la suivante. Sinon, poursuit le déroulé normal selon
  /// [GameState.followUpOrigin]. C'est l'unique remplaçant de l'ancienne
  /// file [pendingActions] : pas de queue, juste des flags et des "if".
  void _resolveFollowUps(GameState s) {
    // Le Chasseur tire avant que l'on juge la partie (réglage) : sa balle
    // peut encore en changer l'issue (dernier Loup-Garou abattu...).
    if (_chasseurShootsFirst(s)) {
      _goToPhase(s, GamePhase.chasseurRevange);
      return;
    }
    final result = checkWinCondition(s);
    if (result != null) {
      s.result = result;
      _goToPhase(s, GamePhase.endGame);
      return;
    }
    final followUp = _pendingFollowUpPhase(s);
    if (followUp != null) {
      _goToPhase(s, followUp);
      return;
    }

    switch (s.followUpOrigin) {
      case FollowUpOrigin.nightDeaths:
        _afterNightDeathsResolved(s);
        break;
      case FollowUpOrigin.voteDeaths:
        _afterVoteDeathsResolved(s);
        break;
      case null:
        break;
    }
  }

  /// Première suite d'une mort encore en attente, dans l'ordre fixe de
  /// résolution, ou null s'il n'y en a plus. [except] permet d'ignorer la
  /// suite en cours d'affichage (son flag n'est levé qu'à sa validation).
  GamePhase? _pendingFollowUpPhase(GameState s, {GamePhase? except}) {
    final pending = <GamePhase, bool>{
      GamePhase.chasseurRevange: s.chasseurRevengeTargetId != null,
      GamePhase.successionMaire: s.mayorSuccessionNeededFor != null,
      GamePhase.enfantsauvageReveal: s.enfantSauvageTransformedId != null,
      GamePhase.villagePowerLoss: s.powerLossThisWave.isNotEmpty,
      GamePhase.servanteDevouee: s.servanteDevoueeOfferId != null,
      GamePhase.boucEmissaire: s.boucEmissaireChoiceNeededId != null,
      GamePhase.idiotduvillageCivicRightLoss: s.idiotDuVillageRevealId != null,
    };
    for (final entry in pending.entries) {
      if (entry.value && entry.key != except) return entry.key;
    }
    return null;
  }

  /// Ce qui suivra la validation de l'écran courant (voir [UpcomingStep]),
  /// sans rien modifier à l'état. [origin] : d'où viennent les morts en
  /// cours de résolution — par défaut [GameState.followUpOrigin].
  UpcomingStep upcomingStep(GameState s, {FollowUpOrigin? origin}) {
    // Même ordre que _resolveFollowUps.
    if (_chasseurShootsFirst(s) && s.phase != GamePhase.chasseurRevange) {
      return UpcomingStep.followUp;
    }
    if (checkWinCondition(s) != null) return UpcomingStep.gameOver;
    if (_pendingFollowUpPhase(s, except: s.phase) != null) {
      return UpcomingStep.followUp;
    }
    switch (origin ?? s.followUpOrigin) {
      case FollowUpOrigin.nightDeaths:
        return UpcomingStep.dayStarts;
      case FollowUpOrigin.voteDeaths:
      case null:
        return s.voteReplayPending
            ? UpcomingStep.revote
            : UpcomingStep.nightFalls;
    }
  }

  bool _chasseurShootsFirst(GameState s) =>
      s.chasseurRevengeTargetId != null &&
      s.settings.hunterCanOverturnFinishedGame;

  void resolveChasseurRevenge(GameState s, String targetId) {
    s.chasseurRevengeTargetId = null;
    _applyDeath(s, targetId, DeathCause.vengeanceDuChasseur);
    _resolveFollowUps(s);
  }

  void resolveMayorSuccession(GameState s, String successorId) {
    s.mayorSuccessionNeededFor = null;
    _setMayor(s, successorId);
    _logEvent(s,
        RoundEvent(RoundEventKind.mayorSuccession, playerId: successorId));
    _resolveFollowUps(s);
  }

  /// [GameState.mayorId] et [Player.isMayor] désignent toujours le même
  /// joueur : _applyDeath s'appuie sur isMayor pour lancer la succession.
  void _setMayor(GameState s, String playerId) {
    for (final p in s.players) {
      p.isMayor = p.id == playerId;
    }
    s.mayorId = playerId;
  }

  void confirmEnfantSauvageReveal(GameState s) {
    s.enfantSauvageTransformedId = null;
    s.enfantSauvagePreviousRole = null;
    _resolveFollowUps(s);
  }

  void confirmPowerLossReveal(GameState s) {
    s.powerLossThisWave = [];
    _resolveFollowUps(s);
  }

  void resolveServanteDevouee(GameState s, bool takeRole) {
    final offerId = s.servanteDevoueeOfferId;
    s.servanteDevoueeOfferId = null;
    if (takeRole && offerId != null) {
      final dead = s.tryById(offerId);
      final servante = s.hasAliveRole(RoleId.servanteDevouee)
          ? s.alivePlayersWithRole(RoleId.servanteDevouee).first
          : null;
      if (dead != null && servante != null) {
        servante.role = dead.role;
      }
    }
    _resolveFollowUps(s);
  }

  /// Le Bouc Émissaire, mort à la place des ex aequo, désigne les seuls
  /// joueurs qui pourront voter le lendemain.
  void resolveBoucEmissaireChoice(GameState s, Set<String> allowedVoterIds) {
    s.boucEmissaireChoiceNeededId = null;
    s.boucAllowedVoterIds = {...allowedVoterIds};
    s.boucVoteRestrictionDay = s.day + 1;
    _resolveFollowUps(s);
  }

  void confirmIdiotDuVillageReveal(GameState s) {
    final id = s.idiotDuVillageRevealId;
    s.idiotDuVillageRevealId = null;
    if (id != null) s.disenfranchisedPlayerIds.add(id);
    _resolveFollowUps(s);
  }

  // ---------------------------------------------------------------------
  // Jour
  // ---------------------------------------------------------------------

  void resolveMayorElection(GameState s, String winnerId) {
    _setMayor(s, winnerId);
    _logEvent(
        s,
        RoundEvent(RoundEventKind.mayorElected,
            playerId: winnerId, votes: _takeVoteCounts(s)));
    advance2(s);
  }

  void confirmMayorElectionExplain(GameState s, VoteMode mode) {
    s.voteMode = mode;
    s.lastVoteCounts = null;
    advance2(s);
  }

  void confirmMayorReveal(GameState s) => advance2(s);
  /// Fin du débat : [mode] vaut pour le vote du village qui suit (et pour
  /// son éventuelle reprise demandée par le Juge Bègue).
  void confirmDebate(GameState s, VoteMode mode) {
    s.voteMode = mode;
    s.lastVoteCounts = null;
    advance2(s);
  }

  void resolveJugeBegueDecision(GameState s, bool usePower) {
    if (usePower) {
      s.jugeBegueUsed = true;
      s.voteReplayPending = true;
    }
    advance2(s);
  }

  /// Dépouille un vote secret ([votes] : votant → cible). [candidates] :
  /// joueurs pour qui l'on pouvait voter (les ex aequo lors d'un second
  /// tour), tous si null.
  VoteTally tallyVotes(GameState s, Map<String, String> votes,
      {Iterable<String>? candidates}) {
    final counts = <String, int>{};
    votes.forEach((voterId, targetId) {
      final weight = (s.mayorId != null && voterId == s.mayorId) ? 2 : 1;
      counts[targetId] = (counts[targetId] ?? 0) + weight;
    });
    // Les deux voix du Corbeau ne comptent que pour le vote du village (pas
    // pour l'élection du maire), contre un joueur encore vivant et encore
    // candidat.
    final cursed = s.tryById(s.corbeauCursedId);
    if (s.phase == GamePhase.villageVote &&
        cursed != null &&
        cursed.alive &&
        (candidates == null || candidates.contains(cursed.id))) {
      counts[cursed.id] = (counts[cursed.id] ?? 0) + 2;
    }
    s.lastVoteCounts = Map.fromEntries(
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));
    if (counts.isEmpty) return const VoteTally(tiedCandidates: []);
    final maxVotes = counts.values.reduce(max);
    final tied = counts.entries
        .where((e) => e.value == maxVotes)
        .map((e) => e.key)
        .toList();
    if (tied.length == 1) {
      return VoteTally(winner: tied.first, tiedCandidates: const []);
    }
    return VoteTally(tiedCandidates: tied);
  }

  void resolveVillageVote(GameState s, String eliminatedId) {
    _logEvent(
        s,
        RoundEvent(RoundEventKind.villageVote,
            playerId: eliminatedId, votes: _takeVoteCounts(s)));
    _applyDeath(s, eliminatedId, DeathCause.vote);
    s.lastVoteTie = null;
    s.corbeauCursedId = null; // la malédiction ne vaut que pour ce vote
    _goToPhase(s, GamePhase.voteResult);
  }

  /// Ce qui règle une égalité au vote du village, dans cet ordre : un Bouc
  /// Émissaire vivant est éliminé ; sinon le maire tranche (réglage) ;
  /// sinon personne n'est éliminé (réglage) ; sinon on revote entre les
  /// ex aequo.
  VoteTieRule villageVoteTieRule(GameState s) {
    if (s.hasAliveRole(RoleId.boucEmissaire)) return VoteTieRule.boucEmissaire;
    final mayor = s.tryById(s.mayorId);
    if (s.settings.mayorBreaksTies && mayor != null && mayor.alive) {
      return VoteTieRule.mayorDecides;
    }
    if (s.settings.tieMeansNoElimination) return VoteTieRule.nobodyEliminated;
    return VoteTieRule.runoff;
  }

  /// Le vote du village finit à égalité, réglée selon [villageVoteTieRule]
  /// (un second tour, lui, se rejoue : rien à résoudre ici).
  /// [mayorChoiceId] : l'ex aequo désigné par le maire quand il tranche.
  void resolveVillageVoteTie(GameState s, {String? mayorChoiceId}) {
    final rule = villageVoteTieRule(s);
    final votes = _takeVoteCounts(s);
    switch (rule) {
      case VoteTieRule.boucEmissaire:
        final bouc = s.alivePlayersWithRole(RoleId.boucEmissaire).first;
        _logEvent(
            s,
            RoundEvent(RoundEventKind.villageVote,
                playerId: bouc.id, tieRule: rule, votes: votes));
        _applyDeath(s, bouc.id, DeathCause.vote);
        s.boucEmissaireChoiceNeededId = bouc.id;
      case VoteTieRule.mayorDecides:
        if (mayorChoiceId == null) {
          throw ArgumentError('Le maire doit désigner un ex aequo');
        }
        _logEvent(
            s,
            RoundEvent(RoundEventKind.villageVote,
                playerId: mayorChoiceId, tieRule: rule, votes: votes));
        _applyDeath(s, mayorChoiceId, DeathCause.vote);
      case VoteTieRule.nobodyEliminated:
        _logEvent(
            s,
            RoundEvent(RoundEventKind.nobodyEliminated,
                tieRule: rule, votes: votes));
      case VoteTieRule.runoff:
        throw StateError('Égalité réglée par un second tour');
    }
    s.lastVoteTie = rule;
    s.corbeauCursedId = null;
    _goToPhase(s, GamePhase.voteResult);
  }

  void confirmVoteResult(GameState s) {
    s.followUpOrigin = FollowUpOrigin.voteDeaths;
    _resolveFollowUps(s);
  }

  void _afterVoteDeathsResolved(GameState s) {
    if (s.voteReplayPending) {
      // Pouvoir du Juge Bègue : on revote immédiatement, le même jour. Le
      // premier éliminé a déjà été annoncé : le résultat du second vote ne
      // doit montrer que le sien.
      s.voteReplayPending = false;
      s.deathsThisWave = [];
      s.phaseQueue = [GamePhase.villageVote];
      s.phaseIndex = 0;
      _goToPhase(s, GamePhase.villageVote);
      return;
    }
    _startNextNight(s);
  }

  void _startNextNight(GameState s) {
    s.night += 1;
    s.currentWave = 'night';
    _resetNightTempData(s);
    _startRound(s, 'night', s.night);
    s.phaseQueue = buildNightQueue(s);
    _seedRoundSteps(s, s.phaseQueue);
    s.phaseIndex = 0;
    _goToPhase(s, s.phaseQueue[0]);
  }

  // ---------------------------------------------------------------------
  // Morts en cascade
  // ---------------------------------------------------------------------

  void _applyDeath(GameState s, String playerId, DeathCause cause) {
    final p = s.byId(playerId);
    if (!p.alive) return; // déjà mort (ex. sauvé puis reciblé ailleurs)

    // L'Ancien résiste à une première attaque des Loups-Garous : il
    // survit en silence, sans qu'aucun mort ne soit annoncé cette nuit-là.
    if (p.role == RoleId.ancien &&
        cause == DeathCause.devoreParLesLoups &&
        !s.ancienExtraLifeUsed) {
      s.ancienExtraLifeUsed = true;
      return;
    }

    // L'Idiot du Village survit à un vote : démasqué, il perd son droit
    // de vote mais reste en vie. On s'arrête là pour ce joueur : ce n'est
    // pas une mort. Déjà démasqué, il meurt cette fois si le réglage le veut.
    final idiotAlreadyUnmasked = s.disenfranchisedPlayerIds.contains(p.id);
    if (p.role == RoleId.idiotDuVillage &&
        cause == DeathCause.vote &&
        !(idiotAlreadyUnmasked && s.settings.idiotDiesOnSecondVote)) {
      s.idiotDuVillageRevealId = p.id;
      _logEvent(s, RoundEvent(RoundEventKind.idiotSpared, playerId: p.id));
      return;
    }

    p.alive = false;
    p.deathCause = cause;
    p.deathAtNight = s.currentWave == 'night' ? s.night : null;
    p.deathAtDay = s.currentWave == 'day' ? s.day : null;
    s.deathsThisWave.add(playerId);
    _logEvent(
        s,
        RoundEvent(RoundEventKind.death,
            playerId: p.id, role: p.role, cause: cause));

    // Mort avant d'avoir joué sa suite (abattu par le Chasseur...) : la
    // Servante ne choisira plus, la mutation de l'Enfant Sauvage n'a plus à
    // être annoncée.
    if (p.role == RoleId.servanteDevouee) s.servanteDevoueeOfferId = null;
    if (p.id == s.enfantSauvageTransformedId) {
      s.enfantSauvageTransformedId = null;
      s.enfantSauvagePreviousRole = null;
    }

    // Chagrin d'amour : mort immédiate et inconditionnelle de l'autre
    // Amoureux. Pas besoin d'attendre un tour ou une confirmation : c'est
    // un "if" direct dans la cascade, comme demandé.
    final lover = s.tryById(p.loverId);
    if (lover != null && lover.alive) {
      _applyDeath(s, lover.id, DeathCause.chagrinDAmourCupidon);
    }

    if (p.mentorOf != null) {
      final enfant = s.tryById(p.mentorOf);
      if (enfant != null &&
          enfant.alive &&
          enfant.role == RoleId.enfantSauvage) {
        enfant.formerRole = RoleId.enfantSauvage;
        enfant.role = RoleId.loupGarou;
        if (s.settings.enfantSauvagePublicReveal) {
          s.enfantSauvagePreviousRole = RoleId.enfantSauvage;
          s.enfantSauvageTransformedId = enfant.id; // → écran public
        } else {
          s.enfantSauvageNightMutationId = enfant.id; // → écran de nuit privé
        }
      }
    }

    // Le Chasseur réplique quelle que soit l'heure de sa mort, sauf si le
    // réglage interdit la riposte après un empoisonnement par la
    // Sorcière.
    final blockedByWitchSetting = cause == DeathCause.potionDeMort &&
        !s.settings.allowHunterToShootAfterWitchDeathCause;
    if (p.role == RoleId.chasseur && !blockedByWitchSetting) {
      s.chasseurRevengeTargetId = p.id;
    }

    // Succession du maire, quelle que soit la cause de sa mort.
    if (p.isMayor) {
      p.isMayor = false;
      s.mayorSuccessionNeededFor = p.id;
    }

    // Servante Dévouée : peut reprendre le rôle d'un joueur mort au vote.
    if (cause == DeathCause.vote &&
        p.role != RoleId.servanteDevouee &&
        s.hasAliveRole(RoleId.servanteDevouee)) {
      s.servanteDevoueeOfferId = p.id;
    }

    // Le village a tué l'Ancien par erreur : tous les villageois à pouvoir
    // perdent leur don pour le reste de la partie. Pendu, toujours ;
    // empoisonné par la Sorcière ou abattu par le Chasseur, selon le
    // réglage. (Le Bouc Émissaire, lui, n'a de pouvoir qu'en mourant à la
    // place des ex aequo : voir resolveVillageVoteTie.)
    final killedByVillage = cause == DeathCause.vote ||
        (s.settings.ancienPowerLossByAnyVillager &&
            (cause == DeathCause.potionDeMort ||
                cause == DeathCause.vengeanceDuChasseur));
    if (p.role == RoleId.ancien && killedByVillage) {
      _villageLosesPowers(s);
    }
  }

  void _villageLosesPowers(GameState s) {
    for (final p in s.alivePlayers) {
      if (p.camp == Camp.village && p.role != RoleId.simpleVillageois) {
        s.powerLossThisWave.add(PowerLossEntry(p.id, p.role));
        p.role = RoleId.simpleVillageois;
      }
    }
    // La Servante Dévouée vient de perdre son pouvoir elle aussi : plus
    // personne à qui proposer le rôle du pendu.
    if (!s.hasAliveRole(RoleId.servanteDevouee)) {
      s.servanteDevoueeOfferId = null;
    }
  }

  // ---------------------------------------------------------------------
  // Condition de victoire
  // ---------------------------------------------------------------------

  GameResult? checkWinCondition(GameState s) {
    final alive = s.alivePlayers;

    // Tout le monde est mort la même nuit (la Sorcière empoisonne le dernier
    // loup pendant qu'il la dévore, le Chasseur abat son meurtrier...) :
    // personne ne gagne.
    if (alive.isEmpty) return const GameResult(null, []);

    if (alive.length == 2) {
      final a = alive[0], b = alive[1];
      if (a.loverId == b.id && b.loverId == a.id && a.camp != b.camp) {
        return GameResult(Camp.amoureux, [a.id, b.id]);
      }
    }

    // Le Loup-Garou Blanc gagne seul s'il est le dernier survivant.
    if (alive.length == 1 && alive.first.role == RoleId.loupBlanc) {
      return GameResult(Camp.seul, [alive.first.id]);
    }

    final wolves = alive.where((p) => p.camp == Camp.loups).length;
    final others = alive
        .where((p) => p.camp != Camp.loups && p.role != RoleId.loupBlanc)
        .length;

    if (wolves == 0) {
      // Le village ne gagne qu'une fois le Loup-Garou Blanc mort lui aussi :
      // tant qu'il vit, il continue de dévorer (voir wolfPackAwake).
      if (s.hasAliveRole(RoleId.loupBlanc)) return null;
      return GameResult(Camp.village, alive.map((p) => p.id).toList());
    }
    // Les loups gagnent en étant strictement plus nombreux que les autres —
    // sauf si le Loup-Garou Blanc, encore en vie, doit rester seul
    // (réglage) : la partie continue.
    if (wolves > others) {
      if (s.hasAliveRole(RoleId.loupBlanc) &&
          s.settings.loupBlancMustBeLastSurvivor) {
        return null;
      }
      return GameResult(
        Camp.loups,
        alive.where((p) => p.camp == Camp.loups).map((p) => p.id).toList(),
      );
    }
    return null;
  }
}