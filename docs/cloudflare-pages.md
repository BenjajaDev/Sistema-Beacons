# Desplegar SIGNAL en Cloudflare Pages, el droplet y Supabase

Esta guía publica SIGNAL en producción con tres servicios. **Producción se despliega siempre desde `main`**: el trabajo se hace en `develop` y llega a `main` por pull request. Cada merge a `main` publica el sitio solo.

> **El servidor corre en un droplet de DigitalOcean** (antes estuvo en Render): cómo está armado y cómo comprobarlo, en [`docs/despliegue-droplet.md`](despliegue-droplet.md).

> **Nunca compartas las credenciales.** Ni la contraseña de Supabase, ni la clave `service_role`, ni los secretos de abajo van en chats, issues, commits o capturas. Solo viven en el entorno del servidor (el droplet) y en el panel de Cloudflare.

## 0. Cómo se conectan las piezas

```mermaid
flowchart LR
    app["App Android"] -->|"https://tu-dominio/beacons/M/m"| pages
    web["Navegador"] -->|"https://tu-dominio/..."| pages
    subgraph cf ["Cloudflare Pages (tu dominio)"]
        pages["Function<br/>functions/[[path]].ts"]
        cdn[("Estáticos de la landing<br/>JS, CSS, íconos, sw.js")]
        pages -->|"archivos con extensión"| cdn
    end
    pages -->|"HTML, /api, /beacons, panel<br/>+ EDGE_PROXY_SECRET"| servidor["Servidor Express<br/>en el droplet (Caddy)"]
    servidor -->|"DATABASE_URL"| db[("PostgreSQL<br/>Supabase")]
    servidor -->|"service_role"| storage[("Supabase Storage<br/>imágenes")]
```

- **Cloudflare Pages** es la puerta de entrada: tiene el dominio y el HTTPS, y sirve desde su CDN los archivos de la landing. Todo lo demás lo reenvía al servidor con una Function (`functions/[[path]].ts`, lógica en `apps/edge/`).
- **El droplet** corre el servidor Express de siempre: arma el HTML con los datos y el tema, atiende la API, el panel en `/<ADMIN_PATH>` y la app Android. Pages no puede correrlo: el servidor usa librerías nativas (`sharp`, `argon2`), disco para respaldos y límites de intentos en memoria.
- **Supabase** guarda la base de datos y las imágenes. **Solo el servidor se conecta a Supabase.** Cloudflare, el navegador y la app nunca la tocan, así que no hay que configurar nada de Supabase en Cloudflare.

Por qué funciona sin cambiar el frontend: para el navegador todo sale de **un solo dominio**. Las cookies `__Host-` del panel, el CSRF y la CSP siguen igual que en local.

**El secreto compartido (`EDGE_PROXY_SECRET`).** La Function lo envía en cada petición y el servidor rechaza con 404 lo que llegue sin él. Así nadie puede saltarse Cloudflare entrando directo a `api.proyectosignal.cl` (o a la IP del droplet), ni inventar su IP para esquivar los límites de intentos. La única excepción es `/api/health`, que sirve para saber si el servidor está vivo.

## 1. Lo que vas a necesitar

| Qué                        | Para qué                                        | Costo aproximado                                       |
| -------------------------- | ----------------------------------------------- | ------------------------------------------------------ |
| Proyecto de Supabase       | Base de datos e imágenes                        | Gratis (se pausa tras una semana sin uso) o Pro        |
| Un droplet de DigitalOcean | El servidor Express, con Caddy delante          | Según el tamaño; con 2 GB de memoria para compilar     |
| Cuenta de Cloudflare       | Pages, dominio y HTTPS                          | Gratis hasta 100.000 peticiones al día a la Function   |
| Un dominio                 | La dirección pública y la de la app Android     | Según el registrador; aquí está en Cloudflare          |
| El repositorio en GitHub   | Pages despliega desde `main`                    | —                                                      |

