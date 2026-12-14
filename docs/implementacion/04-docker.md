# 04 · Docker y aplicación web

Docker se implementó y funcionó en SRV-LNX01. Los archivos de esta guía son los **originales recuperados del servidor** y están en [`configs/docker/`](../../configs/docker/). Lo que **no** es original (plantillas de variables) se indica expresamente.

> De la carpeta de evidencia Docker recuperada se incorporaron el Compose, la aplicación Flask, el Dockerfile, las dependencias, la configuración de Nginx y el reporte de comprobaciones del 13-dic-2026. Los registros (`nginx.log`, `flask.log`, `postgresql.log`) y los `inspect` no forman parte de este repositorio.

## Archivos originales

| Archivo | Para qué sirve |
| --- | --- |
| [`docker-compose.yml`](../../configs/docker/docker-compose.yml) | Define los tres servicios, las redes y el volumen |
| [`app/app.py`](../../configs/docker/app/app.py) | Aplicación Flask: `/` consulta `SELECT version()` en PostgreSQL (reintenta hasta 10 veces, cada 2 s) y `/health` devuelve `{"status":"healthy"}` |
| [`app/Dockerfile`](../../configs/docker/app/Dockerfile) | `python:3.12-slim`, instala las dependencias, crea el usuario del sistema `appuser` y lo usa (`USER appuser`), expone 5000 y arranca `gunicorn --bind 0.0.0.0:5000 --workers 2 app:app` |
| [`app/requirements.txt`](../../configs/docker/app/requirements.txt) | Flask 3.1.0, psycopg2-binary 2.9.10, gunicorn 23.0.0 |
| [`nginx/default.conf`](../../configs/docker/nginx/default.conf) | `listen 80` y `proxy_pass http://app:5000` con las cabeceras `Host`, `X-Real-IP`, `X-Forwarded-For` y `X-Forwarded-Proto` |

## Estructura

| Servicio | Contenedor | Imagen | Puerto | Redes |
| --- | --- | --- | --- | --- |
| `proxy` (Nginx 1.27.5) | `reto5-proxy-1` | `nginx:1.27-alpine` | **`10.10.3.20:80`** → 80, único puerto publicado | `frontend` |
| `app` (Flask con Gunicorn) | `reto5-app-1` | `reto5-app` (construida desde `./app`) | 5000 interno | `frontend`, `backend` |
| `db` (PostgreSQL 16) | `reto5-db-1` | `postgres:16-alpine` | 5432 interno, **sin publicación** | `backend` |

- **Redes** (proyecto `reto5`): `reto5_frontend` (bridge, `172.19.0.0/16`, contiene `proxy` y `app`) y `reto5_backend` (bridge, `172.20.0.0/16`, **`internal: true`**, contiene `app` y `db`). `docker network ls` lista además `reto5_default`, sin contenedores del compose actual.
- **Persistencia:** volumen externo `reto5_pgdata` montado en `/var/lib/postgresql/data` de `db`.
- **Credenciales:** `app` y `db` leen sus variables de `app.env` y `db.env`, que no se incluyen. Las variables que usa el código están en [`app.env.example`](../../configs/docker/app.env.example); [`db.env.example`](../../configs/docker/db.env.example) es una plantilla genérica.
- **Usuario sin privilegios:** el compose no fija `user:`; el usuario `appuser` proviene del Dockerfile y se verificó con `docker inspect` ([captura](../../evidencias/capturas/docker/Captura_sesion_2026-12-10_221933.png)).
- **Versiones del servidor** (reporte del 13-dic): Docker Engine 29.1.3 y Docker Compose 2.40.3.

> El Nginx de Docker es un proxy **inverso** de la aplicación. No debe confundirse con Squid, que fue una propuesta anterior para la salida a Internet.

## Cadena DOCKER-USER

Docker inserta sus propias reglas de reenvío antes de las de UFW, por lo que un puerto publicado puede quedar accesible aunque UFW diga lo contrario. Por eso se filtró de forma explícita en `DOCKER-USER` ([Fig. 13](../../evidencias/capturas/informe/Fig13_UFW-y-DOCKER-USER.png) y [Fig. 14](../../evidencias/capturas/informe/Fig14_puertos-en-escucha-y-contenedores.png)):

```text
-N DOCKER-USER
-A DOCKER-USER -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A DOCKER-USER -s 10.10.4.0/24 -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j ACCEPT
-A DOCKER-USER -s 10.10.2.0/24 -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j ACCEPT
-A DOCKER-USER -p tcp -m conntrack --ctstate NEW --ctorigdstport 80 -j DROP
-A DOCKER-USER -j RETURN
```

Estas reglas no están en el compose. Los archivos no indican cómo se hacen persistentes.

## Desplegar (pasos derivados del compose)

Requieren los archivos `app.env` y `db.env` (no incluidos). Estos pasos se derivan del compose y no se ejecutaron en esta revisión.

