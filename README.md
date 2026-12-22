# Red TAI — Tecnologías Avanzadas de la Información

Reconstrucción de la red montada durante las prácticas de **TAI**
sobre un entorno **Proxmox** de 4 máquinas virtuales. Cada laboratorio añade una
capa sobre la anterior: virtualización → cortafuegos → servicios → VPNs → control de tráfico.

Las 4 prácticas entregadas (Labs 1–4) fueron evaluadas al **100%**; el Lab 5 quedó terminado
y verificado.

## Topología

```
                 Internet / red externa (red 10.10.0.0/24)
                                   │
                            eth0 │ 10.10.0.136   (IP pública)
                        ┌────────┴────────┐
                        │       GW        │  router + cortafuegos (nftables)
                        │                 │  DNAT de servicios, QoS (tc), VPNs
                        └────────┬────────┘
                            eth1 │ 10.10.7.1
                 ─────────────── LAN privada 10.10.7.0/24 ───────────────
                        │                 │                 │
                 ┌──────┴─────┐    ┌──────┴─────┐    ┌──────┴─────┐
                 │    VM1     │    │    VM2     │    │    VM3     │
                 │ .7.101     │    │ .7.102     │    │ .7.103     │
                 │ Apache+SSL │    │ Samba      │    │ Escritorio │
                 │ ProFTPD    │    │ Bind9 DNS  │    │ (pruebas)  │
                 └────────────┘    └────────────┘    └────────────┘
```

| Máquina | IP interna | Externa | Rol |
|---------|-----------|---------|-----|
| **GW**  | 10.10.7.1 | 10.10.0.136 (eth0) | Router, cortafuegos, NAT, QoS, VPNs |
| **VM1** | 10.10.7.101 | — | Servidor web (Apache + HTTPS) y FTP (ProFTPD) |
| **VM2** | 10.10.7.102 | — | Samba (SMB) y DNS maestro (Bind9, zona `notascam.tai`) |
| **VM3** | 10.10.7.103 | — | Escritorio gráfico: cliente de pruebas (Firefox, XCA, Filezilla) |
| central.tai | — | 10.10.0.5 | Nodo central (DNS externo) |

## Contenido del repositorio

| Carpeta | Qué hay |
|---------|---------|
| [`lab1-virtualizacion/`](lab1-virtualizacion/) | Virtualización en Proxmox, red y systemd (descripción) |
| [`lab2-netfilter/`](lab2-netfilter/) | Cortafuegos base en GW con nftables (descripción) |
| [`lab3-servicios/`](lab3-servicios/) | Apache+SSL, ProFTPD, Samba, Bind9 y publicación con DNAT |
| [`lab4-vpns/`](lab4-vpns/) | IPSec (strongSwan), OpenVPN y TINC |
| [`lab5-qos/`](lab5-qos/) | Control de tráfico con `tc` (TBF, PRIO, SFQ, HTB) + nft |
| [`scripts-auxiliares/`](scripts-auxiliares/) | `descargas.sh`, `descargas2.sh`, `escucha-puerto.sh` (material auxiliar) |
| [`certificados/`](certificados/) | Certificados **públicos** (CA de TAI y `claude.tai`) |

## Sobre esta reconstrucción

El entorno Proxmox dejó de estar disponible, así que esto se ha reconstruido a partir de los
guiones y del registro de cómo se montó cada parte.

- **Lab 5** → scripts **idénticos** a los que se ejecutaron (`/root/qos/`).
- **Lab 3 y 4** → ficheros de configuración reales de los servicios y las VPNs.
- **Lab 1 y 2** → descritos en su README (eran sobre todo configuración de Proxmox y la base
  de nftables, de la que aquí queda el resultado final usado en el Lab 3).

**No se incluyen secretos**: claves privadas, los `.pem` de clave, la clave privada de TINC ni
contraseñas. El PSK de IPSec aparece como el valor de ejemplo `clave-secreta`.

**Versión pública anonimizada**: en este repositorio las direcciones IP y los identificadores
de usuario son valores de **ejemplo** (`10.10.x.x`, `taiXXX`, etc.), no los reales. El opcional
de web spoofing usa una universidad ficticia a modo de demostración, sin imitar ninguna web
real ni capturar datos.
