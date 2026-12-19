import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'fill_or_scroll.dart';
import 'fit_words_text.dart';
import 'narrator_support.dart';

/// Écran tampon affiché entre deux actions de joueurs différents :
/// évite que la personne qui tient le téléphone voie l'écran suivant
/// avant que le bon joueur ne l'ait officiellement récupéré.
///
/// Dans une partie avec narrateur, le téléphone ne passe pas : on va droit
/// à l'écran du rôle (voir GameState.narratorMode et RoleScreenFrame).
class PassDeviceGate extends StatefulWidget {
  final String toName;
  final String? subtitle;
  final Color accent;
  final WidgetBuilder contentBuilder;
  final bool pluralToName;

  const PassDeviceGate({
    super.key,
    required this.toName,
    required this.contentBuilder,
    this.subtitle,
    this.accent = AppColors.lantern,
    this.pluralToName = false,
  });

  @override
  State<PassDeviceGate> createState() => _PassDeviceGateState();
}

class _PassDeviceGateState extends State<PassDeviceGate> {
  bool _confirmed = false;

  @override
  void didUpdateWidget(covariant PassDeviceGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si on ré-utilise ce widget pour un·e autre joueur·se, on redemande confirmation.
    if (oldWidget.toName != widget.toName) {
      _confirmed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmed || isNarratorGame(context)) {
      return widget.contentBuilder(context);
    }

    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: FillOrScroll(
          padding: EdgeInsets.symmetric(
              horizontal: screenGutter(context, regular: 28), vertical: 24),
          children: [
            Icon(Icons.phonelink_ring,
                size: 72, color: context.readableIcon(widget.accent)),
            const SizedBox(height: 28),
            FitWordsText(
                widget.pluralToName
                    ? loc.passDeviceToPlural
                    : loc.passDeviceToSingular,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FitWordsText(
              widget.toName,
              style: theme.textTheme.displayMedium
                  ?.copyWith(color: context.readable(widget.accent)),
              textAlign: TextAlign.center,
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 16),
              Text(widget.subtitle!,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center),
            ],
            const SizedBox(height: 40),
            FilledButton.icon(
              onPressed: () => setState(() => _confirmed = true),
              icon: const Icon(Icons.check),
              label: Text(loc.passDeviceConfirmButton),
              style: FilledButton.styleFrom(
                backgroundColor: widget.accent,
                foregroundColor: AppColors.onFill(widget.accent),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}