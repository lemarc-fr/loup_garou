import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Une colonne qui occupe toute la hauteur disponible quand son contenu y
/// tient — les enfants sont alors répartis selon [mainAxisAlignment]
/// (centrés, ou écartés vers le haut et le bas) — et qui défile sinon.
///
/// Remplace un `Column` avec des `Spacer` : sur un petit téléphone, ou avec
/// un grand texte, l'écran défile au lieu de déborder. Comme dans toute
/// zone qui défile, les enfants ne peuvent pas être des `Expanded` ou des
/// `Spacer` : on joue sur [mainAxisAlignment] (par exemple
/// `spaceBetween` avec un bloc en haut et un bloc en bas).
class FillOrScroll extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final EdgeInsets padding;

  const FillOrScroll({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          // Le corps d'un Scaffold reçoit une largeur libre : sans minWidth,
          // la colonne prend la largeur de son plus large enfant et se colle
          // à gauche quand les textes sont courts.
          constraints: BoxConstraints(
            minWidth: math.max(0, constraints.maxWidth - padding.horizontal),
            minHeight: math.max(0, constraints.maxHeight - padding.vertical),
          ),
          // Sans hauteur maximale, la colonne prend la hauteur de son
          // contenu, au moins minHeight : l'espace restant est réparti par
          // mainAxisAlignment.
          child: Column(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Marge latérale des écrans, plus étroite sur les petits téléphones
/// (320 points de large : iPhone SE de première génération, ou un iPhone
/// en affichage « Agrandi »), où chaque point compte.
double screenGutter(BuildContext context,
        {double regular = 24, double compact = 16}) =>
    isNarrowScreen(context) ? compact : regular;

/// Téléphone de 320 points de large (voir [screenGutter]).
bool isNarrowScreen(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360;
