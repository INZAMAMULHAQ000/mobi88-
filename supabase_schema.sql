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

-- ============================================
-- 3. GUESTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS guests (
    id TEXT PRIMARY KEY,
    full_name TEXT NOT NULL,
    apartment TEXT NOT NULL,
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
CREATE INDEX IF NOT EXISTS idx_guests_apartment ON guests(apartment);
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
-- 6. ENABLE REALTIME
-- ============================================
-- Enable realtime for all tables
ALTER PUBLICATION supabase_realtime ADD TABLE apartments;
ALTER PUBLICATION supabase_realtime ADD TABLE rooms;
ALTER PUBLICATION supabase_realtime ADD TABLE guests;
ALTER PUBLICATION supabase_realtime ADD TABLE guest_documents;
ALTER PUBLICATION supabase_realtime ADD TABLE guest_payments;

-- ============================================
-- 7. ROW LEVEL SECURITY (RLS)
-- ============================================
-- Enable RLS on all tables
ALTER TABLE apartments ENABLE ROW LEVEL SECURITY;
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE guests ENABLE ROW LEVEL SECURITY;
ALTER TABLE guest_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE guest_payments ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 8. RLS POLICIES (Public Access - For Development)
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

-- ============================================
-- 9. FUNCTIONS FOR AUTOMATIC TIMESTAMP UPDATES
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

-- ============================================
-- 10. SAMPLE DATA (Optional - for testing)
-- ============================================
-- Uncomment to insert sample data

/*
-- Sample Apartments
INSERT INTO apartments (id, name, address, bedrooms, monthly_rent, status, notes) VALUES
('apt-001', 'Victoria Island Suites', '12 Admiralty Way, Lekki Phase 1', 3, 650000, 'occupied', 'Renewal due December 15th'),
('apt-002', 'Palm Grove Residences', '45B Awolowo Road, Ikoyi', 2, 450000, 'available', 'Schedule viewing with potential tenant'),
('apt-003', 'Harbour View Loft', '8 Marina Street, Oniru Estate', 1, 320000, 'maintenance', 'Deep cleaning in progress');

-- Sample Rooms
INSERT INTO rooms (id, name, floor, capacity, nightly_rate, status, notes) VALUES
('room-101', 'Executive Suite 101', '10', 2, 95000, 'occupied', 'VIP guest checkout on Friday'),
('room-205', 'Deluxe Room 205', '12', 3, 62000, 'ready', 'Welcome basket prepared'),
('room-308', 'Standard Room 308', 'Executive Wing', 1, 45000, 'cleaning', 'Deep clean scheduled 3 PM');

-- Sample Guests
INSERT INTO guests (id, full_name, apartment, phone_number, email, contract_start, contract_end, monthly_rent, security_deposit, notes) VALUES
('guest-001', 'Amina Yusuf', 'Victoria Island Suites', '+234 803 123 4567', 'amina.yusuf@example.com', NOW() - INTERVAL '120 days', NOW() + INTERVAL '245 days', 650000, 650000, 'Prefers monthly reminders via WhatsApp.'),
('guest-002', 'John Obi', 'Palm Grove Residences', '+234 809 555 2211', NULL, NOW() - INTERVAL '280 days', NOW() + INTERVAL '80 days', 450000, 450000, 'Has outstanding utility bills to settle.');

-- Sample Guest Documents
INSERT INTO guest_documents (id, guest_id, title, uploaded_at, file_name, file_extension, file_size, note) VALUES
('doc-001', 'guest-001', 'Signed tenancy agreement', NOW() - INTERVAL '120 days', 'signed-tenancy-agreement.pdf', 'pdf', 256000, 'Expires with contract');

-- Sample Guest Payments
INSERT INTO guest_payments (id, guest_id, amount, paid_at, method, reference) VALUES
('pay-001', 'guest-001', 650000, NOW() - INTERVAL '30 days', 'Bank transfer', 'INV-0123'),
('pay-002', 'guest-002', 450000, NOW() - INTERVAL '20 days', 'POS payment', NULL);
*/

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- Your database is now ready for realtime CRUD operations.
-- Next steps:
-- 1. Update lib/supabase_config.dart with your Supabase credentials
-- 2. Run 'flutter pub get' to install dependencies
-- 3. Run your Flutter app
