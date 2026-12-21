-- GymNotes: categoría del ejercicio, que le da su color en la app.
-- null = fuerza (los ejercicios de antes, y las versiones de la app que aún no la conocen).
alter table public.gym_exercises add column if not exists category text
  check (category is null or category in ('fuerza', 'calentamiento', 'isometrico'));
comment on column public.gym_exercises.category is 'GymNotes: fuerza (null = fuerza), calentamiento o isometrico; da color al ejercicio.';
