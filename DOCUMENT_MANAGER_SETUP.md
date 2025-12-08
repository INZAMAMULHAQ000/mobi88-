# Document Manager Setup Guide

This guide walks you through setting up the database schema and storage infrastructure for the Document Manager module.

## Prerequisites

- Active Supabase project
- Access to Supabase SQL Editor
- Supabase credentials configured in `lib/supabase_config.dart`

## Setup Steps

### 1. Install Dependencies

Run the following command to install the new `mime` package dependency:

```bash
flutter pub get
```

### 2. Create Documents Table

The documents table has been added to `supabase_schema.sql`. If you haven't run the full schema yet, you can run it now:

1. Open your Supabase Dashboard
2. Navigate to **SQL Editor**
3. Copy the contents of `supabase_schema.sql`
4. Paste and execute the SQL

Alternatively, if you've already set up the other tables, you can run just the documents table section:

```sql
-- Documents table with proper indexes and constraints
CREATE TABLE IF NOT EXISTS documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    file_name TEXT NOT NULL,
    file_type TEXT NOT NULL,
    file_size INTEGER NOT NULL,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    uploaded_by UUID NOT NULL,
    apartment_id TEXT REFERENCES apartments(id) ON DELETE CASCADE,
    room_id TEXT REFERENCES rooms(id) ON DELETE CASCADE,
    guest_id TEXT REFERENCES guests(id) ON DELETE CASCADE,
    storage_path TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT valid_entity_association CHECK (
        (CASE WHEN apartment_id IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN room_id IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN guest_id IS NOT NULL THEN 1 ELSE 0 END) <= 1
    )
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_documents_apartment ON documents(apartment_id);
CREATE INDEX IF NOT EXISTS idx_documents_room ON documents(room_id);
CREATE INDEX IF NOT EXISTS idx_documents_guest ON documents(guest_id);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_at ON documents(uploaded_at DESC);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_by ON documents(uploaded_by);

-- Enable realtime
ALTER PUBLICATION supabase_realtime ADD TABLE documents;

-- Enable RLS
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;

-- RLS Policies (public access for development)
CREATE POLICY "Enable read access for all users" ON documents FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON documents FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON documents FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON documents FOR DELETE USING (true);

-- Automatic timestamp updates
CREATE TRIGGER update_documents_updated_at BEFORE UPDATE ON documents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### 3. Set Up Storage Bucket

1. Open your Supabase Dashboard
2. Navigate to **SQL Editor**
3. Copy the contents of `supabase_storage_setup.sql`
4. Paste and execute the SQL

This will:
- Create a private storage bucket named "documents"
- Set up storage policies for authenticated users
- Configure the folder structure for organizing documents

**Alternative: Create Bucket via Dashboard**

You can also create the bucket manually:
1. Go to **Storage** in Supabase Dashboard
2. Click **Create a new bucket**
3. Name: `documents`
4. Public: `false` (unchecked)
5. Click **Create bucket**

Then run the storage policies from `supabase_storage_setup.sql`.

### 4. Verify Setup

After running the SQL scripts, verify the setup:

#### Check Documents Table
```sql
SELECT * FROM documents LIMIT 1;
```

#### Check Storage Bucket
1. Go to **Storage** in Supabase Dashboard
2. Verify the "documents" bucket exists
3. Check that it's marked as private

#### Check RLS Policies
```sql
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE tablename = 'documents';
```

You should see 4 policies (SELECT, INSERT, UPDATE, DELETE).

### 5. Test Connection

Run your Flutter app and check the console for any connection errors:

```bash
flutter run
```

## Database Schema Details

### Documents Table Structure

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key, auto-generated |
| file_name | TEXT | Original filename |
| file_type | TEXT | MIME type (e.g., 'application/pdf') |
| file_size | INTEGER | File size in bytes |
| uploaded_at | TIMESTAMPTZ | Upload timestamp |
| uploaded_by | UUID | User ID who uploaded |
| apartment_id | TEXT | Optional reference to apartment |
| room_id | TEXT | Optional reference to room |
| guest_id | TEXT | Optional reference to guest |
| storage_path | TEXT | Path in Supabase Storage |
| created_at | TIMESTAMPTZ | Record creation timestamp |
| updated_at | TIMESTAMPTZ | Last update timestamp |

### Constraints

- **valid_entity_association**: Ensures a document is associated with at most one entity (apartment, room, or guest)
- **Foreign Keys**: Cascade deletion when parent entities are deleted

### Indexes

- `idx_documents_apartment`: Fast lookup by apartment
- `idx_documents_room`: Fast lookup by room
- `idx_documents_guest`: Fast lookup by guest
- `idx_documents_uploaded_at`: Fast sorting by upload date
- `idx_documents_uploaded_by`: Fast lookup by uploader

## Storage Structure

Documents are organized in the following folder structure:

```
documents/
├── apartments/
│   └── {apartment_id}/
│       └── {document_id}_{filename}
├── rooms/
│   └── {room_id}/
│       └── {document_id}_{filename}
└── guests/
    └── {guest_id}/
        └── {document_id}_{filename}
```

## Security Considerations

### Current Setup (Development)

The current RLS policies allow public access for development purposes. This means:
- Anyone can read, insert, update, and delete documents
- No authentication required

### Production Setup (Recommended)

For production, you should implement proper authentication-based policies:

```sql
-- Drop public policies
DROP POLICY "Enable read access for all users" ON documents;
DROP POLICY "Enable insert access for all users" ON documents;
DROP POLICY "Enable update access for all users" ON documents;
DROP POLICY "Enable delete access for all users" ON documents;

-- Create authenticated user policies
CREATE POLICY "Users can read their own documents" ON documents
    FOR SELECT USING (auth.uid() = uploaded_by);

CREATE POLICY "Users can insert their own documents" ON documents
    FOR INSERT WITH CHECK (auth.uid() = uploaded_by);

CREATE POLICY "Users can update their own documents" ON documents
    FOR UPDATE USING (auth.uid() = uploaded_by);

CREATE POLICY "Users can delete their own documents" ON documents
    FOR DELETE USING (auth.uid() = uploaded_by);
```

## Troubleshooting

### Issue: Table already exists
If you see "table already exists" error, the table was created successfully. You can skip that step.

### Issue: Storage bucket already exists
If the bucket already exists, you can skip bucket creation and just run the storage policies.

### Issue: RLS policies conflict
If you see policy name conflicts, drop the existing policies first:
```sql
DROP POLICY IF EXISTS "Enable read access for all users" ON documents;
-- Repeat for other policies
```

### Issue: Realtime not working
Ensure the table is added to the realtime publication:
```sql
ALTER PUBLICATION supabase_realtime ADD TABLE documents;
```

## Next Steps

After completing the setup:
1. ✅ Dependencies installed (`mime` package)
2. ✅ Documents table created with indexes
3. ✅ Storage bucket configured
4. ✅ RLS policies enabled
5. ➡️ Proceed to Task 2: Create Document model and core data structures

## Support

If you encounter issues:
1. Check Supabase Dashboard logs
2. Verify your Supabase credentials in `lib/supabase_config.dart`
3. Ensure you have the latest version of `supabase_flutter`
4. Check the Supabase documentation: https://supabase.com/docs