```bash
cd configs/docker                     # o la carpeta del proyecto en el servidor
cp app.env.example app.env            # y complete los valores
cp db.env.example db.env              # y complete los valores
docker volume create reto5_pgdata     # el volumen es externo
docker compose up -d --build
docker compose ps
```

## Qué demuestra cada evidencia

| Afirmación | Archivo original | Evidencia |
| --- | --- | --- |
| Solo el proxy publica un puerto, enlazado a `10.10.3.20:80` | `docker-compose.yml` (`ports`) | [`reporte`](../../evidencias/docker/final/reporte_comprobaciones_2026-12-13.txt): contenedores y «Publicación del puerto»; [Fig. 14](../../evidencias/capturas/informe/Fig14_puertos-en-escucha-y-contenedores.png) |
| Flask solo escucha dentro de Docker (5000) | `docker-compose.yml` (sin `ports`), `Dockerfile` | `reporte` (`5000/tcp`); Nmap sin TCP/5000 |
| PostgreSQL sin publicación | `docker-compose.yml` (`db` sin `ports`) | `reporte` (`5432/tcp`); [`publicacion_postgres.json`](../../evidencias/docker/final/publicacion_postgres.json); Nmap sin TCP/5432 |
| `backend` es interna | `docker-compose.yml` (`internal: true`) | `reporte` («Internal=true» y red `reto5_backend`); [`red_backend.json`](../../evidencias/docker/final/red_backend.json) |
| La aplicación no corre como root | `Dockerfile` (`USER appuser`) | [Captura](../../evidencias/capturas/docker/Captura_sesion_2026-12-10_221933.png) |
| Nginx habla con Flask por el nombre `app` | `nginx/default.conf` (`proxy_pass http://app:5000`) | `reporte` («Nginx a Flask»: HTTP 200 de Gunicorn) |
| La configuración de Nginx es válida | `nginx/default.conf` | `reporte`: `nginx -t` correcto |
| Existe `/health` | `app/app.py` | `reporte`: respuesta `{"status":"healthy"}` desde Nginx y desde Flask |
| Los datos persisten | `docker-compose.yml` (volumen `reto5_pgdata`) | `reporte` (volúmenes); [`volumen_pgdata_inspect.json`](../../evidencias/docker/final/volumen_pgdata_inspect.json) |
| Estado inicial inseguro (PostgreSQL publicado) | — | [`evidencias/docker/antes/`](../../evidencias/docker/antes/) |

`estado_contenedores.txt` (evidencia anterior) muestra el proxy en `0.0.0.0:80`: corresponde al estado previo a enlazar el puerto a `10.10.3.20`. Las comprobaciones del 13-dic y la Figura 14 muestran `10.10.3.20:80`.

## Comprobaciones y alcance

**Comprobaciones internas del 13-dic-2026** (desde el servidor; [`reporte`](../../evidencias/docker/final/reporte_comprobaciones_2026-12-13.txt)):

| Prueba | Resultado |
| --- | --- |
| `nginx -t` | Sintaxis correcta |
| Nginx → `/health` desde su contenedor | HTTP 200, `{"status":"healthy"}`, `Server: nginx/1.27.5` |
| Nginx → Flask por `app:5000` | HTTP 200, `Server: gunicorn` |
| Flask `/health` | `{"status":"healthy"}` |
| Red `backend` | `Internal=true` |

**Evidencias anteriores:** Nmap desde VMnet2 (10-dic): `80/tcp` abierto y `22`/`5432` filtrados ([Fig. 15](../../evidencias/capturas/informe/Fig15_Nmap-desde-red-de-usuarios.png)). La matriz (FL-16 y FL-17) cita la verificación funcional de Flask y de la conexión con PostgreSQL. El código devuelve `status: online` y `database: connected` solo si la consulta a PostgreSQL tiene éxito; las salidas originales de esa comprobación y de `pg_isready` no están entre los archivos revisados.

**No validado:** el acceso HTTP desde JUMP01 (`10.10.4.129`) hacia `10.10.3.20:80` presentó *timeout* en la comprobación más reciente. No se presenta como validado, y las pruebas internas satisfactorias no demuestran conectividad desde la red de administración.

## Antes y después

| | Antes | Después |
| --- | --- | --- |
| PostgreSQL | publicado en `0.0.0.0:5432` | sin puerto publicado |
| Credencial de PostgreSQL | valor débil escrito en el compose | en archivos `.env` no incluidos |
| Puertos del host (`ss`) | 22, 80, 5432 | 22, 80 |
| Servicios | `web` (Nginx) y `db` | `proxy`, `app`, `db` |

Evidencias: [`evidencias/docker/antes/`](../../evidencias/docker/antes/) y [`evidencias/docker/final/`](../../evidencias/docker/final/).
