import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thiercelieux/main.dart';
import 'package:thiercelieux/screens/settings/game_settings_screen.dart';
import 'package:thiercelieux/screens/stats/stats_screen.dart';

import '../support/app_harness.dart';
import '../support/game_fixtures.dart';
import '../support/ui_game_driver.dart';
import '../support/village_scenario.dart';

/// Le plus petit téléphone visé : 320 points de large (iPhone SE de
/// première génération, ou un iPhone de 375 points en affichage
/// « Agrandi »), avec le texte normal puis avec le plus grand texte que
/// l'app suit (voir maxTextScale).
///
/// Toute la partie à 18 joueurs de [VillageScenario] est jouée : un écran
/// qui déborde fait échouer le test (erreur « RenderFlex overflowed ») ; un
/// bouton poussé hors de l'écran le bloque. Sur chaque écran, aucun mot ne
/// doit être coupé en plein milieu (« Thiercelieu / x ») : c'est vérifié
/// avec les vraies polices de l'app, Cinzel est bien plus large que la
/// police des tests.
void main() {
  setUpAll(configureBundledFonts);

  for (final textScale in [1.0, maxTextScale]) {
    testWidgets('écran de 320 points, texte ×$textScale', (tester) async {
      final app = await AppHarness.start(tester, simulatePhoneScreen: false);
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(GoogleFonts.pendingFonts);
      await tester.pump(const Duration(seconds: 1));

      final cutWords = <String>{};
      void check(String screen) {
        for (final cut in _wordsCutInTwo(tester)) {
          cutWords.add('$screen : $cut');
        }
      }

      check('accueil');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      for (final (name, screen) in [
        ('réglages', const GameSettingsScreen()),
        ('statistiques', const StatsScreen()),
      ]) {
        navigator.push(MaterialPageRoute(builder: (_) => screen));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        check(name);
        navigator.pop();
        await tester.pump(const Duration(seconds: 1));
      }

      final driver = UiGameDriver(
        tester,
        app.game,
        VillageScenarioDecisions(),
        onScreen: (screen) async => check(screen),
      );
      await driver.createGame(
        names: VillageScenario.names,
        roleCounts: {for (final role in VillageScenario.roles) role: 1},
        rig: (s) => rigRoles(s, VillageScenario.roles),
      );
      await driver.playToEnd();
      await tester.pumpAndSettle();
      check('fin de partie');
      expect(find.text(driver.loc.endGameWinnerVillage), findsOneWidget);

      expect(cutWords, isEmpty,
          reason: 'Mots coupés en plein milieu :\n${cutWords.join('\n')}');
    });
  }
}

/// Les textes affichés dont un mot est coupé par un retour à la ligne, au
/// format « Thiercelieu|x ».
List<String> _wordsCutInTwo(WidgetTester tester) {
  final letter = RegExp(r'[\p{L}\p{N}]', unicode: true);
  final cuts = <String>[];
  void visit(RenderObject object) {
    if (object is RenderParagraph && object.hasSize) {
      final text = object.text.toPlainText(includeSemanticsLabels: false);
      double? previousTop;
      for (var i = 0; i < text.length; i++) {
        final boxes = object.getBoxesForSelection(
            TextSelection(baseOffset: i, extentOffset: i + 1));
        if (boxes.isEmpty) continue;
        final top = boxes.first.top;
        if (previousTop != null &&
            top > previousTop + 1 &&
            letter.hasMatch(text[i - 1]) &&
            letter.hasMatch(text[i])) {
          cuts.add('${text.substring(0, i)}|${text.substring(i)}');
        }
        previousTop = top;
      }
    }
    object.visitChildren(visit);
  }

  for (final view in tester.binding.renderViews) {
    visit(view);
  }
  return cuts;
}