El servidor está en el droplet y **no se suspende por falta de uso**: no hace falta un monitor para mantenerlo despierto (sí conviene uno que avise si cae, paso 4.1).

Cada visita a una página pasa por la Function varias veces (el HTML y algunos archivos). Con el plan gratuito de Cloudflare caben del orden de 5.000 a 10.000 páginas vistas al día, más las consultas de la app. Si se acerca al límite, el plan Workers Paid (5 USD/mes) lo sube a 10 millones al mes.

## 2. Preparar Supabase

Sigue [`docs/supabase.md`](supabase.md), pasos 1 a 3 y 7.1–7.2. Al terminar tendrás:

- `DATABASE_URL`: el **Transaction pooler** (puerto `6543`) con `?pgbouncer=true` al final.
- `DIRECT_URL`: el **Session pooler** (puerto `5432`).
- `SUPABASE_URL` (`https://<ref>.supabase.co`) y la secret key (`sb_secret_…`) o la `service_role` heredada.
- El bucket **público** `media` creado en Storage.

Usa siempre las URL de los **poolers**, no la «Direct connection»: esta solo funciona por IPv6, que un droplet no siempre tiene habilitado.

### 2.1 Crear las tablas y cargar los datos iniciales (una sola vez)

Hazlo desde tu computador, con un `server/.env` que apunte a Supabase ([`docs/supabase.md`](supabase.md), pasos 4 a 6):

```bash
npm run db:deploy        # crea las tablas
npm run import:beacons   # beacons históricos
npm run seed             # cuentas del panel (con SEED_* reales y contraseñas temporales), identidad visual y secciones
```

Después de esto, las migraciones nuevas se aplican al publicar una versión del servidor (`npm run db:deploy`). `import:beacons` y `seed` no vuelven a hacer falta.

## 3. Generar los secretos de producción

En tu computador:

```bash
npm run secret
```

De lo que imprime, para producción usa **solo** `ADMIN_PATH` y `EDGE_PROXY_SECRET` (`JWT_SECRET` y `CSRF_SECRET` también deben ser nuevos y distintos entre sí; `npm run secret` los imprime). Guárdalos en tu gestor de contraseñas. **Nunca reutilices los de desarrollo.**

- `ADMIN_PATH` va solo en el servidor (el droplet).
- `EDGE_PROXY_SECRET` va **con el mismo valor** en el servidor y en Cloudflare.

## 4. El servidor en el droplet

El servidor Express corre en un droplet de DigitalOcean (`165.22.147.100`), con Caddy delante que da el HTTPS en **`https://api.proyectosignal.cl`**. Esa dirección es el origen: es el `BACKEND_ORIGIN` del paso 5. Cómo está armado, cómo comprobarlo y qué falta documentar: [`docs/despliegue-droplet.md`](despliegue-droplet.md).

El servidor lee sus variables del entorno del droplet (nunca del repositorio). Son estas:

| Variable                                         | Valor                                                                                                            |
| ------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| `NODE_ENV`, `PORT`, `COOKIE_SECURE`, `TRUST_PROXY` | `production`, `3000`, `true` y `1` (un salto de proxy: Caddy).                                                  |
| `ADMIN_PATH`, `EDGE_PROXY_SECRET`                | Los del paso 3.                                                                                                  |
| `JWT_SECRET`, `CSRF_SECRET`                      | Nuevos, distintos entre sí (`npm run secret`).                                                                   |
| `SITE_URL`                                       | Tu dominio con `https://` y sin `/` final: `https://www.proyectosignal.cl`.                                      |
| `DATABASE_URL`                                   | Transaction pooler, puerto 6543, con `?pgbouncer=true`. Sin comillas.                                            |
| `DIRECT_URL`                                     | Session pooler, puerto 5432. Sin comillas.                                                                       |
| `STORAGE_DRIVER`, `SUPABASE_BUCKET`              | `supabase` y `media`.                                                                                            |
| `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`      | `https://<ref>.supabase.co` y la secret key (`sb_secret_…`) o la `service_role` heredada.                        |
| `BACKUP_INTERVAL_HOURS`                          | Con disco propio puede respaldar solo (`24`); guarda copias fuera del droplet. `0` lo desactiva.                 |

