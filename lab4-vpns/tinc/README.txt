Subredes (Subnet) de cada maquina en la red TINC 172.16.0.0/22:
  VM1 -> 172.16.1.102/32     VM2 -> 172.16.1.103/32     VM3 -> 172.16.1.104/32
El nodo central es 172.16.0.1, Subnet 172.16.0.0/22, Address 10.10.0.5.
Cada maquina: tinc.conf (Name=taiXXXvmX, ConnectTo = central), hosts/central,
hosts/taiXXXvmX (Subnet + clave publica), y tinc-up/down con su propia IP /22.
