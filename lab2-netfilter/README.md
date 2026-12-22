# Laboratorio 2 — Netfilter

Cortafuegos de la **GW** con **nftables**. Es la base sobre la que el Lab 3 publica servicios.

## Qué se hizo

Configuración de `/etc/nftables.conf` en la GW con la tabla `inet filter` y sus cadenas:

- **`input`** / **`output`**: tráfico de la propia GW.
- **`forward`** con **política `drop`**: el tráfico que atraviesa la GW (de la LAN hacia
  fuera y viceversa) está bloqueado por defecto y solo se deja pasar lo explícitamente
  permitido. Este es el motivo por el que, en el Lab 3, publicar un servicio necesita
  **dos** cosas: el DNAT **y** una regla `accept` en `forward`.
- **NAT de salida** (`masquerade`) en `postrouting` para que las máquinas internas naveguen
  a Internet con la IP pública de la GW.
- Reglas de ejemplo que quedan referenciadas desde el Lab 3:
  - ICMP permitido.
  - DNS saliente limitado a los servidores de la variable `$SERVIDORES_DNS`
    (`10.10.0.5`, `198.51.100.15`, `198.51.100.83`).
  - Acceso al proxy de paquetes (`apt-cacher-ng`).

## Patrón de regla usado

Las reglas de `forward` siguen el estilo (una para la ida, otra para la respuesta):

```
meta iif eth1 ip saddr 10.10.7.0/24 ... counter accept;   # LAN -> fuera
meta iif eth0 ip daddr 10.10.7.0/24 ... counter accept;   # respuesta -> LAN
```

En el Lab 3 se añaden las reglas inversas (`iif eth0 ... dport`, `iif eth1 ... sport`) para
el tráfico que **entra** desde fuera hacia un servicio publicado. Ver
[`../lab3-servicios/gw/`](../lab3-servicios/gw/).

## Notas

El `/etc/nftables.conf` base completo vivía en la GW. Aquí se conserva el **resultado final
usado** (las tablas `inet filter` con sus reglas de `forward`, y la tabla `ip servicios` de
DNAT del Lab 3), en la carpeta `gw/` del Lab 3.
