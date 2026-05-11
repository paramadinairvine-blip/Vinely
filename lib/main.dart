import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/database/connection.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupSqlCipherOverride();
  runApp(const ProviderScope(child: VinelyApp()));
}
