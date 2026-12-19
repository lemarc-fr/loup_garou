import 'package:flutter/foundation.dart';
import '../models/game_config.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';
import '../services/game_engine.dart';

/// Étape de l'assistant de création de partie, avant qu'un [GameState] existe.
///
/// Partie avec narrateur : [cards] (le narrateur note la carte de chaque
/// joueur) suit [names] ; si les joueurs découvrent leur rôle sur le
/// téléphone ([reveal]), [narratorHandBack] le rend ensuite au narrateur.
enum SetupStep { playerCount, roles, names, cards, reveal, narratorHandBack, done }

class GameProvider extends ChangeNotifier {
  final GameEngine engine;

  /// [engine] : remplaçable dans les tests (hasard contrôlé).
  GameProvider({GameEngine? engine}) : engine = engine ?? GameEngine();

  // --- Assistant de création (setup) ---
  SetupStep setupStep = SetupStep.playerCount;
  int draftPlayerCount = 8;
  GameConfig? draftConfig;
  List<String> draftNames = [];
  int revealIndex = 0; // index du joueur en cours de découverte de rôle
  bool revealCardVisible = false;

  /// Partie menée par un narrateur humain (voir GameState.narratorMode).
  bool draftNarratorMode = false;

  /// Partie avec narrateur : la carte notée pour chaque joueur (même ordre
  /// que [draftNames]), null tant qu'elle n'est pas notée.
  List<RoleId?> draftCards = [];

  // --- Partie en cours ---
  GameState? state;

  // --- Sélection en cours du Renard : il désigne trois joueurs d'un coup,
  // mais l'UI (PlayerGridSelector) ne renvoie qu'un id à la fois. On
  // accumule donc ici, un tap = ajoute/retire, jusqu'à en avoir trois.
  final List<String> renardDraftSelection = [];

  bool get hasActiveGame => state != null;

  // ---------------------------------------------------------------------
  // Setup : nombre de joueurs
  // ---------------------------------------------------------------------

  /// Fixe le nombre de joueurs. La répartition des rôles déjà ajustée est
  /// conservée si le nombre ne change pas (retour arrière depuis la
  /// sélection des rôles), sinon on repart de la répartition suggérée.
  void setDraftPlayerCount(int count) {
    draftPlayerCount = count;
    if (draftConfig == null || draftConfig!.playerCount != count) {
      draftConfig = GameConfig(playerCount: count);
    }
    notifyListeners();
  }

