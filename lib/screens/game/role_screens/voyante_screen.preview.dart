import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'role_screens_preview_support.dart';
import 'voyante_screen.dart';

@Preview(name: 'Voyante')
Widget voyanteScreenPreview() {
  return buildRoleScreenPreview(child: const VoyanteScreen());
}