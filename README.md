<h1 align="center">Servidor</h1>

<p align="center">La base de datos y el conector de IA que comparten Calendario, Recordatorios y Notas.</p>

<p align="center"><a href="README.en.md">Read in English</a></p>

Las tres apps ([calendario](https://github.com/danieldiaz06/calendario),
[recordatorios](https://github.com/danieldiaz06/recordatorios), [notas](https://github.com/danieldiaz06/notas))
son independientes, pero usan la misma cuenta y los mismos datos. Todo lo del servidor (Supabase) vive aquí,
en un solo sitio, para que no haya tres versiones de la misma base de datos.

## Qué hay

- `supabase/migrations`: las tablas, con seguridad por filas (RLS): cada usuario solo ve lo suyo.
- `supabase/functions/asistente`: el **conector MCP** para usar tus datos desde Claude u otra IA.
- `supabase/functions/suscripciones`: actualiza cada hora los calendarios suscritos (`.ics`).
- `supabase/tests`: tests de RLS y del conector (`supabase test db`), y `supabase/e2e` la prueba completa del conector.

## Usar tus datos desde Claude (u otra IA)

![Conector de IA](docs/screenshots/ai-connector.png)

Con el conector, tu asistente puede ver y cambiar eventos, recordatorios y notas cuando se lo pides
(«apúntame el dentista el jueves a las 17:30», «¿qué tengo la semana que viene?»).

1. En cualquiera de las apps, pulsa el icono del robot (junto a sincronizar) › **Crear enlace** › **Copiar enlace**. El enlace solo se muestra una vez.
2. En Claude, en el PC (app de escritorio o claude.ai): **Ajustes › Conectores › Añadir conector personalizado**, pega el enlace y guarda.
3. Listo: el conector queda en tu cuenta de Claude y funciona también en la app de Claude del iPhone.

Puede hacer lo mismo que las apps: repeticiones, papelera, calendarios, listas y carpetas, notas con
formato e imágenes, festivos y días importantes. Quien tenga el enlace puede cambiar tus datos: no lo
compartas. Desde la app ves cuándo se usó cada enlace y puedes desactivarlo.

## Desarrollo

- `supabase start` y `supabase test db` para los tests de RLS.
- `deno test supabase/functions/asistente/` y `deno test supabase/functions/suscripciones/`.
- GitHub Actions lo prueba todo en cada push (`.github/workflows/pruebas.yml`).
- Decisiones de diseño: `DECISIONES.md`.

## Licencia

[MIT](LICENSE)
