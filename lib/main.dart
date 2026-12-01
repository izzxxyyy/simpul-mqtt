import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  LicenseRegistry.addLicense(_fontLicenses);
  runApp(const ProviderScope(child: MqttClientApp()));
}

/// The bundled fonts' OFL texts, for Settings › About › Open-source licenses.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final (family, file) in [('Inter', 'Inter-OFL.txt'), ('JetBrains Mono', 'JetBrainsMono-OFL.txt')]) {
    yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString('assets/fonts/$file'));
  }
}
