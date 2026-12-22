#!/bin/bash
set -x
tc qdisc del dev eth0 root
tc qdisc add dev eth0 root handle 2:0 tbf rate 300Kbit latency 50ms burst 1540
tc qdisc add dev eth0 parent 2:0 handle 20: prio
tc qdisc add dev eth0 parent 20:1 handle 220: sfq
tc qdisc add dev eth0 parent 20:2 handle 222: tbf rate 150kbit limit 10k burst 3000
tc qdisc add dev eth0 parent 20:3 handle 223: sfq

nft -f - << FIN

table ip qos
delete table qos

table ip qos {
    chain postrouting {
        type filter hook postrouting priority 0; policy accept;
        udp dport 53 meta priority set 20:1 counter return
        tcp sport 22 meta priority set 20:1 counter return
        tcp sport 80 meta priority set 20:3 counter return
        tcp sport 21 meta priority set 20:3 counter return
        tcp sport 2048-2303 meta priority set 20:3 counter return
        meta priority set 20:2 counter return
    }
}

FIN
