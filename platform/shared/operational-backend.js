// MyDigi operational portal client. Public key only; all access is controlled by RLS.
(function () {
  const SUPABASE_URL = "https://wcsnpazppvuwyzohxxpx.supabase.co";
  const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_AVgubLwTu7OvaaEt4PBmFA_88DCYe2O";
  if (!window.supabase || !window.supabase.createClient) { console.error("Supabase JS library did not load."); return; }
  window.myDigiSupabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY);
})();