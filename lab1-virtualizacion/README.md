# Laboratorio 1 — Virtualización

Montaje del entorno de trabajo: las 4 máquinas virtuales sobre **Proxmox** y su red.

## Qué se hizo

- Creación/clonado de las 4 VMs en el panel Proxmox: **GW, VM1, VM2, VM3**.
- Configuración de red:
  - **GW** con dos interfaces: `eth0` externa (`10.10.0.136`, hacia la red
    externa) y `eth1` interna (`10.10.7.1`, hacia la LAN privada).
  - **VM1/VM2/VM3** con una interfaz en la LAN privada `10.10.7.0/24`
    (`.101`, `.102`, `.103`), usando a la GW como pasarela.
  - Direcciones estáticas en `/etc/network/interfaces` (y, tras el Lab 3,
    `dns-nameservers 10.10.7.102`).
- Exploración de **systemd** como sistema de arranque y gestión de servicios:
  `systemctl`, `systemctl status`, `systemctl list-dependencies`,
  `journalctl -u <servicio>`, `systemd-analyze critical-chain`.

## Notas

No hay ficheros de configuración propios que preservar aquí (el estado vive en el panel
Proxmox). El resultado de la red configurada aquí es lo que usan todos los laboratorios
siguientes: la GW enruta entre `10.10.0.0/24` y `10.10.7.0/24`.
