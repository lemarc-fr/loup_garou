import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_words_text.dart';
import '../../widgets/fill_or_scroll.dart';

/// Public reveal after the mayor election — the whole table sees who won,
/// with a short badge animation before moving on to the debate.
class MayorRevealScreen extends StatefulWidget {
  const MayorRevealScreen({super.key});

  @override
  State<MayorRevealScreen> createState() => _MayorRevealScreenState();
}

class _MayorRevealScreenState extends State<MayorRevealScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.read<GameProvider>();
    final state = gp.state!;
    final mayor = state.byId(state.mayorId!);
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: FillOrScroll(
          padding: EdgeInsets.symmetric(
              horizontal: screenGutter(context, regular: 28), vertical: 28),
          children: [
            ScaleTransition(
              scale: _scale,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.lantern,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events,
                    size: 56, color: AppColors.night),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              loc.mayorRevealTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FitWordsText(
              mayor.name,
              style: theme.textTheme.displayMedium
                  ?.copyWith(color: context.readable(AppColors.lantern)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              loc.mayorRevealSubtitle,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: gp.confirmMayorReveal,
                child: Text(loc.mayorRevealContinueButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
