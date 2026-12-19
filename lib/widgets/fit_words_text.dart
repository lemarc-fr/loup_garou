import 'package:material_ui/material_ui.dart';

/// Un texte qui ne coupe jamais un mot en plein milieu.
///
/// Flutter revient à la ligne entre deux mots, mais quand un mot seul est
/// plus large que la place disponible, il le coupe n'importe où
/// (« Thiercelieu / x », « Loup-Gar / ou »). C'est fréquent avec les grands
/// titres en Cinzel, une police large, sur un petit téléphone ou avec un
/// texte agrandi dans les réglages d'accessibilité.
///
/// Ici, la taille de police est réduite juste assez pour que le mot le plus
/// long tienne sur une ligne ; avec [maxLines] à 1, c'est le texte entier
/// qui doit tenir. La réduction s'arrête à [minScale] : au-delà, le texte
/// serait illisible et on préfère le laisser revenir à la ligne.
///
/// Calculé avec un LayoutBuilder : à ne pas placer sous un widget qui
/// demande les dimensions intrinsèques de ses enfants (IntrinsicHeight,
/// IntrinsicWidth...).
class FitWordsText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final double minScale;

  const FitWordsText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.minScale = 0.55,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final effective = DefaultTextStyle.of(context).style.merge(style);
      final scale = _scaleToFit(context, effective, constraints.maxWidth);
      final fontSize = effective.fontSize;
      return Text(
        data,
        style: scale < 1 && fontSize != null
            ? effective.copyWith(
                fontSize: fontSize * scale,
                letterSpacing: effective.letterSpacing == null
                    ? null
                    : effective.letterSpacing! * scale,
              )
            : effective,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    });
  }

  double _scaleToFit(BuildContext context, TextStyle style, double maxWidth) {
    if (!maxWidth.isFinite || style.fontSize == null) return 1;
    final painter = TextPainter(
      text: TextSpan(text: data, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: maxLines,
    )..layout();
    // Largeur de ce qui ne peut pas être coupé : le mot le plus long, ou
    // tout le texte s'il doit tenir sur une ligne.
    final needed =
        maxLines == 1 ? painter.maxIntrinsicWidth : painter.minIntrinsicWidth;
    painter.dispose();
    if (needed <= maxWidth) return 1;
    // Un peu de marge : la largeur ne varie pas tout à fait
    // proportionnellement à la taille (arrondis, crénage).
    return (maxWidth / needed * 0.98).clamp(minScale, 1.0);
  }
}
