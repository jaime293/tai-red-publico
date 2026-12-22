#!/bin/bash

source /root/qos/qos-t14.sh

nft -f - << FIN

table ip qos-prioritaria
delete table qos-prioritaria

table ip qos-prioritaria {
    chain postrouting {
        type filter hook postrouting priority 10; policy accept;
        udp sport 1194 meta priority set 1:51 counter return
        ip daddr 10.10.0.0/24 tcp sport { 139, 445 } meta priority set 1:21 counter return
        ip daddr 10.10.0.0/24 meta priority set 1:22 counter return
    }
}
FIN
