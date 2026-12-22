#!/bin/bash
set -x
tc qdisc del dev eth0 root
tc qdisc add dev eth0 root handle 1:0 htb default 53
tc class add dev eth0 parent 1:0 classid 1:20 htb rate 100Mbit ceil 100Mbit
tc class add dev eth0 parent 1:20 classid 1:21 htb rate 90Mbit ceil 100Mbit prio 1
tc class add dev eth0 parent 1:20 classid 1:22 htb rate 10Mbit ceil 100Mbit prio 1
tc class add dev eth0 parent 1:0 classid 1:50 htb rate 10Mbit ceil 10Mbit
tc class add dev eth0 parent 1:50 classid 1:51 htb rate 150Kbit ceil 1Mbit prio 1
tc class add dev eth0 parent 1:50 classid 1:52 htb rate 8Mbit ceil 10Mbit prio 2
tc class add dev eth0 parent 1:50 classid 1:53 htb rate 1Mbit ceil 10Mbit prio 3
tc class add dev eth0 parent 1:50 classid 1:54 htb rate 700Kbit ceil 8Mbit prio 4
tc class add dev eth0 parent 1:50 classid 1:55 htb rate 150Kbit ceil 5Mbit prio 5
tc qdisc add dev eth0 parent 1:52 handle 252: pfifo
tc qdisc add dev eth0 parent 1:53 handle 253: sfq
tc qdisc add dev eth0 parent 1:54 handle 254: sfq

nft -f - << FIN

table ip qos
delete table qos

table ip qos {
    chain postrouting {
        type filter hook postrouting priority 0; policy accept;
        udp dport 53 meta priority set 1:51 counter return
        tcp sport 22 meta priority set 1:52 counter return
        tcp sport 80 meta priority set 1:52 counter return
        tcp sport 143 meta priority set 1:54 counter return
        tcp sport 25 meta priority set 1:55 counter return
    }
}

FIN
