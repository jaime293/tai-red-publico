# Laboratorio 5 — Control de tráfico (QoS)

Control de tráfico en la **interfaz externa `eth0`** de la GW con `tc` (Traffic Control) y
clasificación de paquetes con `nft` (`meta priority set`). Todos los ficheros van en
`/root/qos/` de la GW.

## Scripts ([`qos/`](qos/))

| Script | Qué hace |
|--------|----------|
| `estadisticas.sh` | Monitor en vivo (`watch` de `tc -s qdisc/class`) |
| `qos-t2.sh` | TBF: limita el caudal raíz a 300 Kbit |
| `qos-t4.sh` | TBF + **PRIO** (3 bandas); nft: HTTP→20:1, resto→20:3 |
| `qos-t5.sh` | SSH→20:1, HTTP→20:2, resto→20:3 |
| `qos-t6.sh` | + **SFQ** (equidad) en la banda 20:3 |
| `qos-t7.sh` | SSH→20:1, HTTP/FTP→20:3, resto→20:2 (FTP = sport 21 + rango pasivo 2048-2303) |
| `qos-t8.sh` | + TBF 150 Kbit en la banda 20:2 |
| `qos-t9.sh` | Raíz 1 Mbit; DNS+SSH→20:1(SFQ), resto→20:2(TBF 800k), HTTP/FTP→20:3(SFQ) |
| `qos-t10.sh` | Igual que t9 con el enlace saturado (raíz 300 Kbit, 20:2 a 150 Kbit) |
| `qos-t11.sh` | **HTB** básico (una clase 1 Mbit) |
| `qos-t12.sh` | HTB imitando PRIO (clases 3:10/3:20/3:30, prio 1/2/3) + SFQ; nft HTTP→3:10 |
| `qos-t13.sh` | HTB con caudales reales: SSH 700k/prio1, Def 200k/prio2, HTTP 100k/prio3 + SFQ |
| `qos-t14.sh` | **Estudio no guiado** (Figura 11): árbol HTB grande con SMB, DNS, SSH/HTTP, IMAP, SMTP |
| `qos-t16.sh` | Carga t14 y añade una **segunda cadena nft** (priority 10) que reclasifica el tráfico a la red `10.10.0.0/24` y prioriza la VPN (`sport 1194`) |

> No existe `qos-t3`/`qos-t15`/`qos-t17`: esas tareas son solo de observación o prueba.
> El `escucha-puerto.sh` (socat) sirve para emular un servicio TCP en un puerto y medir su
> clasificación con `descargas2.sh`.

## Conceptos

- **TBF** (Token Bucket Filter): limita el caudal. **PRIO**: bandas por prioridad.
  **SFQ** (Stochastic Fair Queueing): reparto equitativo. **HTB** (Hierarchy Token Bucket):
  árbol de clases con `rate`/`ceil`/`prio`.
- La **clasificación** se hace en el hook `postrouting` con `meta priority set MAYOR:MENOR`,
  que marca a qué clase de `tc` va cada paquete. La línea
  `type filter hook postrouting priority 0; policy accept;` es imprescindible: sin ella la
  cadena no se engancha y nada se clasifica.

## Verificación

Las pruebas se lanzan desde una máquina cliente por **escritorio remoto (RDP)**
con `descargas.sh` (HTTP/FTP) y `descargas2.sh` (puertos TCP con `nc`+`pv`). Cada clasificación
se comprobó con los contadores de `nft list table ip qos` y los `overlimits` de
`tc -s class show dev eth0`.
