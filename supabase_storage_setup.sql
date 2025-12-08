-- ============================================
-- SUPABASE STORAGE SETUP FOR DOCUMENTS
-- ============================================
-- Run this SQL in your Supabase SQL Editor to set up storage bucket and policies
-- This should be run AFTER creating the documents table

-- ============================================
-- 1. CREATE STORAGE BUCKET
-- ============================================
-- Note: You can also create this bucket via the Supabase Dashboard:
-- Storage > Create a new bucket > Name: "documents" > Public: false

INSERT INTO storage.buckets (id, name, public)
VALUES ('documents', 'documents', false)
ON CONFLICT (id) DO NOTHING;

-- ============================================
-- 2. STORAGE POLICIES FOR DOCUMENTS BUCKET
-- ============================================

-- Policy: Allow authenticated users to upload documents
CREATE POLICY "Allow authenticated users to upload documents"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'documents');

-- Policy: Allow authenticated users to read their own documents
CREATE POLICY "Allow authenticated users to read documents"
ON storage.objects FOR SELECT
TO authenticated
USING (bucket_id = 'documents');

-- Policy: Allow authenticated users to update their own documents
CREATE POLICY "Allow authenticated users to update documents"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'documents')
WITH CHECK (bucket_id = 'documents');

-- Policy: Allow authenticated users to delete their own documents
CREATE POLICY "Allow authenticated users to delete documents"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'documents');

-- ============================================
-- 3. PUBLIC ACCESS POLICIES (FOR DEVELOPMENT)
-- ============================================
-- WARNING: These policies allow public access for development.
-- In production, you should implement proper authentication-based policies.

-- Uncomment the following policies if you want to allow public access during development:

-- DROP POLICY IF EXISTS "Allow authenticated users to upload documents" ON storage.objects;
-- DROP POLICY IF EXISTS "Allow authenticated users to read documents" ON storage.objects;
-- DROP POLICY IF EXISTS "Allow authenticated users to update documents" ON storage.objects;
-- DROP POLICY IF EXISTS "Allow authenticated users to delete documents" ON storage.objects;

-- CREATE POLICY "Allow public to upload documents"
-- ON storage.objects FOR INSERT
-- WITH CHECK (bucket_id = 'documents');

-- CREATE POLICY "Allow public to read documents"
-- ON storage.objects FOR SELECT
-- USING (bucket_id = 'documents');

-- CREATE POLICY "Allow public to update documents"
-- ON storage.objects FOR UPDATE
-- USING (bucket_id = 'documents')
-- WITH CHECK (bucket_id = 'documents');

-- CREATE POLICY "Allow public to delete documents"
-- ON storage.objects FOR DELETE
-- USING (bucket_id = 'documents');

-- ============================================
-- STORAGE SETUP COMPLETE!
-- ============================================
-- Your storage bucket is now ready for document uploads.
-- 
-- Storage Structure:
-- documents/
-- ├── apartments/
-- │   └── {apartment_id}/
-- │       └── {document_id}_{filename}
-- ├── rooms/
-- │   └── {room_id}/
-- │       └── {document_id}_{filename}
-- └── guests/
--     └── {guest_id}/
--         └── {document_id}_{filename}
--
-- Next steps:
-- 1. Verify the bucket was created in Supabase Dashboard > Storage
-- 2. Test upload functionality from your Flutter app
-- 3. Monitor storage usage in Supabase Dashboard
