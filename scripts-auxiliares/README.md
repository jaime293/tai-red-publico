# Scripts auxiliares

Material auxiliar para generar carga de red en las pruebas:

- `descargas.sh N URL` — abre N descargas HTTP/FTP en ventanas xterm.
- `descargas2.sh N IP PUERTO` — abre N conexiones a un puerto TCP (nc + pv).
- `escucha-puerto.sh PUERTO` — emula un servicio TCP en un puerto (socat).

Requisitos en la máquina de pruebas: `xterm`, `pv`, `netcat`, `socat`.
