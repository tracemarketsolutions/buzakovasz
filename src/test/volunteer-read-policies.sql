-- Read-only checks of the installed policies: own rows allowed, other rows
-- and signed-out callers denied; all three policies must be authenticated-only.
WITH targets(tablename, policyname) AS (
  VALUES
    ('profiles', 'Profiles are publicly viewable'),
    ('rescue_commitments', 'Commitments are publicly viewable'),
    ('rescue_history', 'History is publicly viewable')
), cases(label, caller, owner, expected) AS (
  VALUES
    ('own row allowed', '11111111-1111-4111-8111-111111111111', '11111111-1111-4111-8111-111111111111', true),
    ('other row denied', '11111111-1111-4111-8111-111111111111', '22222222-2222-4222-8222-222222222222', false),
    ('signed out denied', NULL::text, '11111111-1111-4111-8111-111111111111', false)
), evaluated AS (
  SELECT t.tablename, c.label, c.expected, p.roles,
    query_to_xml(format(
      'SELECT (%s) AS allowed FROM (VALUES (%L::uuid)) AS record(user_id)',
      replace(p.qual, '( SELECT auth.uid() AS uid)', format('%L::uuid', c.caller)),
      c.owner
    ), false, false, '') AS result
  FROM targets t
  JOIN pg_policies p ON p.schemaname = 'public'
    AND p.tablename = t.tablename AND p.policyname = t.policyname AND p.cmd = 'SELECT'
  CROSS JOIN cases c
)
SELECT tablename, label,
  (coalesce((xpath('/table/row/allowed/text()', result))[1]::text::boolean, false) = expected
    AND roles = ARRAY['authenticated']::name[]) AS passed
FROM evaluated ORDER BY tablename, label;