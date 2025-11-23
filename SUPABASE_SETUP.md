# Supabase Setup Guide

This guide will help you set up Supabase for your Flutter Apartment Management app with realtime CRUD operations.

## Prerequisites

1. A Supabase account (sign up at https://supabase.com)
2. Flutter SDK installed
3. This Flutter project

## Step 1: Create a Supabase Project

1. Go to https://app.supabase.com
2. Click "New Project"
3. Fill in your project details:
   - **Name**: Choose a name (e.g., "apartment-management")
   - **Database Password**: Create a strong password (save it securely)
   - **Region**: Choose the closest region to your users
4. Click "Create new project" and wait for setup to complete

## Step 2: Get Your API Credentials

1. In your Supabase project dashboard, go to **Settings** > **API**
2. Copy the following values:
   - **Project URL** (e.g., `https://xxxxxxxxxxxxx.supabase.co`)
   - **anon/public key** (starts with `eyJ...`)

## Step 3: Configure Your Flutter App

1. Open `lib/supabase_config.dart`
2. Replace the placeholder values:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

## Step 4: Create Database Tables

1. In your Supabase dashboard, go to **SQL Editor**
2. Click "New query"
3. Copy and paste the SQL from `supabase_schema.sql` (in this directory)
4. Click "Run" to execute the SQL

This will create:
- `apartments` table
- `rooms` table
- `guests` table
- `guest_documents` table
- `guest_payments` table
- Realtime subscriptions enabled on all tables
- Row Level Security (RLS) policies for public access

## Step 5: Enable Realtime

1. Go to **Database** > **Replication** in your Supabase dashboard
2. Make sure the following tables have realtime enabled:
   - ✅ apartments
   - ✅ rooms
   - ✅ guests
   - ✅ guest_documents
   - ✅ guest_payments

## Step 6: Install Dependencies

Run the following command in your project directory:

```bash
flutter pub get
```

## Step 7: Run Your App

```bash
flutter run
```

## How Realtime Works

Your app now has realtime CRUD operations:

### **Apartments, Rooms, and Guests**
- When you **create** an item, it's instantly added to Supabase
- When you **update** an item, changes sync immediately
- When you **delete** an item, it's removed in realtime
- All connected devices see changes **instantly** via Supabase Realtime

### **Under the Hood**
- Each controller subscribes to its table's realtime stream
- When data changes in Supabase, the stream emits new data
- The UI automatically updates via `notifyListeners()`
- No manual refresh needed!

## Testing Realtime

To test realtime functionality:

1. Run your app on two devices/emulators
2. Create/update/delete an apartment on Device 1
3. Watch it appear/update/disappear on Device 2 instantly!

You can also test by:
- Opening Supabase Table Editor in your browser
- Making changes directly in the table
- Watching your app update in realtime

## Database Schema Overview

### **apartments**
- id (text, primary key)
- name (text)
- address (text)
- bedrooms (integer)
- monthly_rent (numeric)
- status (text: 'available', 'occupied', 'maintenance')
- notes (text, nullable)

### **rooms**
- id (text, primary key)
- name (text)
- floor (text)
- capacity (integer)
- nightly_rate (numeric)
- status (text: 'ready', 'occupied', 'cleaning')
- notes (text, nullable)

### **guests**
- id (text, primary key)
- full_name (text)
- apartment (text)
- phone_number (text)
- email (text, nullable)
- contract_start (timestamp)
- contract_end (timestamp)
- monthly_rent (numeric)
- security_deposit (numeric)
- notes (text, nullable)

### **guest_documents**
- id (text, primary key)
- guest_id (text, foreign key → guests.id)
- title (text)
- uploaded_at (timestamp)
- file_name (text)
- file_extension (text)
- file_size (integer)
- note (text, nullable)

### **guest_payments**
- id (text, primary key)
- guest_id (text, foreign key → guests.id)
- amount (numeric)
- paid_at (timestamp)
- method (text)
- reference (text, nullable)

## Security Notes

⚠️ **Important**: The current setup uses public access (no authentication) for simplicity. For production:

1. Enable Supabase Authentication
2. Update RLS policies to restrict access to authenticated users
3. Add user-based filtering (e.g., users can only see their own data)

## Troubleshooting

### "Failed to load data from repository"
- Check your Supabase URL and anon key in `supabase_config.dart`
- Verify tables exist in Supabase dashboard
- Check internet connection

### "Realtime subscription error"
- Ensure realtime is enabled for all tables
- Check Supabase project status (not paused)
- Verify table names match exactly

### Data not syncing in realtime
- Confirm realtime is enabled in Database > Replication
- Check browser console for errors
- Try restarting the app

## Next Steps

- Add authentication (Supabase Auth)
- Implement Row Level Security for multi-user support
- Add file storage for guest documents (Supabase Storage)
- Set up database backups
- Add indexes for better performance

## Support

- Supabase Docs: https://supabase.com/docs
- Flutter Supabase Package: https://pub.dev/packages/supabase_flutter
