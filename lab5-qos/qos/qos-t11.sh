#!/bin/bash
set -x
tc qdisc del dev eth0 root
tc qdisc add dev eth0 root handle 3:0 htb default 1
tc class add dev eth0 parent 3:0 classid 3:1 htb rate 1Mbit burst 1500
