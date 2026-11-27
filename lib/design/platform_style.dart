import 'package:material_ui/material_ui.dart';

/// True when the app is in Cupertino style. The app theme sets its platform
/// from the Material / Cupertino setting, so this reads that choice.
bool isCupertino(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;
