# Theonlybolu

Portfolio site for Theonlybolu. A single static page, no build step.

- `index.html` — the whole site (index, project pages, contact)
- `img/` — project covers and gallery images
- `vendor/` — Preact and htm, loaded locally so the site has no runtime dependencies

## Preview on your computer

1. Open Terminal and go into this folder: `cd theonlybolu`
2. Run: `python3 -m http.server 8000`
3. Open http://localhost:8000 in your browser.

## Deploying

The Vercel project is linked to this repo, so every push to `main` deploys automatically.

Website by Theonlybolu — https://wa.me/2347067902071

## Projects CMS

Projects live in Supabase and are edited at `/admin`.

One-time setup:
1. In your Supabase account, create a project (any name, e.g. `theonlybolu`).
2. Open SQL Editor, paste everything in `supabase/setup.sql`, press Run.
3. Authentication → Users → Add user: `theonlybolu@icloud.com` with a password (tick auto-confirm). Then Authentication → Sign In / Providers: turn off "Allow new users to sign up".
4. In Vercel → theonlybolu → Settings → Environment Variables, add `SUPABASE_URL` and `SUPABASE_ANON_KEY` (Supabase → Project Settings → API). Redeploy.

Until step 4 is done the site shows the projects it was built with.
