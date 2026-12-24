import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../app_database.dart';
import '../fts_schema.dart';

part 'search_dao.g.dart';

/// A single full-text search hit returned from `fts_search`.
@immutable
class FtsSearchHit {
  const FtsSearchHit({
    required this.entityType,
    required this.entityId,
    required this.logicalDate,
    required this.isPrivate,
    required this.title,
    required this.snippet,
    required this.rank,
  });

  final String entityType;
  final String entityId;
  final String logicalDate;
  final bool isPrivate;
  final String title;
  final String snippet;
  final double rank;
}

@DriftAccessor(tables: [])
class SearchDao extends DatabaseAccessor<AppDatabase> with _$SearchDaoMixin {
  SearchDao(super.db);

  static final RegExp _tokenPattern = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  /// Sanitizes user input into a safe FTS5 prefix query expression so quotes,
  /// punctuation, or operators never trigger SQLite syntax errors.
  static String? buildFtsQuery(String rawInput) {
    final tokens = _tokenPattern
        .allMatches(rawInput)
        .map((match) => match.group(0)!)
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
    if (tokens.isEmpty) {
      return null;
    }
    return tokens.map((token) => '"$token"*').join(' ');
  }

  /// Queries `fts_search` across all indexed entities, enforcing strict
  /// `is_private = 0` filtering whenever [includePrivate] is `false`.
  Future<List<FtsSearchHit>> search(
    String rawQuery, {
    bool includePrivate = true,
    Set<String>? entityTypes,
    int limit = 30,
  }) async {
    final ftsQuery = buildFtsQuery(rawQuery);
    if (ftsQuery == null || limit <= 0) {
      return const <FtsSearchHit>[];
    }

    final whereClauses = <String>['fts_search MATCH ?'];
    final variables = <Variable<Object>>[Variable.withString(ftsQuery)];

    if (!includePrivate) {
      whereClauses.add('is_private = 0');
    }

    if (entityTypes != null) {
      if (entityTypes.isEmpty) {
        return const <FtsSearchHit>[];
      }
      final placeholders = List<String>.filled(entityTypes.length, '?').join(', ');
      whereClauses.add('entity_type IN ($placeholders)');
      for (final type in entityTypes) {
        variables.add(Variable.withString(type));
      }
    }

    variables.add(Variable.withInt(limit));

    final sql = '''
SELECT
  entity_type,
  entity_id,
  logical_date,
  is_private,
  title,
  snippet(fts_search, 5, '«', '»', '…', 16) AS match_snippet,
  bm25(fts_search) AS rank
FROM fts_search
WHERE ${whereClauses.join(' AND ')}
ORDER BY rank ASC
LIMIT ?
''';

    final rows = await customSelect(
      sql,
      variables: variables,
    ).get();

    return rows
        .map(
          (row) => FtsSearchHit(
            entityType: row.read<String>('entity_type'),
            entityId: row.read<String>('entity_id'),
            logicalDate: row.read<String>('logical_date'),
            isPrivate: row.read<int>('is_private') != 0,
            title: row.read<String>('title'),
            snippet: row.read<String>('match_snippet'),
            rank: row.read<double>('rank'),
          ),
        )
        .toList(growable: false);
  }

  /// Clears and repopulates `fts_search` from all live (non-deleted) rows.
  Future<void> rebuildIndex() async {
    await transaction(() async {
      for (final statement in ftsRebuildStatements) {
        await customStatement(statement);
      }
    });
  }
}
