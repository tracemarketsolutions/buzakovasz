-- Read-only regression test against the live upload policy. Every passed value must be true.
WITH policy AS (
  SELECT with_check, roles FROM pg_policies
  WHERE schemaname = 'storage' AND tablename = 'objects'
    AND policyname = 'Authenticated users can upload rescue photos'
), cases(label, bucket, path, caller, expected) AS (
  VALUES
    ('own folder allowed', 'rescue-photos', '11111111-1111-4111-8111-111111111111/photo.jpg', '11111111-1111-4111-8111-111111111111', true),
    ('other volunteer folder denied', 'rescue-photos', '22222222-2222-4222-8222-222222222222/photo.jpg', '11111111-1111-4111-8111-111111111111', false),
    ('bucket root denied', 'rescue-photos', 'photo.jpg', '11111111-1111-4111-8111-111111111111', false),
    ('other bucket denied', 'database_export_30_11_26', '11111111-1111-4111-8111-111111111111/photo.jpg', '11111111-1111-4111-8111-111111111111', false)
), evaluated AS (
  SELECT label, expected, roles,
    query_to_xml(format(
      'SELECT (%s) AS allowed FROM (VALUES (%L::text, %L::text)) AS upload(bucket_id, name)',
      replace(with_check, '( SELECT (auth.uid())::text AS uid)', quote_literal(caller)),
      bucket, path
    ), false, false, '') AS result
  FROM policy CROSS JOIN cases
)
SELECT label,
  (coalesce((xpath('/table/row/allowed/text()', result))[1]::text::boolean, false) = expected
    AND roles = ARRAY['authenticated']::name[]) AS passed
FROM evaluated ORDER BY label;