import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import 'src/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    PaintingBinding.instance.imageCache
      ..maximumSize = 28
      ..maximumSizeBytes = 32 << 20;
  }
  runApp(const PortfolioApp());
}
