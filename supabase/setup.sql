-- Theonlybolu portfolio CMS. Paste all of this into Supabase > SQL Editor and press Run, once.

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  position int not null default 0,
  published boolean not null default true,
  name text not null,
  kind text not null default '',
  sector text not null default '',
  sector_long text not null default '',
  headline text not null default '',
  year text not null default '',
  roles text not null default '',
  description text not null default '',
  url text not null default '',
  bg text not null default '#2B2A27',
  ink text not null default '#F4F2EE',
  team jsonb not null default '[]',
  images jsonb not null default '{}',
  updated_at timestamptz not null default now()
);

-- Only this email can change anything; everyone can read published projects.
create or replace function public.is_portfolio_admin() returns boolean
language sql stable as $$ select coalesce(auth.jwt() ->> 'email', '') = 'theonlybolu@icloud.com' $$;

create or replace function public.touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists projects_touch on public.projects;
create trigger projects_touch before update on public.projects for each row execute function public.touch_updated_at();

alter table public.projects enable row level security;
drop policy if exists "read published" on public.projects;
create policy "read published" on public.projects for select using (published or public.is_portfolio_admin());
drop policy if exists "admin insert" on public.projects;
create policy "admin insert" on public.projects for insert to authenticated with check (public.is_portfolio_admin());
drop policy if exists "admin update" on public.projects;
create policy "admin update" on public.projects for update to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());
drop policy if exists "admin delete" on public.projects;
create policy "admin delete" on public.projects for delete to authenticated using (public.is_portfolio_admin());

-- Public bucket for images uploaded from the admin.
insert into storage.buckets (id, name, public) values ('project-images', 'project-images', true) on conflict (id) do nothing;
drop policy if exists "project images read" on storage.objects;
create policy "project images read" on storage.objects for select using (bucket_id = 'project-images');
drop policy if exists "project images write" on storage.objects;
create policy "project images write" on storage.objects for insert to authenticated with check (bucket_id = 'project-images' and public.is_portfolio_admin());
drop policy if exists "project images change" on storage.objects;
create policy "project images change" on storage.objects for update to authenticated using (bucket_id = 'project-images' and public.is_portfolio_admin());
drop policy if exists "project images remove" on storage.objects;
create policy "project images remove" on storage.objects for delete to authenticated using (bucket_id = 'project-images' and public.is_portfolio_admin());