Para publicar una versión, el servidor se compila con `npm ci --include=dev && npm run build`, se aplican las migraciones con `npm run db:deploy` y se reinicia. Comprobaciones del origen:

```bash
curl https://api.proyectosignal.cl/api/health
# {"ok":true,"db":"ok"}
curl https://api.proyectosignal.cl/beacons/1/1
# {"error":"No encontrado","code":"NOT_FOUND"}   ← correcto: sin pasar por Cloudflare no responde
```

### 4.1 Un monitor que avise si cae (recomendado)

El droplet no se duerme, pero conviene saber cuándo se cae:

1. Crea una cuenta en [UptimeRobot](https://uptimerobot.com) (o un servicio parecido).
2. **New monitor → HTTP(s)**, con la URL `https://api.proyectosignal.cl/api/health/live` y un intervalo de **5 minutos**.
3. Te avisa por correo si el servidor deja de responder.

Usa `/api/health/live` y no otra ruta: es la única que responde sin pasar por Cloudflare y no consulta la base.

## 5. Crear el sitio en Cloudflare Pages

1. En [dash.cloudflare.com](https://dash.cloudflare.com), entra a **Workers & Pages** y pulsa **Create application**. Elige la pestaña o el enlace de **Pages** (no Workers) y luego **Connect to Git** (o **Import an existing Git repository**).
2. Autoriza GitHub y elige el repositorio `Sistema-Beacons`.
3. Configura el build:

   | Campo                  | Valor                    |
   | ---------------------- | ------------------------ |
   | Production branch      | `main`                   |
   | Framework preset       | `None`                   |
   | Build command          | `npm run build:pages`    |
   | Build output directory | `apps/web/dist/public`   |
   | Root directory         | (vacío: la raíz)         |

   La versión de Node la toma del archivo `.node-version` (24). No hace falta la variable `NODE_VERSION`.

4. En **Environment variables (advanced)**, agrega, para **Production**:

   | Variable            | Tipo                 | Valor                                                 |
   | ------------------- | -------------------- | ----------------------------------------------------- |
   | `BACKEND_ORIGIN`    | Text                 | `https://api.proyectosignal.cl`, sin `/` final.       |
   | `EDGE_PROXY_SECRET` | **Secret** (Encrypt) | El mismo valor que tiene el servidor en el droplet.   |

   Si el asistente no muestra esta sección, crea el proyecto y agrégalas después en **Settings → Variables and Secrets**; luego vuelve a desplegar desde **Deployments → … → Retry deployment**.

5. Pulsa **Save and Deploy**. El build compila la landing, verifica que el bundle público no tenga nada del panel y agrega `404.html` y `sin-servidor.html`.
6. **Desactiva las vistas previas:** **Settings → Builds → Branch control → Preview branch: None**. Una vista previa usaría el mismo servidor y la misma base de producción y mostraría el sitio de producción igual, así que no aporta y solo suma riesgo.

### 5.1 Conectar tu dominio

1. En el proyecto de Pages: **Custom domains → Set up a custom domain** y escribe tu dominio (`signal.cl` o `www.signal.cl`).
2. Si el dominio está en Cloudflare, el registro DNS se crea solo. Si no, Cloudflare indica el `CNAME` que debes crear en tu proveedor.
3. Espera a que el estado diga **Active** (el certificado HTTPS se emite solo).
4. Si al crear el servidor usaste la URL `*.pages.dev` como `SITE_URL`, cámbiala ahora en el entorno del servidor por tu dominio y reinicia el servicio.

Entra siempre por el dominio de `SITE_URL`. Desde otra dirección (por ejemplo `*.pages.dev` cuando ya tienes dominio) el sitio se ve, pero el servidor rechaza los formularios y el ingreso al panel por venir de otro origen. Si quieres, redirige `*.pages.dev` a tu dominio con **Rules → Redirect Rules** (o **Bulk Redirects**) de Cloudflare.

## 6. Comprobar el despliegue

Con tu dominio (reemplaza `tu-dominio`):

```bash
curl https://tu-dominio/beacons/1/1          # la ficha: { titulo, descripcion, ubicacion }
curl https://tu-dominio/beacons/99/99        # {"error":"No hay información para el beacon 99-99"}
curl -I https://tu-dominio/admin             # 404
curl https://tu-dominio/robots.txt           # Sitemap: https://tu-dominio/sitemap.xml
```

En el navegador:

1. Abre `https://tu-dominio/`: la landing se ve con su contenido. En las herramientas de desarrollo, **Network**, los archivos de `/assets/` salen con `cache-control: public, max-age=31536000, immutable`.
2. Abre `https://tu-dominio/<ADMIN_PATH>`, entra con cada cuenta del seed y crea la contraseña definitiva. Luego puedes borrar las variables `SEED_*` de tu `server/.env`.
3. Sube una imagen en el panel y comprueba que aparece en **Supabase → Storage → media** y en el sitio.
4. Instala la PWA desde el navegador del teléfono y prueba sin conexión una página que ya visitaste.

## 7. Conectar la app Android

1. En `BeaconsAndroid/gradle.properties`, deja `signal.urlProduccion` con tu dominio público y `/` final: `https://www.proyectosignal.cl/`. Siempre el dominio (el de Pages), nunca `api.proyectosignal.cl` ni la IP del droplet: el origen rechaza lo que no llega por Cloudflare.
2. La app de producción (build release) solo acepta HTTPS; la excepción de `network_security_config.xml` es solo para el build debug.
3. Ejecuta `npm run catalogo:app` y recompila e instala la app. El contrato `GET /beacons/:major/:minor` no cambia.

## 8. Publicar cambios

1. Trabaja en `develop` y abre un pull request a `main`.
2. Cuando el CI pase y se haga el merge:
   - **Cloudflare Pages** compila y publica la landing.
   - **El servidor** se actualiza en el droplet (compilar, aplicar las migraciones nuevas y reiniciar; ver el paso 4). Las migraciones se aplican antes del reinicio, mientras la versión anterior sigue atendiendo: una migración que borre o renombre columnas debe hacerse en dos despliegues (primero el código que ya no las usa, después la migración). Ya no hay un despliegue automático que espere al CI: publica en el droplet solo después de que el CI de `main` haya pasado.
3. Los dos despliegues terminan en momentos distintos. Mientras tanto no se rompe nada: si el HTML del servidor pide un archivo que Pages todavía no tiene (o ya no tiene), la Function se lo pide al servidor, que tiene los de su propio build.

Para volver atrás: en Pages, **Deployments → la versión anterior → Rollback**; en el servidor, vuelve al commit anterior en el droplet y reinicia. Las migraciones de base de datos no se deshacen solas.

## 9. Probar la Function en tu computador (opcional)

Con el servidor local encendido (`npm run dev`) y un `EDGE_PROXY_SECRET` en `server/.env`:

```bash
npm run build:pages
npx wrangler@4 pages dev apps/web/dist/public --port 8788 \
  --binding BACKEND_ORIGIN=http://localhost:3000 \
  --binding EDGE_PROXY_SECRET=<el-mismo-de-server/.env>
```

Abre `http://localhost:8788`. Para no escribir el secreto en la terminal, ponlo en un archivo `.dev.vars` en la raíz (`EDGE_PROXY_SECRET=...`); git lo ignora. Agrega `SITE_URL=http://localhost:8788` en `server/.env` si vas a entrar al panel por ese puerto.

## Problemas frecuentes

| Síntoma                                                                         | Causa probable                                                                 | Qué hacer                                                                                                     |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------- |
| Todo el sitio responde `{"error":"No encontrado","code":"NOT_FOUND"}`           | `EDGE_PROXY_SECRET` distinto en el servidor y en Cloudflare.                        | Copia el mismo valor en los dos y vuelve a desplegar Pages (**Retry deployment**).                             |
| Responde `EDGE_MISCONFIGURED` (500)                                             | Falta `BACKEND_ORIGIN` o `EDGE_PROXY_SECRET` en Pages, o tienen mal formato.   | **Settings → Variables and Secrets** (en Production). El detalle está en **Functions → Real-time logs**.       |
| Página «SIGNAL no responde en este momento» o `UPSTREAM_UNAVAILABLE` (502)      | El servidor del droplet está caído o reiniciándose, o `BACKEND_ORIGIN` apunta mal.         | Comprueba `curl <BACKEND_ORIGIN>/api/health/live` y los registros del servicio en el droplet.                     |
| El build del servidor falla en `prisma generate` o `vite`                       | Se instaló sin las devDependencies, o el droplet se queda sin memoria.         | Usa `npm ci --include=dev && npm run build`; con 1 GB de memoria agrega swap.                                  |
| `db:deploy` falla con `P1001` o se queda colgado                                | `DIRECT_URL` falta, usa la «Direct connection» o el puerto 6543.               | Usa el Session pooler, puerto 5432 ([`docs/supabase.md`](supabase.md), paso 3).                                 |
| El servidor no arranca: `Configuración inválida en server/.env`                 | Falta o sobra una variable en el entorno del droplet.                              | La lista dice cuál. Corrígela y reinicia el servicio.                                       |
| El ingreso al panel responde `ORIGIN_NOT_ALLOWED`                               | Entraste por una dirección distinta de `SITE_URL`.                             | Entra por el dominio de `SITE_URL`, o corrige `SITE_URL` en el servidor.                                            |
| `/api/health` dice `"db":"sin conexión"`                                        | Supabase pausado (plan gratuito) o credenciales cambiadas.                     | Reanuda el proyecto en Supabase o actualiza `DATABASE_URL`. La app sigue respondiendo desde el snapshot.        |
| Cloudflare avisa que te acercas al límite diario de la Function                 | Mucho tráfico en el plan gratuito.                                             | Pasa la cuenta a Workers Paid.                                                                                 |

## Resumen de variables

**Servidor (droplet)**: la lista completa está en el paso 4. Las que salen de un lugar concreto:

| Variable                                    | De dónde sale                                     |
| ------------------------------------------- | ------------------------------------------------- |
| `ADMIN_PATH`, `EDGE_PROXY_SECRET`           | `npm run secret`                                  |
| `JWT_SECRET`, `CSRF_SECRET`                 | `npm run secret` (nuevos y distintos entre sí)    |
| `SITE_URL`                                  | Tu dominio con `https://`                         |
| `DATABASE_URL`, `DIRECT_URL`                | Supabase → Connect (poolers)                      |
| `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` | Supabase → Project Settings → Data API / API Keys |

**Cloudflare Pages** (Production):

| Variable            | Valor                                     |
| ------------------- | ----------------------------------------- |
| `BACKEND_ORIGIN`    | `https://api.proyectosignal.cl`           |
| `EDGE_PROXY_SECRET` | El mismo del servidor, como **Secret**    |

**Si un secreto se filtra:** genera uno nuevo con `npm run secret`. Para `EDGE_PROXY_SECRET`, cámbialo primero en Cloudflare y de inmediato en el servidor (entre ambos cambios el sitio responde 404). Para `JWT_SECRET` o `CSRF_SECRET`, cámbialos en el servidor y reinícialo: se cierran todas las sesiones del panel. Las credenciales de Supabase se rotan como indica [`docs/supabase.md`](supabase.md#si-una-credencial-se-filtra).
