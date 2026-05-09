import { createClient } from '@supabase/supabase-js'

let supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn("⚠️ Manca la configurazione di Supabase! Assicurati di aver creato il file .env alla radice del progetto con VITE_SUPABASE_URL e VITE_SUPABASE_ANON_KEY.");
}

try {
  new URL(supabaseUrl);
} catch (e) {
  console.warn("⚠️ VITE_SUPABASE_URL non è un URL valido. Uso un URL di default.");
  supabaseUrl = 'https://placeholder.supabase.co';
}

export const supabase = createClient(
  supabaseUrl || 'https://placeholder.supabase.co', 
  supabaseAnonKey || 'placeholder'
);
