-- GymNotes: series de calentamiento (no cuentan para récords ni volumen).
-- Una serie con done_at nulo está planificada pero aún no hecha.
alter table public.gym_sets add column if not exists warmup boolean not null default false;
