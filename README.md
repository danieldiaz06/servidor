<h1 align="center">Servidor</h1>

<p align="center">The database and AI connector shared by Calendario, Recordatorios and Notas.</p>

<p align="center"><a href="README.es.md">Leer en español</a></p>

The three apps ([calendario](https://github.com/danieldiaz06/calendario),
[recordatorios](https://github.com/danieldiaz06/recordatorios), [notas](https://github.com/danieldiaz06/notas))
are independent but share one account and one set of data. Everything server-side (Supabase) lives
here, in one place, so there is a single source of truth for the database.

## Contents

- `supabase/migrations`: the schema, with row-level security (each user only sees their own rows).
- `supabase/functions/asistente`: an **MCP connector** so an AI assistant (Claude or others) can read and change your events, reminders and notes on request.
- `supabase/functions/suscripciones`: refreshes subscribed `.ics` calendars every hour.
- `supabase/tests` (RLS and connector tests, `supabase test db`) and `supabase/e2e` (end-to-end connector test).

![AI connector](docs/screenshots/ai-connector.png)

## Development

`supabase start` and `supabase test db`; `deno test supabase/functions/<name>/`. GitHub Actions runs
everything on each push.

## License

[MIT](LICENSE)
