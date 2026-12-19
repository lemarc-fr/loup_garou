import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:thiercelieux/models/game_settings.dart';
import 'package:thiercelieux/models/game_state.dart';
import 'package:thiercelieux/models/role.dart';
import 'package:thiercelieux/screens/setup/role_selection_screen.dart';
import 'package:thiercelieux/widgets/narrator_players_sheet.dart';
import 'package:thiercelieux/widgets/narrator_support.dart';
import 'package:thiercelieux/widgets/player_grid_selector.dart';

import '../support/app_harness.dart';
import '../support/engine_runner.dart';
import '../support/game_decisions.dart';
import '../support/random_setup.dart';
import '../support/ui_game_driver.dart';

/// Répartition des rôles par camp, et parties avec un narrateur humain qui
/// garde le téléphone.
void main() {
  AppLocalizations locOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

  Future<void> closeSheet(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(NarratorPlayersSheet))).pop();
    await tester.pumpAndSettle();
  }

  /// Vérifié avant chaque écran d'une partie avec narrateur : le téléphone
  /// ne demande jamais à passer de main en main, aucun écran « rendors-toi »
  /// entre deux rôles, et les phrases à dire n'apparaissent qu'avec leur
  /// réglage. (Le pilote vérifie l'en-tête de chaque écran de rôle.)
  void Function(GameState) narratorChecks(WidgetTester tester) => (s) {
        final loc = locOf(tester);
        expect(find.text(loc.passDeviceConfirmButton), findsNothing,
            reason: 'Le téléphone ne circule pas (${s.phase})');
        expect(s.phase, isNot(GamePhase.nightGoBackToSleep));
        if (!s.settings.narratorShowScript) {
          expect(find.text(loc.narratorSayLabel), findsNothing,
              reason: 'Phrases à dire sans leur réglage (${s.phase})');
        } else if (s.phase == GamePhase.nightIntro) {
          expect(find.text(loc.narratorQuote(loc.narrationNightFalls)),
              findsOneWidget);
        }
      };

  testWidgets('le narrateur note les cartes une à une et mène la partie',
      (tester) async {
    final app = await AppHarness.start(tester, seed: 4);
    late final UiGameDriver driver;
    driver = UiGameDriver(tester, app.game, RandomDecisions(Random(4)),
        beforeStep: narratorChecks(tester));

    const names = [
      'Ana',
      'Bob',
      'Cléo',
      'Dan',
      'Eva',
      'Fred',
      'Gus',
      'Hugo',
      'Inès',
    ];
    const cards = [
      RoleId.cupidon,
      RoleId.loupGarou,
      RoleId.voyante,
      RoleId.sorciere,
      RoleId.loupGarou,
      RoleId.simpleVillageois,
      RoleId.chasseur,
      RoleId.voleur,
      RoleId.simpleVillageois,
    ];
    await driver.createGame(
      names: names,
      roleCounts: {
        RoleId.cupidon: 1,
        RoleId.loupGarou: 2,
        RoleId.voyante: 1,
        RoleId.sorciere: 1,
        RoleId.chasseur: 1,
        RoleId.voleur: 1,
        RoleId.salvateur: 1,
        RoleId.simpleVillageois: 3,
      },
      narrator: true,
      cards: cards,
    );
    final s = app.game.state!;
    final loc = driver.loc;
    expect(s.voleurTableCards,
        unorderedEquals([RoleId.salvateur, RoleId.simpleVillageois]));

    // Aide-mémoire : la carte de chacun et celles du centre.
    await tester.tap(find.byTooltip(loc.narratorCardsTitle));
    await tester.pumpAndSettle();
    expect(find.text(loc.narratorPlayersIntro), findsOneWidget);
    expect(find.text('Hugo'), findsOneWidget);
    expect(find.text(loc.roleName(RoleId.voleur)), findsWidgets);
    await closeSheet(tester);

    // Première nuit : jusqu'au tour de Cupidon.
    while (s.phase != GamePhase.nightCupidon) {
      await driver.step();
    }
    // Un seul écran : le rôle, son joueur et la grille, sans phrase à dire
    // (réglage désactivé par défaut).
    expect(GameSettings().narratorShowScript, isFalse);
    driver.expectNarratorHeader();
    expect(
        find.descendant(
            of: find.byType(NarratorRoleHeader), matching: find.text('Ana')),
        findsOneWidget);
    expect(find.text(loc.narratorSayLabel), findsNothing);
    // La carte de chacun s'affiche sous son prénom.
    expect(
        find.descendant(
            of: find.byType(PlayerGridSelector),
            matching: find.text(loc.roleShortName(RoleId.voyante))),
        findsOneWidget);
    await driver.tapPlayer(s.players[2].id);
    await driver.tapPlayer(s.players[6].id);
    await driver.tapButton(loc.cupidonConfirmButton);

    // Pas d'écran « rendors-toi » : le narrateur réveille lui-même les
    // Amoureux.
    expect(s.phase, GamePhase.nightLoversReveal);
    expect(find.text(loc.narratorLoversInstruction), findsOneWidget);
    expect(find.text('Cléo'), findsWidgets);
    expect(find.text('Gus'), findsWidgets);
    await driver.tapButton(loc.narratorLoversDoneButton);

    await tester.tap(find.byTooltip(loc.narratorCardsTitle));
    await tester.pumpAndSettle();
    expect(find.text(loc.narratorBadgeLover('Gus')), findsOneWidget);
    expect(find.text(loc.narratorBadgeLover('Cléo')), findsOneWidget);
    await closeSheet(tester);

    await driver.playToEnd();
    expectConsistentResult(s);
    await tester.pumpAndSettle();
    // Jamais de vote secret : le narrateur garde le téléphone.
    expect(driver.visited, contains(GamePhase.villageVote));
  });

  testWidgets('phrases à dire : affichées avec leur réglage', (tester) async {
    final settings = GameSettings()..set(SettingId.narratorShowScript, true);
    final app = await AppHarness.start(tester, preferences: {
      'thiercelieux.game_settings.v1': _settingsJson(settings),
    });
    final driver = UiGameDriver(tester, app.game, RandomDecisions(Random(2)),
        beforeStep: narratorChecks(tester));
    await driver.createGame(
      names: const ['Ana', 'Bob', 'Cléo', 'Dan', 'Eva', 'Fred'],
      roleCounts: {
        RoleId.voyante: 1,
        RoleId.loupGarou: 1,
        RoleId.simpleVillageois: 4,
      },
      narrator: true,
      cards: const [
        RoleId.simpleVillageois,
        RoleId.voyante,
        RoleId.simpleVillageois,
        RoleId.loupGarou,
        RoleId.simpleVillageois,
        RoleId.simpleVillageois,
      ],
    );
    final s = app.game.state!;
    final loc = driver.loc;
    expect(s.settings.narratorShowScript, isTrue);

    expect(
        find.text(loc.narratorQuote(loc.narrationNightFalls)), findsOneWidget);
    await driver.step();
    expect(s.phase, GamePhase.nightVoyante);
    final header = find.byType(NarratorRoleHeader);
    expect(
        find.descendant(
            of: header,
            matching: find.text(loc.narratorQuote(loc.narrationWakeVoyante))),
        findsOneWidget);
    await driver.step();
    // D'un rôle au suivant sans écran « rendors-toi » : les deux phrases.
    expect(s.phase, GamePhase.nightLoups);
    for (final line in [loc.narrationSleepVoyante, loc.narrationWakeLoups]) {
      expect(
          find.descendant(
              of: header, matching: find.text(loc.narratorQuote(line))),
          findsOneWidget);
    }
    await driver.playToEnd();
    expectConsistentResult(s);
    await tester.pumpAndSettle();
  });

  // Compositions, réglages et choix au hasard (graine fixe).
  for (final (seed, revealOnPhone) in [(0, false), (33, true), (39, false)]) {
    testWidgets(
        'partie au hasard n°$seed avec narrateur'
        '${revealOnPhone ? ', rôles découverts sur le téléphone' : ''}',
        (tester) async {
      final rng = Random(seed);
      final setup = RandomSetup(rng, minPlayers: 12, maxPlayers: 16);
      final app = await AppHarness.start(
        tester,
        language: seed.isOdd ? 'en' : 'fr',
        seed: seed,
        preferences: {
          'thiercelieux.game_settings.v1': _settingsJson(setup.settings),
        },
      );
      final driver = UiGameDriver(tester, app.game, RandomDecisions(rng),
          beforeStep: narratorChecks(tester));

      await driver.createGame(
        names: setup.names,
        roleCounts: {
          for (final e in setup.config.roleCounts.entries)
            if (e.value > 0) e.key: e.value,
        },
        narrator: true,
        revealOnPhone: revealOnPhone,
      );
      await driver.playToEnd();

      expectConsistentResult(app.game.state!);
      await tester.pumpAndSettle();
      expect(app.stats.stats, hasLength(setup.names.length));
    });
  }

  testWidgets(
      'répartition : une carte par camp, le Loup Blanc et l\'Enfant '
      'Sauvage avec les Loups', (tester) async {
    await AppHarness.start(tester);
    final loc = locOf(tester);
    await tapOnHome(tester, loc.newGameButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.continueButtonLabel));
    await tester.pumpAndSettle();

    Finder campCard(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(Card));
    Finder row(RoleId role) => find.byKey(ValueKey('roleCount-${role.name}'));

    for (final role in RoleSelectionScreen.wolvesCamp) {
      expect(find.descendant(of: campCard(loc.campWolves), matching: row(role)),
          findsOneWidget,
          reason: role.name);
    }
    expect(RoleSelectionScreen.wolvesCamp,
        containsAll([RoleId.loupBlanc, RoleId.enfantSauvage]));

    await tester.scrollUntilVisible(find.text(loc.campVillagers), 200,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first);
    final village = campCard(loc.campVillagers);
    expect(find.descendant(of: village, matching: row(RoleId.voyante)),
        findsOneWidget);
    expect(find.descendant(of: village, matching: row(RoleId.loupBlanc)),
        findsNothing);
    // Une fine ligne entre deux rôles du camp.
    expect(find.descendant(of: village, matching: find.byType(Divider)),
        findsWidgets);
  });
}

String _settingsJson(GameSettings settings) {
  final entries =
      settings.toJson().entries.map((e) => '"${e.key}":${e.value}').join(',');
  return '{$entries}';
}
