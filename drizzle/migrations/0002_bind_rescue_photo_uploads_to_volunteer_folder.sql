ALTER POLICY "Authenticated users can upload rescue photos"
ON storage.objects
TO authenticated
WITH CHECK (
  bucket_id = 'rescue-photos'
  AND (storage.foldername(name))[1] = (select auth.uid()::text)
);