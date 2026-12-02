-- רשימת ערים נוספות שמנהל מוסיף מהאתר. האפליקציה בשטח מוסיפה אותן להצעות של שדה "עיר".
-- הרצה: Supabase ← SQL Editor ← הדבקה ← Run. אפשר להריץ שוב בלי נזק.

create table if not exists public.extra_cities (
  name       text primary key,
  added_by   uuid default auth.uid(),
  created_at timestamptz default now()
);

alter table public.extra_cities enable row level security;

-- קריאה: כולם (האפליקציה בשטח צריכה את הרשימה, גם לפני התחברות)
drop policy if exists extra_cities_read on public.extra_cities;
create policy extra_cities_read on public.extra_cities
  for select to anon, authenticated using (true);

-- הוספה ומחיקה: רק מנהלים (admin / manager)
drop policy if exists extra_cities_insert on public.extra_cities;
create policy extra_cities_insert on public.extra_cities
  for insert to authenticated
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('admin', 'manager')));

drop policy if exists extra_cities_delete on public.extra_cities;
create policy extra_cities_delete on public.extra_cities
  for delete to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('admin', 'manager')));

grant select on public.extra_cities to anon, authenticated;
grant insert, delete on public.extra_cities to authenticated;
