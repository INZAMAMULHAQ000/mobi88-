-- ============================================
-- COMPLETE SUPABASE FIX FOR DOCUMENT UPLOADS
-- Run this SQL to fix all storage and database issues
-- ============================================

-- 1. Ensure the documents bucket exists
INSERT INTO storage.buckets (id, name, public)
VALUES ('documents', 'documents', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- 2. Drop ALL existing storage policies
DROP POLICY IF EXISTS "Allow authenticated users to upload documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow authenticated users to read documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow authenticated users to update documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow authenticated users to delete documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to upload documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to read documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to update documents" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to delete documents" ON storage.objects;

-- 3. Create simple public access policies for storage
CREATE POLICY "Public upload access"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'documents');

CREATE POLICY "Public read access"
ON storage.objects FOR SELECT
USING (bucket_id = 'documents');

CREATE POLICY "Public update access"
ON storage.objects FOR UPDATE
USING (bucket_id = 'documents');

CREATE POLICY "Public delete access"
ON storage.objects FOR DELETE
USING (bucket_id = 'documents');

-- 4. Ensure documents table exists with correct schema
CREATE TABLE IF NOT EXISTS documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    file_name TEXT NOT NULL,
    file_type TEXT NOT NULL,
    file_size INTEGER NOT NULL,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    uploaded_by UUID NOT NULL,
    apartment_id TEXT,
    room_id TEXT,
    guest_id TEXT,
    storage_path TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Enable RLS on documents table
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;

-- 6. Drop existing document table policies
DROP POLICY IF EXISTS "Enable read access for all users" ON documents;
DROP POLICY IF EXISTS "Enable insert access for all users" ON documents;
DROP POLICY IF EXISTS "Enable update access for all users" ON documents;
DROP POLICY IF EXISTS "Enable delete access for all users" ON documents;
DROP POLICY IF EXISTS "Public can read documents" ON documents;
DROP POLICY IF EXISTS "Public can insert documents" ON documents;
DROP POLICY IF EXISTS "Public can update documents" ON documents;
DROP POLICY IF EXISTS "Public can delete documents" ON documents;

-- 7. Create simple public access policies for documents table
CREATE POLICY "Public can read documents"
ON documents FOR SELECT
USING (true);

CREATE POLICY "Public can insert documents"
ON documents FOR INSERT
WITH CHECK (true);

CREATE POLICY "Public can update documents"
ON documents FOR UPDATE
USING (true);

CREATE POLICY "Public can delete documents"
ON documents FOR DELETE
USING (true);

-- 8. Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_documents_apartment ON documents(apartment_id);
CREATE INDEX IF NOT EXISTS idx_documents_room ON documents(room_id);
CREATE INDEX IF NOT EXISTS idx_documents_guest ON documents(guest_id);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_at ON documents(uploaded_at DESC);

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- Your storage and database are now configured for unrestricted access.
-- You should now be able to upload, read, update, and delete documents freely.
-- 
-- Note: The documents table is already in the realtime publication,
-- so we skipped that step to avoid errors.