  void goToRoleSelection() {
    draftConfig ??= GameConfig(playerCount: draftPlayerCount);
    setupStep = SetupStep.roles;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Setup : sélection des rôles
  // ---------------------------------------------------------------------

  void setRoleCount(RoleId role, int count) {
    if (draftConfig == null) return;
    draftConfig!.roleCounts[role] = count.clamp(0, 99);
    notifyListeners();
  }

  void incrementRole(RoleId role, {int by = 1}) {
    if (draftConfig == null) return;
    final current = draftConfig!.roleCounts[role] ?? 0;
    final cap = role.info.unique ? 1 : 99;
    final next = (current + by).clamp(0, cap);
    draftConfig!.roleCounts[role] = next;
    notifyListeners();
  }

  /// Recalcule le nombre de Simples Villageois pour compléter la
  /// distribution avec les rôles choisis.
  void recomputeVillagers() {
    final config = draftConfig;
    if (config == null) return;
    final othersSum = config.roleCounts.entries
        .where((e) => e.key != RoleId.simpleVillageois)
        .fold(0, (sum, e) => sum + e.value);
    final remaining = config.expectedTotalCards - othersSum;
    config.roleCounts[RoleId.simpleVillageois] = remaining.clamp(0, 999);
    notifyListeners();
  }

  /// Aligne la configuration en cours sur le mode de formation des
  /// Amoureux choisi dans les réglages : en mode "Amoureux tirés au sort",
  /// Cupidon n'est pas proposé (sa carte est retirée) ; en mode Cupidon,
  /// pas de tirage au sort.
  void applyLoversMode({required bool randomLoversInsteadOfCupidon}) {
    final config = draftConfig;
    if (config == null) return;
    // Avec un narrateur, un vrai Cupidon désigne les Amoureux.
    if (randomLoversInsteadOfCupidon && !draftNarratorMode) {
      if ((config.roleCounts[RoleId.cupidon] ?? 0) > 0) {
        config.roleCounts[RoleId.cupidon] = 0;
        recomputeVillagers();
      }
    } else {
      config.randomLovers = false;
    }
    notifyListeners();
  }

  void setRandomLovers(bool value) {
    if (draftConfig == null) return;
    draftConfig!.randomLovers = value;
    notifyListeners();
  }

  bool get draftConfigValid => draftConfig?.isValid ?? false;

  void goToNames() {
    // On garde les prénoms déjà saisis (retour arrière depuis la saisie
    // des prénoms vers la sélection des rôles).
    final previous = draftNames;
    draftNames = List.generate(draftConfig!.cardsForPlayers,
        (i) => i < previous.length ? previous[i] : '');
    setupStep = SetupStep.names;
    notifyListeners();
  }

  /// Retour à l'étape précédente de l'assistant de création : cartes
  /// (partie avec narrateur) → prénoms → sélection des rôles → nombre de
  /// joueurs. Renvoie false s'il n'y a pas d'étape précédente (on quitte
  /// alors l'assistant vers l'accueil).
  bool backInSetup() {
    if (state != null) return false;
    switch (setupStep) {
      case SetupStep.cards:
        setupStep = SetupStep.names;
      case SetupStep.names:
        setupStep = SetupStep.roles;
      case SetupStep.roles:
        setupStep = SetupStep.playerCount;
      case SetupStep.playerCount:
      case SetupStep.reveal:
      case SetupStep.narratorHandBack:
      case SetupStep.done:
        return false;
    }
    notifyListeners();
    return true;
  }

  /// Vrai si l'assistant de création a une étape précédente vers laquelle
  /// revenir (voir [backInSetup]).
  bool get canGoBackInSetup =>
      state == null &&
      (setupStep == SetupStep.roles ||
          setupStep == SetupStep.names ||
          setupStep == SetupStep.cards);

  // ---------------------------------------------------------------------
  // Setup : prénoms
  // ---------------------------------------------------------------------

  void setPlayerName(int index, String name) {
    if (index < 0 || index >= draftNames.length) return;
    draftNames[index] = name;
    notifyListeners();
  }

  bool get namesValid =>
      draftNames.length == draftConfig!.cardsForPlayers &&
          draftNames.every((n) => n.trim().isNotEmpty) &&
          draftNames.map((n) => n.trim().toLowerCase()).toSet().length ==
              draftNames.length;

  /// Distribue les rôles au hasard, puis chacun découvre le sien. Avec un
  /// narrateur, passe plutôt à l'étape où il note la carte de chaque
  /// joueur (voir [confirmNarratorCards]).
  void confirmNamesAndDeal(GameSettings settings) {
    if (draftNarratorMode) {
      // Cartes déjà notées gardées après un retour arrière vers les
      // prénoms, tant que la composition n'a pas changé.
      final previous = draftCards;
      draftCards = List.generate(draftNames.length,
          (i) => i < previous.length ? previous[i] : null);
      if (!_draftCardsFitConfig) {
        draftCards = List.filled(draftNames.length, null);
      }
      setupStep = SetupStep.cards;
      notifyListeners();
      return;
    }
    state = engine.initGame(
      draftConfig!,
      draftNames.map((n) => n.trim()).toList(),
      settings,
    );
    setupStep = SetupStep.reveal;
    revealIndex = 0;
    revealCardVisible = false;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Setup : cartes notées par le narrateur
  // ---------------------------------------------------------------------

  /// Cartes de la composition qui ne sont encore attribuées à personne.
  /// Avec le Voleur, les deux qui restent à la fin vont au centre de la
  /// table.
  Map<RoleId, int> get draftCardsLeft {
    final left = <RoleId, int>{
      for (final e in draftConfig!.roleCounts.entries)
        if (e.value > 0) e.key: e.value,
    };
    for (final card in draftCards.whereType<RoleId>()) {
      left[card] = (left[card] ?? 0) - 1;
    }
    return left;
  }

  bool get _draftCardsFitConfig =>
      draftCardsLeft.values.every((count) => count >= 0);

  /// Vrai quand chaque joueur a une carte, prise dans la composition.
  bool get draftCardsComplete =>
      draftCards.isNotEmpty &&
      draftCards.every((c) => c != null) &&
      _draftCardsFitConfig;

  /// Note la carte du joueur [index] (null : l'efface).
  void setDraftCard(int index, RoleId? card) {
    if (index < 0 || index >= draftCards.length) return;
    draftCards[index] = card;
    notifyListeners();
  }

  void clearDraftCards() {
    draftCards = List.filled(draftCards.length, null);
    notifyListeners();
  }

  /// Tire au sort les cartes des joueurs qui n'en ont pas encore, parmi
  /// celles qui restent (sans vraies cartes, ou pour finir la saisie).
  void drawMissingDraftCards() {
    final pool = <RoleId>[
      for (final e in draftCardsLeft.entries)
        for (var i = 0; i < e.value; i++) e.key,
    ]..shuffle(engine.random);
    for (var i = 0; i < draftCards.length && pool.isNotEmpty; i++) {
      draftCards[i] ??= pool.removeLast();
    }
    notifyListeners();
  }

  /// Crée la partie avec les cartes notées. [revealOnPhone] : chaque
  /// joueur découvre d'abord son rôle sur le téléphone (cartes tirées au
  /// sort par le téléphone), puis le rend au narrateur.
  void confirmNarratorCards(GameSettings settings,
      {required bool revealOnPhone}) {
    if (!draftCardsComplete) return;
    state = engine.initGame(
      draftConfig!,
      draftNames.map((n) => n.trim()).toList(),
      settings,
      cards: draftCards.cast<RoleId>(),
      narratorMode: true,
    );
    revealIndex = 0;
    revealCardVisible = false;
    if (revealOnPhone) {
      setupStep = SetupStep.reveal;
    } else {
      setupStep = SetupStep.done;
      engine.startFirstNight(state!);
    }
    notifyListeners();
  }

  /// Le narrateur a repris le téléphone : la première nuit commence.
  void startNarratedGame() {
    if (state == null || setupStep != SetupStep.narratorHandBack) return;
    setupStep = SetupStep.done;
    engine.startFirstNight(state!);
    notifyListeners();
  }

  /// Vrai pendant une partie avec narrateur : c'est lui qui tient le
  /// téléphone, rien n'a besoin d'être caché à l'écran.
  bool get narratorInGame =>
      (state?.narratorMode ?? false) && setupStep == SetupStep.done;

  // ---------------------------------------------------------------------
  // Setup : révélation des rôles (un joueur à la fois, écran passé de main en main)
  // ---------------------------------------------------------------------

  void showRevealCard() {
    revealCardVisible = true;
    notifyListeners();
  }

  void confirmRevealSeen() {
    revealCardVisible = false;
    if (revealIndex < state!.players.length - 1) {
      revealIndex++;
    } else if (state!.narratorMode) {
      setupStep = SetupStep.narratorHandBack;
    } else {
      setupStep = SetupStep.done;
      engine.startFirstNight(state!);
    }
    notifyListeners();
  }

  /// Recommence tout depuis le début (retour à l'accueil).
  void abandonGame() => startNewSetup();

  // ---------------------------------------------------------------------
  // Réglages changés en cours de partie
  // ---------------------------------------------------------------------

  /// Appelé quand une règle change pendant la partie : compte le
  /// changement et ne le reporte sur la partie que pour les options
  /// [GameSettingDefinition.liveInGame] (les autres attendent la suivante).
  void applySettingChange(SettingId id, bool value) {
    final s = state;
    if (s == null) return;
    s.settingsChangeCount++;
    final def = kGameSettingDefinitions.firstWhere((d) => d.id == id);
    if (def.liveInGame) s.settings.set(id, value);
    notifyListeners();
  }

  /// Ouvre l'assistant de création d'une nouvelle partie à sa première
  /// étape (nombre de joueurs), même si une création précédente avait été
  /// interrompue en cours de route (ex. à la sélection des rôles). Le
  /// dernier nombre de joueurs choisi reste proposé par défaut.
  /// [narrator] : partie menée par un narrateur humain.
  void startNewSetup({bool narrator = false}) {
    state = null;
    setupStep = SetupStep.playerCount;
    draftConfig = null;
    draftNames = [];
    draftNarratorMode = narrator;
    draftCards = [];
    revealIndex = 0;
    revealCardVisible = false;
    renardDraftSelection.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Actions de nuit — délèguent au moteur puis notifient
  // ---------------------------------------------------------------------

  void resolveVoleur(RoleId? chosen) {
    engine.resolveVoleur(state!, chosen);
    notifyListeners();
  }

  void resolveCupidon(String id1, String id2) {
    engine.resolveCupidon(state!, id1, id2);
    notifyListeners();
  }

  void confirmLoversReveal() {
    engine.confirmLoversReveal(state!);
    notifyListeners();
  }

  void setEnfantSauvageMentor(String modelId) {
    engine.resolveEnfantSauvageMentor(state!, modelId);
    notifyListeners();
  }

  void setSalvateurTarget(String protectedId) {
    engine.resolveSalvateur(state!, protectedId);
    notifyListeners();
  }

  void confirmVoyanteDone() {
    engine.confirmVoyanteDone(state!);
    notifyListeners();
  }

  /// [victimId] == null : aucune victime possible (voir LoupsScreen).
  void setLoupsVictim(String? victimId) {
    engine.setLoupsVictim(state!, victimId);
    notifyListeners();
  }

  void resolvePetiteFille({required bool tried}) {
    engine.resolvePetiteFille(state!, tried: tried);
    notifyListeners();
  }

  /// [targetId] == null si le Loup Blanc renonce à utiliser son pouvoir
  /// cette nuit-là.
  void setLoupBlancVictim(String? targetId) {
    engine.resolveLoupBlanc(state!, targetId);
    notifyListeners();
  }

  /// [secondVictimId] == null si le Grand Méchant Loup renonce à sa
  /// seconde victime cette nuit-là.
  void resolveGrandMechantLoup(String? secondVictimId) {
    engine.resolveGrandMechantLoup(state!, secondVictimId);
    notifyListeners();
  }

  void setInfectPereDesLoups(bool infect) {
    engine.resolveInfectPereDesLoups(state!, infect);
    notifyListeners();
  }

  /// Le Renard désigne trois joueurs d'un coup. Chaque appel ajoute ou
  /// retire [id] de la sélection en cours ; dès que trois joueurs sont
  /// choisis, le pouvoir est résolu automatiquement et on avance de phase.
  void setRenardTarget(String centerId) {
    engine.resolveRenardCenter(state!, centerId);
    notifyListeners();
  }

  /// Nombre de Loups-Garous trouvés parmi les trois dernières cibles du
  /// Renard, à afficher tant que la nuit n'est pas terminée.
  int get wolvesFoundByRenard {
    final s = state;
    if (s == null) return 0;
    return s.renardTargetIds.where((id) {
      final p = s.tryById(id);
      return p != null && p.camp == Camp.loups;
    }).length;
  }

  /// [targetId] == null si le Corbeau ne maudit personne cette nuit.
  void setCorbeauVictim(String? targetId) {
    engine.resolveCorbeau(state!, targetId);
    notifyListeners();
  }

  void resolveSorciere({bool useVie = false, String? poisonTargetId}) {
    engine.resolveSorciere(state!,
        useVie: useVie, poisonTargetId: poisonTargetId);
    notifyListeners();
  }

  /// Le Montreur d'Ours n'a aucune action à jouer : son résultat se lit
  /// directement sur l'état. Exposé ici pour éviter à l'UI de dépendre de
  /// GameState directement.
  bool get montreurDoursGrowls => state?.montreurDoursGrowls ?? false;

  /// Fin d'un faux tour (voir GameState.isFakeTurn).
  void confirmFakeTurn() {
    engine.confirmFakeTurn(state!);
    notifyListeners();
  }

  void advanceGeneric() {
    engine.advance(state!);
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Suites déclenchées par une mort
  // ---------------------------------------------------------------------
  // Il n'y a plus de file générique d'actions en attente côté moteur :
  // chaque flag (chasseurRevengeTargetId, mayorSuccessionNeededFor, ...)
  // a maintenant sa propre méthode de résolution dédiée dans GameEngine.

  void setHunterTarget(String targetId) {
    engine.resolveChasseurRevenge(state!, targetId);
    notifyListeners();
  }

  void resolveMayorSuccession(String successorId) {
    engine.resolveMayorSuccession(state!, successorId);
    notifyListeners();
  }

  void confirmEnfantSauvageReveal() {
    engine.confirmEnfantSauvageReveal(state!);
    notifyListeners();
  }

  void confirmPowerLossReveal() {
    engine.confirmPowerLossReveal(state!);
    notifyListeners();
  }

  /// Joueur dont le rôle est proposé à la Servante Dévouée (celui qui
  /// vient d'être éliminé par le vote), pour affichage côté écran.
  Player? get servanteDevoueeOfferedPlayer =>
      state?.tryById(state!.servanteDevoueeOfferId);

  void setServanteDevoueeChoice(bool takeRole) {
    engine.resolveServanteDevouee(state!, takeRole);
    notifyListeners();
  }

  /// Les seuls joueurs qui pourront voter demain, désignés par le Bouc
  /// Émissaire.
  void setBoucEmissaireVoters(Set<String> allowedVoterIds) {
    engine.resolveBoucEmissaireChoice(state!, allowedVoterIds);
    notifyListeners();
  }

  void confirmIdiotDuVillageReveal() {
    engine.confirmIdiotDuVillageReveal(state!);
    notifyListeners();
  }

  void confirmEnfantSauvageCheck() {
    engine.confirmEnfantSauvageCheck(state!);
    notifyListeners();
  }

  void confirmEnfantSauvageNightMutation() {
    engine.confirmEnfantSauvageNightMutation(state!);
    notifyListeners();
  }

  void confirmInfectedReveal() {
    engine.confirmInfectedReveal(state!);
    notifyListeners();
  }


  // ---------------------------------------------------------------------
  // Jour
  // ---------------------------------------------------------------------

  void confirmDayReveal() {
    engine.confirmDayReveal(state!);
    notifyListeners();
  }

  void resolveMayorElection(String winnerId) {
    engine.resolveMayorElection(state!, winnerId);
    notifyListeners();
  }

  void confirmMayorElectionExplain(VoteMode mode) {
    engine.confirmMayorElectionExplain(state!, mode);
    notifyListeners();
  }

  void confirmMayorReveal() {
    engine.confirmMayorReveal(state!);
    notifyListeners();
  }

  void confirmDebate(VoteMode mode) {
    engine.confirmDebate(state!, mode);
    notifyListeners();
  }

  /// [usePower] : le Juge Bègue décide (ou non) que le vote du village
  /// sera rejoué immédiatement. Ce n'est pas un choix de joueur.
  void resolveJugeBegueDecision(bool usePower) {
    engine.resolveJugeBegueDecision(state!, usePower);
    notifyListeners();
  }

  VoteTally tallyVotes(Map<String, String> votes,
          {Iterable<String>? candidates}) =>
      engine.tallyVotes(state!, votes, candidates: candidates);

  void resolveVillageVote(String eliminatedId) {
    engine.resolveVillageVote(state!, eliminatedId);
    notifyListeners();
  }

  /// Ce qui règle une égalité au vote du village (Bouc, maire...).
  VoteTieRule get villageVoteTieRule => engine.villageVoteTieRule(state!);

  /// Égalité au vote du village. [mayorChoiceId] : l'ex aequo désigné par
  /// le maire quand c'est lui qui tranche.
  void resolveVillageVoteTie({String? mayorChoiceId}) {
    engine.resolveVillageVoteTie(state!, mayorChoiceId: mayorChoiceId);
    notifyListeners();
  }

  /// Ce qui suivra la validation de l'écran courant, pour libeller son
  /// bouton (voir [UpcomingStep]).
  UpcomingStep upcomingStep({FollowUpOrigin? origin}) =>
      engine.upcomingStep(state!, origin: origin);

  void confirmVoteResult() {
    engine.confirmVoteResult(state!);
    notifyListeners();
  }
}