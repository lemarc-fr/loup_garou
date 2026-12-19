import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:thiercelieux/l10n/role_localizations.dart';
import 'package:provider/provider.dart';
import '../../../models/role.dart';
import '../../../providers/game_provider.dart';
import '../../../widgets/pass_device_gate.dart';
import '../../../widgets/player_grid_selector.dart';
import 'role_screen_chrome.dart';

class CupidonScreen extends StatelessWidget {
  const CupidonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return PassDeviceGate(
      toName: loc.roleName(RoleId.cupidon),
      subtitle: loc.cupidonSubtitle,
      accent: RoleId.cupidon.info.accent,
      contentBuilder: (_) => const _CupidonContent(),
    );
  }
}

class _CupidonContent extends StatefulWidget {
  const _CupidonContent();
  @override
  State<_CupidonContent> createState() => _CupidonContentState();
}

class _CupidonContentState extends State<_CupidonContent> {
  final List<String> chosen = [];

  void _toggle(String id) {
    setState(() {
      if (chosen.contains(id)) {
        chosen.remove(id);
      } else if (chosen.length < 2) {
        chosen.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gp = context.read<GameProvider>();
    final players = gp.state!.alivePlayers;
    final loc = AppLocalizations.of(context)!;

    return RoleScreenFrame(
      title: loc.cupidonTitle,
      accent: RoleId.cupidon.info.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoleInstructionCard(
            text: loc.cupidonInstruction(chosen.length, 2),
            accent: RoleId.cupidon.info.accent,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: RoleSectionCard(
              child: SingleChildScrollView(
                child: PlayerGridSelector(
                  players: players,
                  selectedId: null,
                  highlightedIds: chosen.toSet(),
                  onSelect: _toggle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: chosen.length == 2
                ? () => gp.resolveCupidon(chosen[0], chosen[1])
                : null,
            child: Text(loc.cupidonConfirmButton),
          ),
        ],
      ),
    );
  }
}
