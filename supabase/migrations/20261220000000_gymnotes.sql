-- GymNotes: ejercicios, rutinas, entrenamientos y series.
-- Mismas reglas que el resto: id creado en el cliente, user_id = auth.uid(),
-- updated_at lo pone el servidor y el borrado es lógico (deleted_at).

create table public.gym_exercises (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null default '',
  -- Qué se apunta en cada serie: peso y repeticiones, solo repeticiones o tiempo.
  kind text not null default 'weight_reps' check (kind in ('weight_reps', 'reps', 'time')),
  rest_seconds integer not null default 90 check (rest_seconds between 0 and 3600),
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.gym_routines (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null default '',
  -- Ejercicios de la rutina, en orden (lista de ids de gym_exercises).
  exercise_ids jsonb not null default '[]'::jsonb check (jsonb_typeof(exercise_ids) = 'array'),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.gym_workouts (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  routine_id uuid,
  name text not null default '',
  -- Ejercicios del entrenamiento, en orden (copiados de la rutina y los añadidos).
  exercise_ids jsonb not null default '[]'::jsonb check (jsonb_typeof(exercise_ids) = 'array'),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  notes text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table public.gym_sets (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  workout_id uuid not null,
  exercise_id uuid not null,
  sort_order integer not null default 0,
  weight numeric(7, 2) check (weight is null or weight >= 0),
  reps integer check (reps is null or reps >= 0),
  seconds integer check (seconds is null or seconds >= 0),
  done_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

do $$
declare
  t text;
begin
  foreach t in array array['gym_exercises', 'gym_routines', 'gym_workouts', 'gym_sets'] loop
    execute format(
      'create trigger %1$s_updated_at before insert or update on public.%1$I
         for each row execute function public.asignar_updated_at()', t);
    execute format('create index %1$s_user_updated on public.%1$I (user_id, updated_at)', t);
    execute format('alter table public.%I enable row level security', t);
    execute format('alter table public.%I force row level security', t);
    execute format(
      'create policy "%1$s: leer las mías" on public.%1$I for select to authenticated
         using ((select auth.uid()) = user_id)', t);
    execute format(
      'create policy "%1$s: crear las mías" on public.%1$I for insert to authenticated
         with check ((select auth.uid()) = user_id)', t);
    execute format(
      'create policy "%1$s: cambiar las mías" on public.%1$I for update to authenticated
         using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update on public.%I to authenticated', t);
    execute format('alter publication supabase_realtime add table public.%I', t);
  end loop;
end;
$$;

create index gym_sets_exercise on public.gym_sets (user_id, exercise_id, created_at);
-- No hay política de DELETE: el borrado es lógico (deleted_at).
