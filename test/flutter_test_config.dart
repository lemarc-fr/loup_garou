import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thiercelieux/main.dart';
import 'package:thiercelieux/theme/app_theme.dart';

/// Lancé par `flutter test` avant les tests de chaque fichier.
///
/// Les polices de l'app (google_fonts, embarquées dans assets/google_fonts/)
/// se chargent en arrière-plan la première fois que le thème les demande,
/// puis Flutter annonce que les polices ont changé. Sans ce préchargement,
/// cette annonce tombe pendant le premier test de chaque fichier ; s'il est
/// déjà fini, il échoue : « An animation is still running even after the
/// widget tree was disposed ». Chargées ici, une fois, elles sont prêtes dès
/// le premier écran, comme dans l'app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  configureBundledFonts();
  // Le thème est seul à appeler google_fonts : le construire demande
  // toutes les polices de l'app.
  AppTheme.night.textTheme;
  AppTheme.day.textTheme;
  await GoogleFonts.pendingFonts();
  // L'annonce passe par un canal de messages : on la laisse arriver.
  await Future<void>.delayed(Duration.zero);
  await testMain();
}
