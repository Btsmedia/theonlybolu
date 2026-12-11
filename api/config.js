// Hands the browser the public Supabase settings you add in Vercel (Settings > Environment Variables).
// Both values are safe to expose: the anon key can only do what the database rules allow.
export default function handler(req, res) {
  res.setHeader('Cache-Control', 'public, max-age=60');
  res.status(200).json({
    url: process.env.SUPABASE_URL || '',
    anonKey: process.env.SUPABASE_ANON_KEY || '',
  });
}
