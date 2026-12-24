/// SQL statements creating the `fts_search` virtual table and synchronization
/// triggers for all 5 searchable LifeOS tables.
///
/// Each element in [ftsCreateStatements] and [ftsRebuildStatements] is a single
/// SQL statement safe to pass to `customStatement(...)`.
const List<String> ftsCreateStatements = <String>[
  '''
CREATE VIRTUAL TABLE IF NOT EXISTS fts_search USING fts5(
  entity_type UNINDEXED,
  entity_id UNINDEXED,
  logical_date UNINDEXED,
  is_private UNINDEXED,
  title,
  body,
  tokenize = 'unicode61 remove_diacritics 2'
)
''',

  // --- journal_days ---
  '''
CREATE TRIGGER IF NOT EXISTS fts_journal_days_ai
AFTER INSERT ON journal_days
WHEN NEW.deleted_at_utc IS NULL
BEGIN
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  VALUES (
    'journal_day',
    NEW.logical_date,
    NEW.logical_date,
    NEW.is_private,
    NEW.logical_date,
    CASE WHEN NEW.encrypted_payload IS NOT NULL THEN '' ELSE NEW.body_md END
  );
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_journal_days_au
AFTER UPDATE ON journal_days
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'journal_day' AND entity_id = OLD.logical_date;
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'journal_day',
    NEW.logical_date,
    NEW.logical_date,
    NEW.is_private,
    NEW.logical_date,
    CASE WHEN NEW.encrypted_payload IS NOT NULL THEN '' ELSE NEW.body_md END
  WHERE NEW.deleted_at_utc IS NULL;
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_journal_days_ad
AFTER DELETE ON journal_days
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'journal_day' AND entity_id = OLD.logical_date;
END
''',

  // --- log_nodes ---
  '''
CREATE TRIGGER IF NOT EXISTS fts_log_nodes_ai
AFTER INSERT ON log_nodes
WHEN NEW.deleted_at_utc IS NULL
BEGIN
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  VALUES (
    'log_node',
    NEW.id,
    NEW.logical_date,
    NEW.is_private,
    COALESCE(NEW.title, ''),
    CASE
      WHEN NEW.encrypted_payload IS NOT NULL THEN ''
      ELSE TRIM(COALESCE(NEW.notes_md, '') || ' ' || COALESCE(NEW.payload_json, ''))
    END
  );
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_log_nodes_au
AFTER UPDATE ON log_nodes
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'log_node' AND entity_id = OLD.id;
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'log_node',
    NEW.id,
    NEW.logical_date,
    NEW.is_private,
    COALESCE(NEW.title, ''),
    CASE
      WHEN NEW.encrypted_payload IS NOT NULL THEN ''
      ELSE TRIM(COALESCE(NEW.notes_md, '') || ' ' || COALESCE(NEW.payload_json, ''))
    END
  WHERE NEW.deleted_at_utc IS NULL;
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_log_nodes_ad
AFTER DELETE ON log_nodes
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'log_node' AND entity_id = OLD.id;
END
''',

  // --- tasks ---
  '''
CREATE TRIGGER IF NOT EXISTS fts_tasks_ai
AFTER INSERT ON tasks
WHEN NEW.deleted_at_utc IS NULL
BEGIN
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  VALUES (
    'task',
    NEW.id,
    COALESCE(NEW.scheduled_date, NEW.due_date, ''),
    NEW.is_private,
    NEW.title,
    NEW.notes_md
  );
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_tasks_au
AFTER UPDATE ON tasks
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'task' AND entity_id = OLD.id;
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'task',
    NEW.id,
    COALESCE(NEW.scheduled_date, NEW.due_date, ''),
    NEW.is_private,
    NEW.title,
    NEW.notes_md
  WHERE NEW.deleted_at_utc IS NULL;
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_tasks_ad
AFTER DELETE ON tasks
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'task' AND entity_id = OLD.id;
END
''',

  // --- atlas_goals ---
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_goals_ai
AFTER INSERT ON atlas_goals
WHEN NEW.deleted_at_utc IS NULL
BEGIN
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  VALUES (
    'atlas_goal',
    NEW.id,
    COALESCE(NEW.target_date, ''),
    NEW.is_private,
    NEW.title,
    NEW.description_md
  );
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_goals_au
AFTER UPDATE ON atlas_goals
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'atlas_goal' AND entity_id = OLD.id;
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'atlas_goal',
    NEW.id,
    COALESCE(NEW.target_date, ''),
    NEW.is_private,
    NEW.title,
    NEW.description_md
  WHERE NEW.deleted_at_utc IS NULL;
  DELETE FROM fts_search
  WHERE entity_type = 'atlas_milestone'
    AND entity_id IN (SELECT id FROM atlas_milestones WHERE goal_id = NEW.id);
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'atlas_milestone',
    m.id,
    COALESCE(m.target_date, ''),
    NEW.is_private,
    m.title,
    m.description
  FROM atlas_milestones m
  WHERE m.goal_id = NEW.id AND m.deleted_at_utc IS NULL;
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_goals_ad
AFTER DELETE ON atlas_goals
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'atlas_goal' AND entity_id = OLD.id;
END
''',

  // --- atlas_milestones ---
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_milestones_ai
AFTER INSERT ON atlas_milestones
WHEN NEW.deleted_at_utc IS NULL
BEGIN
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  VALUES (
    'atlas_milestone',
    NEW.id,
    COALESCE(NEW.target_date, ''),
    COALESCE((SELECT g.is_private FROM atlas_goals g WHERE g.id = NEW.goal_id), 0),
    NEW.title,
    NEW.description
  );
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_milestones_au
AFTER UPDATE ON atlas_milestones
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'atlas_milestone' AND entity_id = OLD.id;
  INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
  SELECT
    'atlas_milestone',
    NEW.id,
    COALESCE(NEW.target_date, ''),
    COALESCE((SELECT g.is_private FROM atlas_goals g WHERE g.id = NEW.goal_id), 0),
    NEW.title,
    NEW.description
  WHERE NEW.deleted_at_utc IS NULL;
END
''',
  '''
CREATE TRIGGER IF NOT EXISTS fts_atlas_milestones_ad
AFTER DELETE ON atlas_milestones
BEGIN
  DELETE FROM fts_search WHERE entity_type = 'atlas_milestone' AND entity_id = OLD.id;
END
''',
];

