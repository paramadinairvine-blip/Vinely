import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database_provider.dart';
import '../data/csv_exporter.dart';

final csvExporterProvider = Provider<CsvExporter>((ref) {
  return CsvExporter(ref.watch(appDatabaseProvider));
});
