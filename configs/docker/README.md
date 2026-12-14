# Docker: archivos originales de la implementación

Archivos **recuperados del servidor SRV-LNX01** (13-dic-2026). **No son una reconstrucción**: son los que se usaron en el laboratorio. Explicación y evidencias: [`docs/implementacion/04-docker.md`](../../docs/implementacion/04-docker.md).

| Archivo | Contenido |
| --- | --- |
| [`docker-compose.yml`](docker-compose.yml) | Compose original: servicios `proxy`, `app` y `db`, redes `frontend` y `backend` (interna) y volumen externo `reto5_pgdata` |
| [`app/app.py`](app/app.py) | Aplicación Flask (`/` y `/health`) |
| [`app/Dockerfile`](app/Dockerfile) | Imagen de la aplicación (`python:3.12-slim`, usuario sin privilegios `appuser`, Gunicorn) |
| [`app/requirements.txt`](app/requirements.txt) | Flask 3.1.0, psycopg2-binary 2.9.10, gunicorn 23.0.0 |
| [`nginx/default.conf`](nginx/default.conf) | Proxy inverso hacia `app:5000` |
| [`app.env.example`](app.env.example), [`db.env.example`](db.env.example) | **Plantillas** (no originales) de los archivos de variables que el compose espera |

**No se incluyen** `app.env` ni `db.env` reales (contienen credenciales). El compose espera esta disposición de carpetas y los dos archivos `.env` junto a `docker-compose.yml`.
