import 'package:drift/drift.dart';

QueryExecutor openConnection() {
  throw UnsupportedError(
    'No SQLite executor configured for this platform yet. '
    'Web (WasmDatabase) support is scheduled for Phase 3.6.',
  );
}
