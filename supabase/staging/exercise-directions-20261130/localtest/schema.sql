-- Local scratch copy of the objects rombot_context and the Base library read (PG 17, no prod data except the 149 library rows).
do $r$ begin if not exists (select 1 from pg_roles where rolname = 'anon') then create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls; end if; end $r$;
create extension if not exists "uuid-ossp";
create table public.users (id uuid primary key, full_name text, belt text, platforms text[], portal_role text, subscription_status text);
create table public.assessments (id uuid primary key, user_id uuid, assessed_at timestamptz, rom_total numeric, rom_percentile numeric, worst_joints text[], red_flag_triggered boolean, red_flag_reasons text[], sport text, check_kind text);
create table public.joint_scores (assessment_id uuid, joint_key text, score int, left_value numeric, right_value numeric, asymmetry_pct numeric, asymmetry_flag boolean);
create table public.techniques (id uuid primary key, name text, belt text, category text);
create table public.technique_eligibility (user_id uuid, assessment_id uuid, technique_id uuid, tier text, flag text, limiting_joints text[]);
create table public.game_plans (id uuid primary key, user_id uuid, name text, description text, path_mode text, techniques jsonb, created_at timestamptz, updated_at timestamptz);
create table public.exercises (id uuid primary key default uuid_generate_v4(), joint_key text not null, exercise_type text not null, name text not null, sets smallint, reps text, coaching_cue text, contraindications text[], video_url text, citation text, created_at timestamptz not null default now(), sports text[] not null default array['bjj','general']);
alter table public.exercises enable row level security;
create policy "exercises: public read" on public.exercises for select using (true);
create policy "exercises: service role write" on public.exercises for all using (case when (select current_setting('role')) = 'service_role' then true else false end);
grant select, insert, update, delete on public.exercises to anon, authenticated;
create table public.protocols (id uuid primary key default uuid_generate_v4(), assessment_id uuid, user_id uuid, exercise_id uuid references public.exercises(id), joint_key text, priority_rank smallint);
grant usage on schema public to anon, authenticated, service_role;
grant select on all tables in schema public to service_role;
