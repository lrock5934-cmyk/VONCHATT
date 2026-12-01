# Google AI Studio Import Instructions

## How to Import vonChat Files into Google AI Studio

### Step 1: Open Your AI Studio App
1. Go to [Google AI Studio](https://ai.studio/)
2. Open your existing vonChat project (or create a new one)
3. Click on the **Code** tab

### Step 2: Upload Files
You have two options:

#### Option A: Upload Individual Files (Recommended)
1. In the Code editor, click **"Add File"** for each file you want to update
2. Upload files from the `VONCHAT_UPDATED_FILES` folder
3. **Priority files to update first:**
   - `supabase/schema.sql` (database schema)
   - `src/context/ChatContext.tsx` (authentication logic)
   - `src/lib/firebase.ts` (Firebase config)
   - `src/lib/supabase.ts` (Supabase client)

#### Option B: Replace Entire Project
1. Delete all existing files in your AI Studio project
2. Upload all files from `VONCHAT_UPDATED_FILES/` preserving folder structure
3. Make sure to keep `.env.local` with your actual API keys

### Step 3: Configure Environment Variables
In AI Studio, set these environment variables:
```
VITE_SUPABASE_URL=https://foqsoghrfavskuyjxckc.supabase.co
VITE_SUPABASE_ANON_KEY=your-supabase-anon-key
GEMINI_API_KEY=your-gemini-api-key
```

### Step 4: Apply Database Migration
1. Go to your [Supabase Dashboard](https://supabase.com/dashboard)
2. Open your project (`foqsoghrfavskuyjxckc`)
3. Go to **SQL Editor**
4. Copy and run the contents of `supabase/migrations/001_vonchat_complete.sql`

### Step 5: Test the App
1. Click **"Run"** in AI Studio
2. Test these flows:
   - Sign up with email/password
   - Sign in with Google OAuth
   - Send a direct message
   - Create a group chat
   - Post a status story
   - Update your profile with username

---

## Important Notes

### Firebase Configuration
The `firebase-applet-config.json` file contains your Firebase config. Make sure it matches your Firebase project settings.

### Supabase Configuration
The Supabase URL and anon key should match your project. The anon key is safe to expose in client-side code.

### Username System
- Usernames are auto-generated on sign-up (e.g., "johndoe_a1b2")
- Users can change their username in Profile settings
- Usernames must be 3-24 characters, alphanumeric + underscore only
- Reserved words (admin, support, etc.) are blocked

### Realtime Features
Make sure Supabase Realtime is enabled for:
- `messages` table
- `message_reactions` table
- `statuses` table
- `profiles` table (for online status)

---

## Troubleshooting

### "Cannot find module" errors
- Run `npm install` in the AI Studio terminal

### Firebase auth not working
- Check that authorized domains include your AI Studio domain
- Verify `firebase-applet-config.json` has correct API keys

### Supabase connection failed
- Verify `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` are set
- Check that RLS policies are applied (run the migration SQL)

### Build errors
- Check TypeScript errors in the console
- Ensure all imports resolve correctly
- Verify `tsconfig.json` paths are correct

---

## Support
For issues with the export files, check the `CHANGES_REPORT.md` for detailed technical documentation.