/// SQL statements that clear and rebuild `fts_search` from live rows.
const List<String> ftsRebuildStatements = <String>[
  'DELETE FROM fts_search',
  '''
INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
SELECT
  'journal_day',
  logical_date,
  logical_date,
  is_private,
  logical_date,
  CASE WHEN encrypted_payload IS NOT NULL THEN '' ELSE body_md END
FROM journal_days
WHERE deleted_at_utc IS NULL
''',
  '''
INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
SELECT
  'log_node',
  id,
  logical_date,
  is_private,
  COALESCE(title, ''),
  CASE
    WHEN encrypted_payload IS NOT NULL THEN ''
    ELSE TRIM(COALESCE(notes_md, '') || ' ' || COALESCE(payload_json, ''))
  END
FROM log_nodes
WHERE deleted_at_utc IS NULL
''',
  '''
INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
SELECT
  'task',
  id,
  COALESCE(scheduled_date, due_date, ''),
  is_private,
  title,
  notes_md
FROM tasks
WHERE deleted_at_utc IS NULL
''',
  '''
INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
SELECT
  'atlas_goal',
  id,
  COALESCE(target_date, ''),
  is_private,
  title,
  description_md
FROM atlas_goals
WHERE deleted_at_utc IS NULL
''',
  '''
INSERT INTO fts_search(entity_type, entity_id, logical_date, is_private, title, body)
SELECT
  'atlas_milestone',
  m.id,
  COALESCE(m.target_date, ''),
  COALESCE((SELECT g.is_private FROM atlas_goals g WHERE g.id = m.goal_id), 0),
  m.title,
  m.description
FROM atlas_milestones m
WHERE m.deleted_at_utc IS NULL
''',
];