-- Your current 15 projects, so the site looks the same on day one.
insert into public.projects (position, name, kind, sector, sector_long, headline, year, roles, description, url, bg, ink, team, images)
select * from (values
(0, 'Azalea', 'Ecommerce', 'Retail', 'Retail · Home & living', 'A home-goods brand, selling from its own store.', '2026', 'ECOMMERCE DESIGN
NEXT.JS + SUPABASE
PAYSTACK CHECKOUT', 'Home finds and decor for students and homeowners in Ile-Ife. Custom store on Next.js and Supabase, Paystack checkout, WhatsApp support.', 'https://theazalea.com.ng', '#4B2A7B', '#F3EEFB', '[]'::jsonb, '{"cover": "/img/azalea-cover.jpg", "hover": "/img/azalea-hover.jpg", "main": "/img/azalea-main.jpg", "mob1": "/img/azalea-mob1.jpg", "mob2": "/img/azalea-mob2.jpg", "ph1": "/img/azalea-ph1.jpg", "ph2": "/img/azalea-ph2.jpg", "ph3": "/img/azalea-ph3.jpg", "wide": "/img/azalea-wide.jpg", "sq1": "/img/azalea-sq1.jpg", "sq2": "/img/azalea-sq2.jpg", "sq3": "/img/azalea-sq3.jpg", "sq4": "/img/azalea-sq4.jpg", "p1": "/img/azalea-p1.jpg", "p2": "/img/azalea-p2.jpg", "bleed": "/img/azalea-bleed.jpg", "close": "/img/azalea-close.jpg"}'::jsonb),
(1, 'Onera Portal', 'Web app', 'SaaS', 'SaaS · Creative services', 'Contracts, invoices and clients. One login.', '2026', 'PRODUCT DESIGN
UI/UX DESIGN
WORKING PROTOTYPE', 'A client portal and back office for studios: e-sign, invoices, projects, calls and messages in one place. Built to become a SaaS.', '', '#E9EEF3', '#111111', '[]'::jsonb, '{"cover": "/img/onera-cover.jpg", "hover": "/img/onera-hover.jpg", "main": "/img/onera-main.jpg", "mob1": "/img/onera-mob1.jpg", "mob2": "/img/onera-mob2.jpg", "ph1": "/img/onera-ph1.jpg", "ph2": "/img/onera-ph2.jpg", "ph3": "/img/onera-ph3.jpg", "wide": "/img/onera-wide.jpg", "sq1": "/img/onera-sq1.jpg", "sq2": "/img/onera-sq2.jpg", "sq3": "/img/onera-sq3.jpg", "sq4": "/img/onera-sq4.jpg", "p1": "/img/onera-p1.jpg", "p2": "/img/onera-p2.jpg", "bleed": "/img/onera-bleed.jpg", "close": "/img/onera-close.jpg"}'::jsonb),
(2, 'Jumpa', 'Mobile app', 'Fintech', 'Fintech · Cross-border payments', 'Sending money, as easy as a chat.', '2026', 'PRODUCT STRATEGY
UX DESIGN
USER FLOWS', 'Cross-border payments for Africa and the diaspora. Send, swap, save and spend from one conversation, built on Stellar.', '', '#0F3D2E', '#EAF4EE', '[{"name": "Bharry", "role": "UI design \u00b7 Design system"}]'::jsonb, '{"cover": "/img/jumpa-cover.jpg"}'::jsonb),
(3, 'Harvey Nash E&P', 'Branding + web', 'Energy', 'Energy · Oil & gas', 'A brand as solid as the pipelines.', '2026', 'BRANDING
WEB DESIGN
DEVELOPMENT', 'Identity and website for a Lagos pipeline surveillance and construction contractor. Serious work, presented seriously.', 'https://harveynashep.com', '#0A0F13', '#E8ECEF', '[{"name": "Ola Dev", "role": "Development"}]'::jsonb, '{"cover": "/img/harvey-cover.jpg"}'::jsonb),
(4, 'Gatepass', 'Ticketing', 'Events', 'Events & ticketing', 'Event to QR ticket in seconds.', '2026', 'PRODUCT PLAN
UI/UX DESIGN
MVP WEB APP', 'My own ticketing product for Nigeria. Find an event, pay in naira, walk in with a QR code.', '', '#141414', '#F4F1EA', '[]'::jsonb, '{"cover": "/img/gatepass-cover.jpg", "hover": "/img/gatepass-hover.jpg", "main": "/img/gatepass-main.jpg", "mob1": "/img/gatepass-mob1.jpg", "mob2": "/img/gatepass-mob2.jpg", "ph1": "/img/gatepass-ph1.jpg", "ph2": "/img/gatepass-ph2.jpg", "ph3": "/img/gatepass-ph3.jpg", "wide": "/img/gatepass-wide.jpg", "sq1": "/img/gatepass-sq1.jpg", "sq2": "/img/gatepass-sq2.jpg", "sq3": "/img/gatepass-sq3.jpg", "sq4": "/img/gatepass-sq4.jpg", "p1": "/img/gatepass-p1.jpg", "p2": "/img/gatepass-p2.jpg", "bleed": "/img/gatepass-bleed.jpg", "close": "/img/gatepass-close.jpg"}'::jsonb),
(5, 'Xentrahub', 'Rebrand + web', 'Marketplace', 'Digital commerce', 'Brighter store. Sellers built in.', '2026', 'ART DIRECTION
UI DESIGN
WEBSITE REBUILD', 'eSIMs, gift cards and refills in a bright new storefront, with Merchant and Child Panels for resellers.', 'https://xentrahub.com', '#1F5BFF', '#FFFFFF', '[{"name": "Obinna Obasi", "role": "Branding"}]'::jsonb, '{"cover": "/img/xentrahub-cover.jpg", "hover": "/img/xentrahub-hover.jpg", "main": "/img/xentrahub-main.jpg", "mob1": "/img/xentrahub-mob1.jpg", "mob2": "/img/xentrahub-mob2.jpg", "ph1": "/img/xentrahub-ph1.jpg", "ph2": "/img/xentrahub-ph2.jpg", "ph3": "/img/xentrahub-ph3.jpg", "wide": "/img/xentrahub-wide.jpg", "sq1": "/img/xentrahub-sq1.jpg", "sq2": "/img/xentrahub-sq2.jpg", "sq3": "/img/xentrahub-sq3.jpg", "sq4": "/img/xentrahub-sq4.jpg", "p1": "/img/xentrahub-p1.jpg", "p2": "/img/xentrahub-p2.jpg", "bleed": "/img/xentrahub-bleed.jpg", "close": "/img/xentrahub-close.jpg"}'::jsonb),
(6, 'Swaae Autos', 'Pre-order site', 'Automotive', 'Automotive', 'Reserve the car before it lands.', '2026', 'WEB DESIGN
PRE-ORDER FLOW', 'Pre-orders for imported cars from the USA, Canada and UAE. Pick from the catalogue, secure it with a deposit.', '', '#C9CDD2', '#111111', '[]'::jsonb, '{"cover": "/img/swaae-cover.jpg", "hover": "/img/swaae-hover.jpg", "main": "/img/swaae-main.jpg", "mob1": "/img/swaae-mob1.jpg", "mob2": "/img/swaae-mob2.jpg", "ph1": "/img/swaae-ph1.jpg", "ph2": "/img/swaae-ph2.jpg", "ph3": "/img/swaae-ph3.jpg", "wide": "/img/swaae-wide.jpg", "sq1": "/img/swaae-sq1.jpg", "sq2": "/img/swaae-sq2.jpg", "sq3": "/img/swaae-sq3.jpg", "sq4": "/img/swaae-sq4.jpg", "p1": "/img/swaae-p1.jpg", "p2": "/img/swaae-p2.jpg", "bleed": "/img/swaae-bleed.jpg", "close": "/img/swaae-close.jpg"}'::jsonb),
(7, 'Unfold', 'Landing page', 'Social', 'Social · Consumer app', 'A landing page that sells the feeling, then the download.', '2026', 'WEB DESIGN', 'Landing page for Unfold, a social app for sharing everyday moments with your people. Big, warm photography up top, the app on show underneath, and one way in: download.', '', '#1E1D1B', '#F4F2EE', '[]'::jsonb, '{"cover": "/img/unfold-cover.jpg", "main": "/img/unfold-main.jpg"}'::jsonb),
(8, 'Nomurah', 'Website', 'Website', 'Website · Launching soon', 'A new home for Nomurah, launching soon.', '2025', 'WEB DESIGN
DEVELOPMENT', 'Website design and build for Nomurah. The full case study goes up the day the site launches.', '', '#1C1C1C', '#F2F2F2', '[{"name": "Ola Dev", "role": "Development"}]'::jsonb, '{}'::jsonb),
(9, 'Blink', 'Mobile app', 'Mobile app', 'Mobile app · UI/UX', 'A mobile app, designed flow by flow.', '2026', 'UI/UX DESIGN
MOBILE APP', 'UI/UX design for the Blink mobile app, from the first rough flows to the final screens. Full case study coming soon.', '', '#6C4CF5', '#FFFFFF', '[{"name": "Bharry", "role": "UI design"}]'::jsonb, '{}'::jsonb),
(10, 'Korrect', 'Mobile app', 'Mobile app', 'Mobile app · UI/UX', 'Every screen of the Korrect app, designed.', '2026', 'UI/UX DESIGN
MOBILE APP', 'UI/UX design for the Korrect mobile app, covering the core flows and the visual system that holds them together. Full case study coming soon.', '', '#0E7C66', '#F1FBF8', '[{"name": "Bharry", "role": "UI design"}]'::jsonb, '{}'::jsonb),
(11, 'Kwikchop', 'Food platform', 'Food', 'Food & hospitality', 'Chefs cook. Kwikchop handles the rest.', '2026', 'SITEMAP
WEBSITE SUITE
DESIGN SYSTEM', 'Orders, payments and delivery for Nigerian chefs. Five portals, one design system.', '', '#E2551B', '#FFF4E2', '[{"name": "Lengz Studio", "role": "Branding"}]'::jsonb, '{}'::jsonb),
(12, 'Glassie', 'Mobile app', 'Beauty', 'Beauty · Skincare', 'Skincare that becomes a habit.', '2026', 'UI DESIGN
PROTOTYPING', 'Twelve screens from skin scan to a gamified daily checklist. Dark, luxurious, fully prototyped.', '', '#F2B8C9', '#3A1D28', '[]'::jsonb, '{}'::jsonb),
(13, 'OAT Digitals', 'Agency website', 'iGaming', 'iGaming · Performance marketing', 'A site that wins betting brands.', '2026', 'WEB DESIGN
DEVELOPMENT', 'Designed and built in code for an iGaming acquisition agency. Clear services, fast pages, one way in: talk to the team.', 'https://oatdigitals.com', '#2B2470', '#FFFFFF', '[{"name": "Jastudio", "role": "Branding"}]'::jsonb, '{}'::jsonb),
(14, 'The Direction Layer', 'Digital product', 'Creator tools', 'Creator economy · Design education', 'AI design direction, for $10.', '2026', 'PRODUCT
OFFER & FUNNEL', 'A kit for brand designers: playbook, prompt vault, canvas, briefs and lexicon. Offer and funnel included.', '', '#F4E04D', '#111111', '[]'::jsonb, '{}'::jsonb)
) v
where not exists (select 1 from public.projects);
