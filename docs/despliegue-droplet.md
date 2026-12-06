# Producción en el droplet de DigitalOcean

El servidor Express de SIGNAL corre en un droplet de DigitalOcean, detrás de Caddy, y **ya está en producción**. Esta página deja constancia de cómo está armado y cómo comprobarlo. Cloudflare Pages (el dominio y el HTTPS) y Supabase (base de datos e imágenes) siguen igual que en [`docs/cloudflare-pages.md`](cloudflare-pages.md); lo que cambió es dónde corre el servidor.

## Cómo está armado (comprobado el 6-dic-2026)

```mermaid
flowchart LR
    app["App Android"] -->|"https://www.proyectosignal.cl/..."| pages
    web["Navegador"] --> pages
    subgraph cf ["Cloudflare"]
        pages["Pages + Function<br/>www.proyectosignal.cl"]
    end
    pages -->|"HTTPS + EDGE_PROXY_SECRET"| caddy
    subgraph droplet ["Droplet 165.22.147.100"]
        caddy["Caddy<br/>api.proyectosignal.cl"] --> node["Servidor Express :3000"]
    end
    node --> db[("PostgreSQL + Storage<br/>Supabase")]
```

| Pieza | Dato |
| --- | --- |
| Dirección pública (la que usan la web y la app Android) | `https://www.proyectosignal.cl/` |
| Origen (el servidor) | `https://api.proyectosignal.cl`, registro `A` hacia `165.22.147.100`, con Caddy y certificado válido |
| Dirección vieja | `https://proyectosignal.pages.dev/` sigue funcionando (las APK antiguas la usan) |
| Dominio sin `www` | `proyectosignal.cl` **no tiene registro DNS**: no abre. Ver más abajo |

## Cómo comprobarlo

```bash
# El origen está vivo y conectado a la base:
curl https://api.proyectosignal.cl/api/health          # {"ok":true,"db":"ok"}
curl https://api.proyectosignal.cl/api/health/live     # {"ok":true}

# El origen está cerrado a quien no pasa por Cloudflare (esto es lo correcto):
curl https://api.proyectosignal.cl/beacons/1/1         # 404 {"error":"No encontrado","code":"NOT_FOUND"}

# Todo el camino, por la dirección pública:
curl https://www.proyectosignal.cl/beacons/1/1         # { titulo, descripcion, ubicacion }
curl https://www.proyectosignal.cl/api/health          # {"ok":true,"db":"ok"}
curl -I https://www.proyectosignal.cl/admin            # 404
```

`/api/health` y `/api/health/live` son las únicas rutas que el origen responde sin el secreto: sirven para un monitor externo (por ejemplo UptimeRobot sobre `https://api.proyectosignal.cl/api/health/live`).

## Dominio sin `www`

`proyectosignal.cl` (el nombre desnudo) no abre. Para que ambos lleguen al sitio, en Cloudflare:

1. Agrega `proyectosignal.cl` como **dominio personalizado** del proyecto de Pages (**Custom domains**), o
2. crea una **Redirect Rule** de `proyectosignal.cl` hacia `https://www.proyectosignal.cl` (con un registro `A` ficticio `192.0.2.1` en modo proxy para que la regla se aplique).

La app usa `https://www.proyectosignal.cl/` (en `BeaconsAndroid/gradle.properties`), que sí funciona.

## Qué falta documentar

Desde fuera no se puede ver cómo corre el servidor dentro del droplet. Cuando quien lo administra lo confirme, conviene completar aquí:

- Cómo se mantiene vivo el proceso (systemd, PM2 o Docker) y cómo se reinicia.
- Cómo se publica una versión nueva (qué comandos, y quién los ejecuta).
- Dónde están las variables de producción y quién tiene acceso. **Nunca** en el repositorio.
- Qué pasa con Render: si sigue encendido como reversa o ya se apagó. `render.yaml` y los textos que dicen «Render» en `README.md`, `CLAUDE.md` y `docs/cloudflare-pages.md` se actualizan cuando eso esté claro.

## Recomendaciones para el droplet

Son comprobaciones, no cambios hechos:

- **Cortafuegos:** solo 22, 80 y 443 abiertos. Desde fuera el puerto 3000 ya no responde, que es lo correcto.
- **Respaldos:** el droplet tiene disco, así que el respaldo automático del servidor (`BACKUP_INTERVAL_HOURS`) puede activarse; pero un respaldo dentro del mismo droplet no sirve si el droplet se pierde. Copia algunos fuera de él o activa los respaldos de DigitalOcean.
- **Memoria:** compilar la web con Vite necesita más de 1 GB; con menos, agrega swap.
- **Reversa:** si algo falla en el droplet, `BACKEND_ORIGIN` en Cloudflare Pages se cambia a otro origen válido y se hace **Retry deployment**; hoy eso solo es posible mientras el servicio de Render siga disponible.
