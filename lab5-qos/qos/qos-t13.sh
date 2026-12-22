#!/bin/bash
set -x
tc qdisc del dev eth0 root
tc qdisc add dev eth0 root handle 3:0 htb default 20
tc class add dev eth0 parent 3:0 classid 3:1 htb rate 1Mbit burst 1500
tc class add dev eth0 parent 3:1 classid 3:10 htb rate 700kbit ceil 1Mbit prio 1
tc class add dev eth0 parent 3:1 classid 3:20 htb rate 200kbit ceil 1Mbit prio 2
tc class add dev eth0 parent 3:1 classid 3:30 htb rate 100kbit ceil 1Mbit prio 3
tc qdisc add dev eth0 parent 3:30 handle 430: sfq

nft -f - << FIN

table ip qos
delete table qos

table ip qos {
    chain postrouting {
        type filter hook postrouting priority 0; policy accept;
        tcp sport 22 meta priority set 3:10 counter return
        tcp sport 80 meta priority set 3:30 counter return
    }
}

FIN
