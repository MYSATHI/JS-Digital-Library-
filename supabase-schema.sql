-- Starter schema only. Review and test before production.
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);
create table public.seats (
  seat_number int primary key check (seat_number between 1 and 80),
  label text not null,
  active boolean not null default true
);
insert into public.seats(seat_number,label)
select n, 'Seat ' || lpad(n::text,2,'0') from generate_series(1,80) n
on conflict do nothing;

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  guest_name text not null,
  phone text not null,
  seat_number int not null references public.seats(seat_number),
  booking_date date not null,
  time_slot text not null check (time_slot in ('Full day','Morning','Afternoon','Evening','Night')),
  status text not null default 'requested' check (status in ('requested','approved','rejected','cancelled')),
  created_at timestamptz not null default now()
);
create table public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  description text,
  file_path text,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.tests (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  duration_minutes int not null default 15,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);
create table public.questions (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id) on delete cascade,
  question_text text not null,
  options jsonb not null,
  correct_option int not null,
  explanation text
);
create table public.attempts (
  id uuid primary key default gen_random_uuid(),
  test_id uuid not null references public.tests(id),
  user_id uuid not null references auth.users(id) on delete cascade,
  score int not null default 0,
  total_questions int not null,
  submitted_at timestamptz not null default now()
);
create table public.notices (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.seats enable row level security;
alter table public.bookings enable row level security;
alter table public.resources enable row level security;
alter table public.tests enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;
alter table public.notices enable row level security;

-- Helper: admin role is assigned only by a trusted administrator.
create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin') $$;

create policy "profiles read own or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_admin());
create policy "profiles update own" on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid() and role = 'student');
create policy "seats public read" on public.seats for select to anon, authenticated using (true);
create policy "seats admin manage" on public.seats for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "bookings read own or admin" on public.bookings for select to authenticated
using (user_id = auth.uid() or public.is_admin());
create policy "bookings create own" on public.bookings for insert to authenticated
with check (user_id = auth.uid());
create policy "bookings admin manage" on public.bookings for update to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "resources published read" on public.resources for select to anon, authenticated
using (is_published = true or public.is_admin());
create policy "resources admin manage" on public.resources for all to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "tests published read" on public.tests for select to anon, authenticated
using (is_published = true or public.is_admin());
create policy "questions published test read" on public.questions for select to authenticated
using (exists(select 1 from public.tests t where t.id = test_id and t.is_published = true) or public.is_admin());
create policy "tests admin manage" on public.tests for all to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "questions admin manage" on public.questions for all to authenticated
using (public.is_admin()) with check (public.is_admin());
create policy "attempts own or admin read" on public.attempts for select to authenticated
using (user_id = auth.uid() or public.is_admin());
create policy "attempts own insert" on public.attempts for insert to authenticated
with check (user_id = auth.uid());
create policy "notices published read" on public.notices for select to anon, authenticated
using (is_published = true or public.is_admin());
create policy "notices admin manage" on public.notices for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- IMPORTANT:
-- Add a secure server-side booking function/transaction to prevent overlapping
-- approved/requested bookings for the same seat/date/time slot.
-- Do not expose correct answers in public quiz payloads before submission.
-- Do not allow public users to set profiles.role = 'admin'.
