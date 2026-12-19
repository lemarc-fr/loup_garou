import 'package:material_ui/material_ui.dart';
import 'package:thiercelieux/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/fit_words_text.dart';

enum _NameError { empty, duplicate }

class PlayerNamesScreen extends StatefulWidget {
  const PlayerNamesScreen({super.key});

  @override
  State<PlayerNamesScreen> createState() => _PlayerNamesScreenState();
}

class _PlayerNamesScreenState extends State<PlayerNamesScreen> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  _NameError? _error;

  /// Champs en erreur (vides ou en double), entourés de rouge. Recalculés
  /// à chaque frappe une fois la première erreur affichée.
  Set<int> _invalidFields = {};

  @override
  void initState() {
    super.initState();
    final gp = context.read<GameProvider>();
    _controllers = [
      for (final name in gp.draftNames) TextEditingController(text: name),
    ];
    _focusNodes =
        List.generate(gp.draftNames.length, (_) => FocusNode());

  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
    for (final node in _focusNodes) {
      node.dispose();
    }

  }

  /// Repère les champs vides puis, s'il n'y en a pas, ceux en double, et
  /// met à jour l'erreur affichée. Renvoie true si tout est valide.
  bool _validate() {
    final names = _controllers.map((c) => c.text.trim()).toList();
    final empty = {
      for (var i = 0; i < names.length; i++)
        if (names[i].isEmpty) i,
    };
    final keys = names.map((n) => n.toLowerCase()).toList();
    final duplicates = {
      for (var i = 0; i < keys.length; i++)
        if (keys[i].isNotEmpty && keys.where((k) => k == keys[i]).length > 1)
          i,
    };
    setState(() {
      _invalidFields = {...empty, ...duplicates};
      _error = empty.isNotEmpty
          ? _NameError.empty
          : duplicates.isNotEmpty
              ? _NameError.duplicate
              : null;
    });
    return _error == null;
  }

  void _submit() {
    final gp = context.read<GameProvider>();
    final settings = context.read<SettingsProvider>().settings;
    if (!_validate()) return;
    final names = _controllers.map((c) => c.text.trim()).toList();

    for (var i = 0; i < names.length; i++) {
      gp.setPlayerName(i, names[i]);
    }
    gp.confirmNamesAndDeal(settings);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    // Partie avec narrateur : il notera ensuite la carte de chaque joueur.
    final narrator = context.read<GameProvider>().draftNarratorMode;

    return Scaffold(
      appBar: AppBar(title: FitWordsText(loc.playerNamesTitle, maxLines: 1, minScale: 0.5)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                narrator
                    ? loc.narratorPlayerNamesInstruction
                    : loc.playerNamesInstruction,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.moonlight.withValues(alpha: 0.75)),
              ),
            ),
            Expanded(
              child: ListView.separated(
                // Le libellé d'un champ rempli ou actif déborde au-dessus de
                // sa bordure : sans marge, le bord de la liste le rogne.
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                itemCount: _controllers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) => TextField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  // Quand le clavier fait défiler la liste jusqu'au champ.
                  scrollPadding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                  textCapitalization: TextCapitalization.words,
                  // Mémorise la saisie pour la retrouver après un retour
                  // arrière vers la sélection des rôles.
                  onChanged: (value) {
                    context.read<GameProvider>().setPlayerName(index, value);
                    if (_error != null) _validate();
                  },
                  textInputAction: index == _controllers.length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onSubmitted: (_) {
                    if (index < _controllers.length - 1) {
                      _focusNodes[index + 1].requestFocus();
                    } else {
                      _submit();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: loc.playerNamesPlayerLabel(index + 1),
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,
                    fillColor: AppColors.nightAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    // Bordure et libellé rouges, sans texte sous le champ :
                    // le message d'erreur est affiché une seule fois en bas.
                    error: _invalidFields.contains(index)
                        ? const SizedBox.shrink()
                        : null,
                  ),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  switch (_error!) {
                    _NameError.empty => loc.playerNamesErrorEmpty,
                    _NameError.duplicate => loc.playerNamesErrorDuplicate,
                  },
                  style: TextStyle(color: context.readable(AppColors.blood)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(narrator
                      ? loc.narratorRecordCardsButton
                      : loc.dealRolesButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
