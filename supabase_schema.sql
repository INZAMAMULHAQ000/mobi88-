
-- Supabase Database Schema for Apartment Management App
-- Run this SQL in your Supabase SQL Editor to create all tables

-- ============================================
-- 1. APARTMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS apartments (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    bedrooms INTEGER NOT NULL DEFAULT 1,
    monthly_rent NUMERIC NOT NULL DEFAULT 0,
    status TEXT NOT NULL DEFAULT 'available',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add index for faster queries
CREATE INDEX IF NOT EXISTS idx_apartments_status ON apartments(status);
CREATE INDEX IF NOT EXISTS idx_apartments_name ON apartments(name);

-- ============================================
-- 2. ROOMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS rooms (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    apartment_id TEXT NOT NULL REFERENCES apartments(id) ON DELETE CASCADE,
    floor TEXT NOT NULL,
    capacity INTEGER NOT NULL DEFAULT 1,
    nightly_rate NUMERIC NOT NULL DEFAULT 0,
    status TEXT NOT NULL DEFAULT 'ready',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add index for faster queries
CREATE INDEX IF NOT EXISTS idx_rooms_status ON rooms(status);
CREATE INDEX IF NOT EXISTS idx_rooms_name ON rooms(name);
CREATE INDEX IF NOT EXISTS idx_rooms_apartment_id ON rooms(apartment_id);

-- ============================================
-- 3. GUESTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS guests (
    id TEXT PRIMARY KEY,
    full_name TEXT NOT NULL,
    apartment_id TEXT REFERENCES apartments(id) ON DELETE SET NULL,
    room_id TEXT REFERENCES rooms(id) ON DELETE SET NULL,
    phone_number TEXT NOT NULL,
    email TEXT,
    contract_start TIMESTAMP WITH TIME ZONE NOT NULL,
    contract_end TIMESTAMP WITH TIME ZONE NOT NULL,
    monthly_rent NUMERIC NOT NULL DEFAULT 0,
    security_deposit NUMERIC NOT NULL DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_guests_full_name ON guests(full_name);
CREATE INDEX IF NOT EXISTS idx_guests_apartment_id ON guests(apartment_id);
CREATE INDEX IF NOT EXISTS idx_guests_room_id ON guests(room_id);
CREATE INDEX IF NOT EXISTS idx_guests_contract_end ON guests(contract_end);

-- ============================================
-- 4. GUEST DOCUMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS guest_documents (
    id TEXT PRIMARY KEY,
    guest_id TEXT NOT NULL REFERENCES guests(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    uploaded_at TIMESTAMP WITH TIME ZONE NOT NULL,
    file_name TEXT NOT NULL,
    file_extension TEXT NOT NULL,
    file_size INTEGER NOT NULL DEFAULT 0,
    note TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add index for faster queries
CREATE INDEX IF NOT EXISTS idx_guest_documents_guest_id ON guest_documents(guest_id);

-- ============================================
-- 5. GUEST PAYMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS guest_payments (
    id TEXT PRIMARY KEY,
    guest_id TEXT NOT NULL REFERENCES guests(id) ON DELETE CASCADE,
    amount NUMERIC NOT NULL DEFAULT 0,
    paid_at TIMESTAMP WITH TIME ZONE NOT NULL,
    method TEXT NOT NULL,
    reference TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add index for faster queries
CREATE INDEX IF NOT EXISTS idx_guest_payments_guest_id ON guest_payments(guest_id);
CREATE INDEX IF NOT EXISTS idx_guest_payments_paid_at ON guest_payments(paid_at);

-- ============================================
-- 6. DOCUMENTS TABLE
-- ============================================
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

-- Add indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_documents_apartment ON documents(apartment_id);
CREATE INDEX IF NOT EXISTS idx_documents_room ON documents(room_id);
CREATE INDEX IF NOT EXISTS idx_documents_guest ON documents(guest_id);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_at ON documents(uploaded_at DESC);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_by ON documents(uploaded_by);

-- ============================================
-- 7. ENABLE REALTIME
-- ============================================
-- Enable realtime for all tables
ALTER PUBLICATION supabase_realtime ADD TABLE apartments;
ALTER PUBLICATION supabase_realtime ADD TABLE rooms;
ALTER PUBLICATION supabase_realtime ADD TABLE guests;
ALTER PUBLICATION supabase_realtime ADD TABLE guest_documents;
ALTER PUBLICATION supabase_realtime ADD TABLE guest_payments;
ALTER PUBLICATION supabase_realtime ADD TABLE documents;

-- ============================================
-- 8. ROW LEVEL SECURITY (RLS)
-- ============================================
-- Enable RLS on all tables
ALTER TABLE apartments ENABLE ROW LEVEL SECURITY;
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE guests ENABLE ROW LEVEL SECURITY;
ALTER TABLE guest_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE guest_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 9. RLS POLICIES (Public Access - For Development)
-- ============================================
-- WARNING: These policies allow public access for development.
-- In production, you should implement proper authentication and user-based policies.

-- Apartments policies
CREATE POLICY "Enable read access for all users" ON apartments FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON apartments FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON apartments FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON apartments FOR DELETE USING (true);

-- Rooms policies
CREATE POLICY "Enable read access for all users" ON rooms FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON rooms FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON rooms FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON rooms FOR DELETE USING (true);

-- Guests policies
CREATE POLICY "Enable read access for all users" ON guests FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON guests FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON guests FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON guests FOR DELETE USING (true);

-- Guest documents policies
CREATE POLICY "Enable read access for all users" ON guest_documents FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON guest_documents FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON guest_documents FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON guest_documents FOR DELETE USING (true);

-- Guest payments policies
CREATE POLICY "Enable read access for all users" ON guest_payments FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON guest_payments FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON guest_payments FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON guest_payments FOR DELETE USING (true);

-- Documents policies
CREATE POLICY "Enable read access for all users" ON documents FOR SELECT USING (true);
CREATE POLICY "Enable insert access for all users" ON documents FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all users" ON documents FOR UPDATE USING (true);
CREATE POLICY "Enable delete access for all users" ON documents FOR DELETE USING (true);

-- ============================================
-- 10. FUNCTIONS FOR AUTOMATIC TIMESTAMP UPDATES
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for automatic updated_at
CREATE TRIGGER update_apartments_updated_at BEFORE UPDATE ON apartments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_rooms_updated_at BEFORE UPDATE ON rooms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_guests_updated_at BEFORE UPDATE ON guests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_documents_updated_at BEFORE UPDATE ON documents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 11. SEED DATA WITH PROPER RELATIONSHIPS
-- ============================================
-- This creates the example data structure you requested:
-- Apartment 1a with 10 rooms (X-a1 to X-a10) and guests in specific rooms

-- Sample Apartments
INSERT INTO apartments (id, name, address, bedrooms, monthly_rent, status, notes) VALUES
('apt-1a', '1a', '12 Admiralty Way, Lekki Phase 1', 10, 650000, 'occupied', 'Main apartment with 10 rooms'),
('apt-002', 'Palm Grove Residences', '45B Awolowo Road, Ikoyi', 2, 450000, 'available', 'Schedule viewing with potential tenant'),
('apt-003', 'Harbour View Loft', '8 Marina Street, Oniru Estate', 1, 320000, 'maintenance', 'Deep cleaning in progress');

-- Sample Rooms for Apartment 1a (X-a1 to X-a10)
INSERT INTO rooms (id, name, apartment_id, floor, capacity, nightly_rate, status, notes) VALUES
('room-x-a1', 'X-a1', 'apt-1a', '1st Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a2', 'X-a2', 'apt-1a', '1st Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a3', 'X-a3', 'apt-1a', '1st Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a4', 'X-a4', 'apt-1a', '1st Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a5', 'X-a5', 'apt-1a', '2nd Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a6', 'X-a6', 'apt-1a', '2nd Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a7', 'X-a7', 'apt-1a', '2nd Floor', 2, 45000, 'occupied', 'Room with guests'),
('room-x-a8', 'X-a8', 'apt-1a', '2nd Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a9', 'X-a9', 'apt-1a', '3rd Floor', 2, 45000, 'ready', 'Standard room'),
('room-x-a10', 'X-a10', 'apt-1a', '3rd Floor', 2, 45000, 'ready', 'Standard room');

-- Additional rooms for other apartments
INSERT INTO rooms (id, name, apartment_id, floor, capacity, nightly_rate, status, notes) VALUES
('room-205', 'Deluxe Room 205', 'apt-002', '2nd Floor', 3, 62000, 'ready', 'Welcome basket prepared'),
('room-308', 'Standard Room 308', 'apt-003', '3rd Floor', 1, 45000, 'cleaning', 'Deep clean scheduled 3 PM');

-- Sample Guests (Guest 01 and Guest 02 in room X-a7)
INSERT INTO guests (id, full_name, apartment_id, room_id, phone_number, email, contract_start, contract_end, monthly_rent, security_deposit, notes) VALUES
('guest-001', 'Guest 01', 'apt-1a', 'room-x-a7', '+234 803 123 4567', 'guest01@example.com', NOW() - INTERVAL '120 days', NOW() + INTERVAL '245 days', 22500, 45000, 'Sharing room X-a7 with Guest 02'),
('guest-002', 'Guest 02', 'apt-1a', 'room-x-a7', '+234 809 555 2211', 'guest02@example.com', NOW() - INTERVAL '100 days', NOW() + INTERVAL '265 days', 22500, 45000, 'Sharing room X-a7 with Guest 01'),
('guest-003', 'John Obi', 'apt-002', 'room-205', '+234 809 555 3333', 'john.obi@example.com', NOW() - INTERVAL '280 days', NOW() + INTERVAL '80 days', 450000, 450000, 'Has outstanding utility bills to settle.');

-- Sample Guest Documents
INSERT INTO guest_documents (id, guest_id, title, uploaded_at, file_name, file_extension, file_size, note) VALUES
('doc-001', 'guest-001', 'Signed tenancy agreement', NOW() - INTERVAL '120 days', 'guest01-agreement.pdf', 'pdf', 256000, 'Expires with contract'),
('doc-002', 'guest-002', 'Signed tenancy agreement', NOW() - INTERVAL '100 days', 'guest02-agreement.pdf', 'pdf', 245000, 'Expires with contract');

-- Sample Guest Payments
INSERT INTO guest_payments (id, guest_id, amount, paid_at, method, reference) VALUES
('pay-001', 'guest-001', 22500, NOW() - INTERVAL '30 days', 'Bank transfer', 'INV-0123'),
('pay-002', 'guest-002', 22500, NOW() - INTERVAL '30 days', 'Bank transfer', 'INV-0124'),
('pay-003', 'guest-003', 450000, NOW() - INTERVAL '20 days', 'POS payment', NULL);

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- Your database is now ready for realtime CRUD operations.
-- Next steps:
-- 1. Update lib/supabase_config.dart with your Supabase credentials
-- 2. Run 'flutter pub get' to install dependencies
-- 3. Run your Flutter app
