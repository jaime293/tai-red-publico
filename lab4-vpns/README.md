# Laboratorio 4 — VPNs

Tres tecnologías de red privada virtual sobre la misma infraestructura.

## IPSec — strongSwan ([`ipsec/`](ipsec/))

Túnel cifrado **GW ↔ VM1** en modo **transporte**, autenticación **PSK**, con `swanctl`
(`/etc/swanctl/conf.d/tai-seguro.conf`). Cada extremo declara su `local_addrs`/`remote_addrs`
intercambiados.

- **Detalle resuelto:** strongSwan buscaba la clave usando también la identidad **propia**;
  en `secrets` hay que declarar **ambas** identidades (`id-1` y `id-2`), no solo la del otro
  extremo. Con eso la SA se establece (IKEv2, ESP).
- Verificado con `tshark`: el tráfico GW↔VM1 viaja como **ESP** (protocolo 50, cifrado); desde
  VM3 (sin IPSec) una captura FTP sigue mostrando la contraseña en claro, desde GW no.

## OpenVPN ([`openvpn/`](openvpn/))

Servidor en la **GW** (`server.conf`, red `10.8.0.0/24`, `tun0` = `10.8.0.1`) y clientes en
las VMs (`client.conf`), con certificados de la Autoridad de TAI (`autoridad.crt`,
`servidor`/`clienteN`). Por defecto los clientes solo ven al servidor (`client-to-client`
comentado).

- **Revocación (CRL):** el objetivo es que, al reiniciar todas las máquinas, el **cliente 2**
  (revocado) **no** quede conectado. Se verifica con `crl-verify` y una regla `nft` en la
  cadena `input` de la GW para que un ping a `10.8.0.1` por la LAN no falsee la conexión.

## TINC ([`tinc/`](tinc/))

Red mallada **`redtai`** sobre `172.16.0.0/22`, conectando con el nodo central de la red
(`central`, `10.10.0.5`).

- **Detalle resuelto (importante):** el `Name` de cada nodo debe ser **`taiXXXvmX`** (el
  identificador de usuario), **no** `taiZZZvmX` (el alternativo). Con el nombre equivocado el
  nodo central da *timeout* de autenticación.
- Cada máquina: `tinc.conf` (`Name`, `ConnectTo = central`), `hosts/central`,
  `hosts/taiXXXvmX` (su `Subnet` + clave pública generada con `tincd -n redtai -K4096`) y los
  scripts `tinc-up`/`tinc-down` que levantan la interfaz con su IP `/22`.
- Subredes: VM1 `172.16.1.102`, VM2 `172.16.1.103`, VM3 `172.16.1.104`.

## Opcionales

En este laboratorio no se hicieron los opcionales (T2.5 IPSec a toda la red, modo UDP/TCP +
`tls-auth`, IP fija por cliente, Wiki en TINC, nodo maestro TINC en VM2).
