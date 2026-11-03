import { createClient } from '@supabase/supabase-js';

// Set in .env.local (local) or Vercel project settings (deployed). Never commit these.
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_ANON_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!SUPABASE_URL || !SUPABASE_ANON_KEY) {
  throw new Error('Missing VITE_SUPABASE_URL or VITE_SUPABASE_ANON_KEY. See .env.example.');
}

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
