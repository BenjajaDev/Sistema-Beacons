# Migrar el servidor de Render al droplet de DigitalOcean

Esta guía mueve **solo el servidor Express** del plan gratis de Render a un droplet. Cloudflare Pages (el dominio y el HTTPS), Supabase (base de datos e imágenes) y la app Android **no cambian**: lo único que cambia es la dirección a la que Pages reenvía las peticiones (`BACKEND_ORIGIN`). Por eso el corte es reversible en minutos.

> **Nunca compartas credenciales por el chat.** Los valores de `server.env` (Supabase, secretos) se copian del panel de Render al droplet directamente, por SSH. Tampoco se escriben en el repositorio.

## 0. Punto de partida (observado el 6-dic-2026)

| Pieza | Estado |
| --- | --- |
| `https://www.proyectosignal.cl` | Funciona: landing, `/beacons/1/1` y `/api/health` responden, por Cloudflare. `SITE_URL` es esta dirección. |
| `https://proyectosignal.cl` (sin `www`) | **No tiene registro DNS**: no abre. Ver el [apartado del dominio](#dominio-sin-www). |
| Droplet `165.22.147.100` | Corre **Caddy**, pero hoy no sirve la API: redirige `http` a `https://165.22.147.100/` y ahí no responde. |
| Servidor actual | Render (`render.yaml`), detrás de Pages. |

## 1. Cómo queda

```mermaid
flowchart LR
    app["App Android"] -->|"https://www.proyectosignal.cl/..."| pages
    web["Navegador"] --> pages
    subgraph cf ["Cloudflare"]
        pages["Pages + Function<br/>(dominio y HTTPS)"]
    end
    pages -->|"HTTPS + EDGE_PROXY_SECRET<br/>BACKEND_ORIGIN"| caddy
    subgraph droplet ["Droplet 165.22.147.100"]
        caddy["Caddy<br/>origen.proyectosignal.cl"] --> node["Express :3000<br/>(solo en 127.0.0.1)"]
    end
    node --> db[("PostgreSQL + Storage<br/>Supabase")]
```

- **El origen necesita un nombre**, no una IP: Caddy solo obtiene un certificado válido para un dominio, y la Function de Pages exige HTTPS válido. Usaremos `origen.proyectosignal.cl`, apuntando a la IP del droplet.
- **La app no cambia de URL por la migración.** Sigue hablando con `https://www.proyectosignal.cl/`; ni ella ni el navegador ven el droplet.
- **El servidor sigue cerrado al público.** Sin el `EDGE_PROXY_SECRET`, todo responde 404 salvo `/api/health`. Y Express solo escucha en `127.0.0.1`: desde fuera solo se llega por Caddy.

## 2. Requisitos del droplet

- Ubuntu 22.04 o 24.04. **2 GB de memoria** (o 1 GB con swap: compilar la web con Vite no cabe justo).
- Acceso por SSH con llave. Cortafuegos con solo los puertos 22, 80 y 443 abiertos.

## 3. Preparar el droplet (una sola vez, como `root`)

```bash
apt update && apt upgrade -y
apt install -y git curl ufw

# Si el droplet tiene 1 GB de memoria, agrega 2 GB de swap:
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# Node 24 (el proyecto usa .node-version = 24)
curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
apt install -y nodejs

# Cortafuegos: SSH, HTTP (para el certificado) y HTTPS. El 3000 NO se abre.
ufw allow OpenSSH && ufw allow 80/tcp && ufw allow 443/tcp && ufw --force enable

# Usuario sin contraseña que corre el servicio
adduser --system --group --home /opt/signal signal
```

Si Caddy no estuviera instalado: [caddyserver.com/docs/install#debian-ubuntu-raspbian](https://caddyserver.com/docs/install#debian-ubuntu-raspbian).

## 4. Traer el código

El repositorio es privado: el droplet necesita una **llave de solo lectura** (deploy key), que nunca sale de él.

```bash
sudo -u signal ssh-keygen -t ed25519 -N '' -f /opt/signal/.ssh/id_ed25519 -C "droplet-signal"
cat /opt/signal/.ssh/id_ed25519.pub     # copia SOLO esta línea (la pública)
```

En GitHub: repositorio → **Settings → Deploy keys → Add deploy key**, pega la línea y deja **sin marcar** «Allow write access». Luego:

```bash
sudo -u signal ssh-keyscan github.com >> /opt/signal/.ssh/known_hosts
sudo -u signal git clone --branch main git@github.com:BenjajaDev/Sistema-Beacons.git /opt/signal/app
```

## 5. Variables de producción

```bash
mkdir -p /etc/signal
cp /opt/signal/app/deploy/droplet/server.env.example /etc/signal/server.env
chown root:signal /etc/signal/server.env && chmod 640 /etc/signal/server.env
nano /etc/signal/server.env
```

Copia **los mismos valores que hoy tiene Render** (panel de Render → el servicio → **Environment**): `ADMIN_PATH`, `JWT_SECRET`, `CSRF_SECRET`, `EDGE_PROXY_SECRET`, `DATABASE_URL`, `DIRECT_URL`, `SUPABASE_URL` y `SUPABASE_SERVICE_ROLE_KEY`. Con los mismos valores:

- No hay que tocar `EDGE_PROXY_SECRET` en Cloudflare.
- Las sesiones del panel no se cierran con el corte.
- `SITE_URL` queda igual: `https://www.proyectosignal.cl`.

El ejemplo ya fija lo propio del droplet: `HOST=127.0.0.1`, `TRUST_PROXY=1` (el salto de Caddy) y los respaldos automáticos activados (`BACKUP_INTERVAL_HOURS=24`), porque el droplet sí tiene disco.

## 6. Instalar el servicio y hacer el primer despliegue

```bash
cp /opt/signal/app/deploy/droplet/signal.service /etc/systemd/system/signal.service
systemctl daemon-reload && systemctl enable signal

# El usuario `signal` solo puede reiniciar este servicio.
echo 'signal ALL=(root) NOPASSWD: /usr/bin/systemctl restart signal' > /etc/sudoers.d/signal
chmod 440 /etc/sudoers.d/signal && visudo -c

sudo -u signal /opt/signal/app/deploy/droplet/deploy.sh
```

`deploy.sh` trae `main`, instala, compila, aplica las migraciones pendientes y reinicia, y espera a que `/api/health/live` responda. Como Render ya aplicó las migraciones, debe decir «No pending migrations». Si falla, no reinicia: sigue la versión anterior.

Comprueba el servicio por dentro: `curl http://127.0.0.1:3000/api/health` → `{"ok":true,"db":"ok"}`.

## 7. DNS y Caddy

**DNS.** En Cloudflare → `proyectosignal.cl` → **DNS → Add record**:

| Tipo | Nombre | Contenido | Proxy |
| --- | --- | --- | --- |
| `A` | `origen` | `165.22.147.100` | **Solo DNS** (nube gris) |

Debe estar sin proxy para que Caddy obtenga su certificado de Let's Encrypt.

**Caddy.** Primero respalda lo que ya hay (hoy redirige a la IP):

```bash
cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.antes
```

Si ese archivo atiende **otros sitios**, no lo reemplaces: agrega solo el bloque de `deploy/droplet/Caddyfile`. Si solo tenía lo de SIGNAL, reemplázalo:

```bash
cp /opt/signal/app/deploy/droplet/Caddyfile /etc/caddy/Caddyfile
systemctl edit caddy        # agrega, en el editor:  [Service]  y  Environment=SIGNAL_ORIGIN_HOST=origen.proyectosignal.cl
caddy validate --config /etc/caddy/Caddyfile
systemctl reload caddy
```

## 8. Probar el origen **antes** de cortar

Todavía nadie usa el droplet; esto solo comprueba que está bien:

```bash
curl https://origen.proyectosignal.cl/api/health          # {"ok":true,"db":"ok"}
curl https://origen.proyectosignal.cl/beacons/1/1         # 404 NOT_FOUND: correcto, sin el secreto no responde

# Con el secreto (escríbelo a ciegas para que no quede en el historial):
read -rs SECRETO && curl -H "x-signal-edge-secret: $SECRETO" https://origen.proyectosignal.cl/beacons/1/1
# → la ficha { titulo, descripcion, ubicacion }
```

Si `/api/health` falla con error de certificado, revisa que el registro `origen` esté en **nube gris** y que los puertos 80 y 443 estén abiertos (`journalctl -u caddy -n 50`).

## 9. El corte

1. Cloudflare → **Workers & Pages → el proyecto → Settings → Variables and Secrets (Production)**: cambia `BACKEND_ORIGIN` a `https://origen.proyectosignal.cl` (sin `/` final).
2. **Deployments → … → Retry deployment** para que la Function tome el valor nuevo.
3. Verifica sobre el dominio público:

   ```bash
   curl https://www.proyectosignal.cl/beacons/1/1       # la ficha
   curl https://www.proyectosignal.cl/api/health        # {"ok":true,"db":"ok"}
   curl -I https://www.proyectosignal.cl/admin          # 404
   ```

   Y en el navegador: la landing, el ingreso al panel (`/<ADMIN_PATH>`), subir una imagen y guardar un cambio. En el teléfono, que la app anuncie un beacon.
4. **Deja Render encendido 48 horas** como reversa.

### Volver atrás

En Cloudflare, `BACKEND_ORIGIN` de vuelta a la URL de Render y **Retry deployment**. Sin migraciones de por medio, no se pierde nada: los datos viven en Supabase.

## 10. Después del corte

- **Publicar cambios:** en el droplet, `sudo -u signal /opt/signal/app/deploy/droplet/deploy.sh` (trae `main`). Cloudflare Pages sigue desplegando solo la landing. Si más adelante quieres automatizarlo con GitHub Actions, hará falta una llave SSH propia como secreto del repositorio; no se configuró.
- **Respaldos:** quedan en `/opt/signal/app/server/backups`. Un respaldo dentro del mismo droplet no sirve si el droplet se pierde: copia algunos a otro lugar (por ejemplo, `scp` o Spaces) o activa los respaldos del droplet en DigitalOcean.
- **Monitor:** apunta UptimeRobot a `https://origen.proyectosignal.cl/api/health/live`. Ya no hace falta para mantenerlo despierto (el droplet no se duerme), solo para que te avise si cae.
- **Render:** pasadas las 48 horas, suspende el servicio. Después se pueden actualizar `render.yaml`, `docs/cloudflare-pages.md`, `README.md` y `CLAUDE.md`, que todavía dicen «Render».

## Dominio sin `www`

`proyectosignal.cl` (el nombre desnudo) hoy **no tiene registro DNS**, así que no abre; solo `www.proyectosignal.cl` funciona. Para que ambos lleguen al sitio, en Cloudflare:

1. Agrega `proyectosignal.cl` como **dominio personalizado** del proyecto de Pages (**Custom domains**), o
2. Crea una **Redirect Rule** de `proyectosignal.cl` hacia `https://www.proyectosignal.cl` (con un registro `A` ficticio `192.0.2.1` en modo proxy para que la regla se aplique).

Mientras tanto, la app usa `https://www.proyectosignal.cl/`, que sí funciona.

## Problemas frecuentes

| Síntoma | Causa probable | Qué hacer |
| --- | --- | --- |
| `deploy.sh` se queda sin memoria al compilar | Droplet de 1 GB sin swap | Crea el swap del paso 3. |
| El servicio no arranca: `Configuración inválida` | Falta o sobra una variable en `/etc/signal/server.env` | El log dice cuál: `journalctl -u signal -n 50`. |
| `https://origen…` da error de certificado | El registro está en nube naranja, o 80/443 cerrados | Pon el registro en solo DNS; revisa `ufw status` y `journalctl -u caddy`. |
| Todo el sitio responde `NOT_FOUND` tras el corte | `EDGE_PROXY_SECRET` distinto en el droplet y en Cloudflare | Copia el valor que tiene Cloudflare a `server.env` y `systemctl restart signal`. |
| `UPSTREAM_UNAVAILABLE` (502) en el sitio | El servicio cayó o `BACKEND_ORIGIN` mal escrito | `systemctl status signal`; revisa `BACKEND_ORIGIN` (https, sin `/` final). |
| `/api/health` dice `"db":"sin conexión"` | Supabase pausado o credenciales cambiadas | Reanuda el proyecto o corrige `DATABASE_URL`. |
