import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

/// Opens the persistent browser SQLite database (OPFS or IndexedDB, falling
/// back to in-memory) via `sqlite3.wasm` and `drift_worker.js`.
QueryExecutor openConnection() {
  return DatabaseConnection.delayed(
    Future<DatabaseConnection>(() async {
      final result = await WasmDatabase.open(
        databaseName: 'lifeos_web',
        sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
        driftWorkerUri: Uri.base.resolve('drift_worker.js'),
      );
      return result.resolvedExecutor;
    }),
  );
}
