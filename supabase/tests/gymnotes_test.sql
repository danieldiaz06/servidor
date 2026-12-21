-- GymNotes: un usuario no puede leer ni modificar los datos de otro.
-- Se ejecuta con: npx supabase test db
begin;
create extension if not exists pgtap with schema extensions;
select plan(11);

insert into auth.users (id, email, aud, role)
values
  ('11111111-1111-1111-1111-111111111111', 'ana@example.com', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'luis@example.com', 'authenticated', 'authenticated');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

insert into public.gym_exercises (id, name) values ('c0000000-0000-0000-0000-000000000001', 'Press banca');
insert into public.gym_routines (id, name, exercise_ids)
  values ('c0000000-0000-0000-0000-000000000002', 'Empuje', '["c0000000-0000-0000-0000-000000000001"]');
insert into public.gym_workouts (id, name) values ('c0000000-0000-0000-0000-000000000003', 'Empuje');
insert into public.gym_sets (id, workout_id, exercise_id, weight, reps)
  values ('c0000000-0000-0000-0000-000000000004', 'c0000000-0000-0000-0000-000000000003',
          'c0000000-0000-0000-0000-000000000001', 60, 8);

select is((select count(*)::int from public.gym_sets), 1, 'Ana ve su serie');
select is((select user_id from public.gym_sets), '11111111-1111-1111-1111-111111111111'::uuid, 'user_id se asigna solo');

select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);

select is((select count(*)::int from public.gym_exercises), 0, 'Luis no ve ejercicios de Ana');
select is((select count(*)::int from public.gym_routines), 0, 'Luis no ve rutinas de Ana');
select is((select count(*)::int from public.gym_workouts), 0, 'Luis no ve entrenamientos de Ana');
select is((select count(*)::int from public.gym_sets), 0, 'Luis no ve series de Ana');

update public.gym_sets set reps = 99 where id = 'c0000000-0000-0000-0000-000000000004';
delete from public.gym_sets;

select throws_ok(
  $$ insert into public.gym_exercises (id, name) values ('c0000000-0000-0000-0000-000000000001', 'pisado')
     on conflict (id) do update set name = excluded.name $$,
  '42501', null, 'Luis no puede sobrescribir el ejercicio de Ana con upsert');

select throws_ok(
  $$ insert into public.gym_exercises (id, name, kind) values ('d0000000-0000-0000-0000-000000000001', 'x', 'otro') $$,
  '23514', null, 'El tipo de ejercicio se valida');

select throws_ok(
  $$ insert into public.gym_exercises (id, name, category) values ('d0000000-0000-0000-0000-000000000002', 'x', 'cardio') $$,
  '23514', null, 'La categoría del ejercicio se valida');

reset role;
select is((select reps from public.gym_sets), 8, 'La serie de Ana sigue intacta');
select is((select count(*)::int from public.gym_sets where deleted_at is null), 1, 'Nadie ha borrado nada');

select * from finish();
rollback;
