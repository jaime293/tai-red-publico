# Laboratorio 3 — Servicios

Servicios de red en las VMs internas, publicados al exterior a través del cortafuegos de la GW
(DNAT + reglas de `forward`). Dominio temático de la práctica: **`notascam.tai`**.

## VM1 — Web y FTP ([`vm1-apache-ftp/`](vm1-apache-ftp/))

- **Apache** con web propia (`index.html`) y **HTTPS** con el certificado `vm1.crt`/`vm1.pem`
  firmado por la CA propia (`default-ssl.conf`, módulo `ssl`, `a2ensite default-ssl`).
- **ProFTPD**:
  - `DefaultRoot ~` → cada usuario enjaulado en su home.
  - Usuario restringido **`web`** (home `/var/www`, shell `nologin`), con `RequireValidShell off`.
  - A `tai` se le prohíbe el FTP (`/etc/ftpusers`) pero mantiene SSH.
  - **Modo pasivo** (`PassivePorts 2048 2303`, `MasqueradeAddress 10.10.0.136`) para
    atravesar el NAT de la GW.

## VM2 — Samba y DNS ([`vm2-samba-dns/`](vm2-samba-dns/))

- **Samba**: comparticiones `[homes]`, `[public]` (invitados) y las opcionales `[archivo]` e
  `[interna]`. Usuarios `tai` y `taiwindows` (este último sin shell SSH, solo SMB).
- **Bind9** como **DNS maestro** de la zona `notascam.tai`:
  - Caché con reenvío a `10.10.0.5` (`named.conf.options`).
  - Zona directa (`db.notascam.tai`) y zona **inversa** `7.10.10.in-addr.arpa`
    (`db.10.10.7`, opcional).
  - `ns.notascam.tai` apunta a la IP pública para ser alcanzable desde fuera; segundo NS
    delegado en `ns.central.tai.` (DNS secundario).

## GW — Publicación con el cortafuegos ([`gw/`](gw/))

- `servicios.nft`: tabla `ip servicios`, cadena `servicios_dnat` (hook `prerouting`) con el
  **DNAT** de HTTP(80), HTTPS(443), FTP(21 + rango pasivo 2048-2303), Samba(445) y DNS(udp 53).
- `forward-reglas-anadidas.nft`: las reglas `accept` que hacen falta en la cadena `forward`
  (policy `drop` del Lab 2) para cada servicio, más la restricción **T11.4** del DNS externo
  (solo VM2 puede resolver, y solo contra `10.10.0.5`).

## Opcional — Web spoofing ([`opcional-web-spoofing/`](opcional-web-spoofing/))

Ejercicio opcional de suplantación web. En esta versión pública el `index.html` es una
**página de ejemplo con una universidad ficticia** que demuestra la técnica (login falso)
sin imitar ninguna web real ni capturar datos. Se montó además un `claude.tai` con
certificado firmado por la CA (ver `../certificados/`).

## Opcionales hechos

T5.5, T5.6 (comparticiones Samba), T7.5 (FTPS), T9.8 (NAT-loopback), T14.3 (DNS inverso),
T20.7 (HTTPS multidominio), T22 (SSL `claude.tai`), T23 (WebShell PHP), T24 (captura de
credenciales).
