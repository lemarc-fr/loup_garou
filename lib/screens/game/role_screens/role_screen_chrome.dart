import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../providers/game_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/fill_or_scroll.dart';
import '../../../widgets/fit_words_text.dart';
import '../../../widgets/narrator_support.dart';

/// Fond des cartes posées sur un écran de rôle. Suit le thème courant :
/// ces écrans s'affichent la nuit (thème sombre) mais aussi le jour pour
/// les suites d'une mort (Chasseur, Servante, Bouc Émissaire...), en thème
/// parchemin — des couleurs "nuit" en dur y rendaient le texte illisible.
Color _cardColor(ThemeData theme, {double alpha = 0.9}) =>
    theme.brightness == Brightness.dark
        ? AppColors.nightAlt.withValues(alpha: alpha)
        : Colors.white.withValues(alpha: 0.6);

class RoleScreenFrame extends StatelessWidget {
  final String title;
  final Color accent;
  final Widget child;

  /// Le contenu défile s'il ne tient pas dans l'écran (petit téléphone,
  /// grand texte), et occupe sinon toute la hauteur : une colonne centrée
  /// le reste. Le contenu ne doit alors contenir ni `Expanded` ni
  /// `Spacer` (voir FillOrScroll).
  final bool scrollable;

  /// Écran de résultat (rôle vu par la Voyante, flair du Renard...) : dans
  /// une partie avec narrateur, il le montre à [showTo] (un rôle ou un
  /// joueur), sans rien d'autre à l'écran que le résultat. Sinon, l'écran
  /// s'ouvre sur le rôle appelé et ses joueurs (voir NarratorRoleHeader).
  /// Sans effet hors d'une partie avec narrateur.
  final String? showTo;

  const RoleScreenFrame({
    super.key,
    required this.title,
    required this.accent,
    required this.child,
    this.scrollable = false,
    this.showTo,
  });

  Widget _body(EdgeInsets padding) => scrollable
      ? LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight:
                      math.max(0, constraints.maxHeight - padding.vertical)),
              child: child,
            ),
          ),
        )
      : Padding(padding: padding, child: child);

  /// En-tête d'une partie avec narrateur, ou null.
  Widget? _narratorHeader(BuildContext context) {
    if (!isNarratorGame(context)) return null;
    if (showTo != null) return NarratorShowBanner(to: showTo!, accent: accent);
    final phase = context.read<GameProvider>().state!.phase;
    final role = narratorRoleFor(phase);
    return role == null
        ? null
        : NarratorRoleHeader(role: role, accent: accent);
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final header = _narratorHeader(context);
    final gutter = screenGutter(context, regular: 20, compact: 12);
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: FitWordsText(title, maxLines: 1, minScale: 0.5), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(accent.withValues(alpha: 0.12), background),
              background,
              background,
            ],
            stops: const [0, 0.35, 1],
          ),
        ),
        child: SafeArea(
          child: header == null
              ? _body(EdgeInsets.all(gutter))
              // L'en-tête reste en haut ; le contenu dessous garde ses
              // marges et sa façon de défiler.
              : Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 0),
                      child: header,
                    ),
                    Expanded(
                        child: _body(
                            EdgeInsets.fromLTRB(gutter, 12, gutter, gutter))),
                  ],
                ),
        ),
      ),
    );
  }
}

class RoleInstructionCard extends StatelessWidget {
  final String text;
  final Color accent;

  const RoleInstructionCard({
    super.key,
    required this.text,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _cardColor(theme),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, color: context.readableIcon(accent)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class RoleSectionCard extends StatelessWidget {
  final Widget child;

  /// Par défaut 14 points, 10 sur un écran étroit.
  final EdgeInsetsGeometry? padding;

  const RoleSectionCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: padding ??
          EdgeInsets.all(screenGutter(context, regular: 14, compact: 10)),
      decoration: BoxDecoration(
        color: _cardColor(theme, alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      // Les ListTile (interrupteurs de la Sorcière...) dessinent leur effet
      // d'appui sur le Material le plus proche : sans celui-ci, le fond de
      // la carte le masquerait.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}