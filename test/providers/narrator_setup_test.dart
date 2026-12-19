import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:thiercelieux/models/game_config.dart';
import 'package:thiercelieux/models/game_settings.dart';
import 'package:thiercelieux/models/game_state.dart';
import 'package:thiercelieux/models/role.dart';
import 'package:thiercelieux/providers/game_provider.dart';
import 'package:thiercelieux/services/game_engine.dart';

/// Partie avec narrateur : création de la partie, cartes notées par le
/// narrateur, découverte des rôles sur le téléphone.
void main() {
  late GameProvider gp;

  setUp(() => gp = GameProvider(engine: GameEngine(random: Random(1))));

  /// Assistant mené jusqu'à la saisie des cartes, 6 joueurs : 1 Loup, la
  /// Voyante, Cupidon, le Voleur (2 cartes de plus) et des villageois.
  void setUpToCards() {
    gp.startNewSetup(narrator: true);
    gp.setDraftPlayerCount(6);
    gp.applyLoversMode(randomLoversInsteadOfCupidon: false);
    gp.goToRoleSelection();
    gp.draftConfig!.roleCounts
      ..updateAll((_, __) => 0)
      ..[RoleId.loupGarou] = 1
      ..[RoleId.voyante] = 1
      ..[RoleId.cupidon] = 1
      ..[RoleId.voleur] = 1;
    gp.recomputeVillagers();
    expect(gp.draftConfigValid, isTrue);
    gp.goToNames();
    for (var i = 0; i < 6; i++) {
      gp.setPlayerName(i, 'J$i');
    }
    gp.confirmNamesAndDeal(GameSettings());
  }

  test('après les prénoms, le narrateur note les cartes', () {
    setUpToCards();
    expect(gp.state, isNull);
    expect(gp.setupStep, SetupStep.cards);
    expect(gp.draftCards, List.filled(6, null));
    expect(gp.canGoBackInSetup, isTrue);
    expect(gp.backInSetup(), isTrue);
    expect(gp.setupStep, SetupStep.names);
  });

  test('une carte ne peut pas être donnée plus de fois qu\'il y en a', () {
    setUpToCards();
    gp.setDraftCard(0, RoleId.voyante);
    expect(gp.draftCardsLeft[RoleId.voyante], 0);
    gp.setDraftCard(1, RoleId.voyante);
    expect(gp.draftCardsLeft[RoleId.voyante], -1);
    for (var i = 2; i < 6; i++) {
      gp.setDraftCard(i, RoleId.simpleVillageois);
    }
    expect(gp.draftCardsComplete, isFalse, reason: 'deux Voyantes');
    gp.setDraftCard(1, RoleId.loupGarou);
    expect(gp.draftCardsComplete, isTrue);
  });

  test('tirage au sort : seuls les joueurs sans carte en reçoivent une, '
      'les deux restantes vont au Voleur', () {
    setUpToCards();
    gp.setDraftCard(2, RoleId.cupidon);
    gp.drawMissingDraftCards();
    expect(gp.draftCardsComplete, isTrue);
    expect(gp.draftCards[2], RoleId.cupidon);
    final left = gp.draftCardsLeft.values.fold(0, (a, b) => a + b);
    expect(left, 2);

    final cards = gp.draftCards.cast<RoleId>();
    gp.confirmNarratorCards(GameSettings(), revealOnPhone: false);
    final s = gp.state!;
    expect(s.narratorMode, isTrue);
    expect(s.players.map((p) => p.role), cards);
    expect(s.voleurTableCards, hasLength(2));
    expect(gp.setupStep, SetupStep.done);
    expect(gp.narratorInGame, isTrue);
    expect(s.phase, GamePhase.nightIntro);
  });

  test('découverte des rôles sur le téléphone, puis retour au narrateur', () {
    setUpToCards();
    gp.drawMissingDraftCards();
    gp.confirmNarratorCards(GameSettings(), revealOnPhone: true);
    expect(gp.setupStep, SetupStep.reveal);
    expect(gp.narratorInGame, isFalse, reason: 'le téléphone circule');
    for (var i = 0; i < 6; i++) {
      gp.showRevealCard();
      gp.confirmRevealSeen();
    }
    expect(gp.setupStep, SetupStep.narratorHandBack);
    expect(gp.state!.phase, GamePhase.roleReveal);
    gp.startNarratedGame();
    expect(gp.setupStep, SetupStep.done);
    expect(gp.narratorInGame, isTrue);
    expect(gp.state!.phase, GamePhase.nightIntro);
  });

  test('avec un narrateur, Cupidon reste proposé même en mode « Amoureux '
      'tirés au sort »', () {
    gp.startNewSetup(narrator: true);
    gp.setDraftPlayerCount(10);
    gp.draftConfig!.roleCounts[RoleId.cupidon] = 1;
    gp.recomputeVillagers();
    gp.applyLoversMode(randomLoversInsteadOfCupidon: true);
    expect(gp.draftConfig!.roleCounts[RoleId.cupidon], 1);
    expect(gp.draftConfig!.randomLovers, isFalse);

    // Sans narrateur, le réglage retire Cupidon.
    gp.startNewSetup();
    gp.setDraftPlayerCount(10);
    gp.draftConfig!.roleCounts[RoleId.cupidon] = 1;
    gp.applyLoversMode(randomLoversInsteadOfCupidon: true);
    expect(gp.draftConfig!.roleCounts[RoleId.cupidon], 0);
  });

  test('une nouvelle partie normale oublie le mode narrateur', () {
    setUpToCards();
    gp.startNewSetup();
    expect(gp.draftNarratorMode, isFalse);
    expect(gp.draftCards, isEmpty);
  });

  group('GameEngine.initGame avec les cartes du narrateur', () {
    final engine = GameEngine(random: Random(3));
    final config = GameConfig(playerCount: 4, roleCounts: {
      RoleId.loupGarou: 1,
      RoleId.voleur: 1,
      RoleId.voyante: 1,
      RoleId.simpleVillageois: 3,
    });
    const names = ['A', 'B', 'C', 'D'];

    test('chaque joueur a sa carte, le reste va au centre', () {
      const cards = [
        RoleId.voleur,
        RoleId.simpleVillageois,
        RoleId.loupGarou,
        RoleId.simpleVillageois,
      ];
      final s = engine.initGame(config, names, GameSettings(),
          cards: cards, narratorMode: true);
      expect(s.players.map((p) => p.role), cards);
      expect(s.players.map((p) => p.card), cards);
      expect(s.voleurTableCards,
          unorderedEquals([RoleId.voyante, RoleId.simpleVillageois]));
      expect(s.narratorMode, isTrue);
    });

    test('une carte absente de la composition est refusée', () {
      expect(
          () => engine.initGame(config, names, GameSettings(), cards: const [
                RoleId.loupGarou,
                RoleId.loupGarou,
                RoleId.voleur,
                RoleId.voyante,
              ]),
          throwsArgumentError);
    });

    test('sans cartes, la distribution reste tirée au sort', () {
      final s = engine.initGame(config, names, GameSettings());
      expect(s.narratorMode, isFalse);
      expect(s.players, hasLength(4));
      expect(s.voleurTableCards, hasLength(2));
    });
  });
}
