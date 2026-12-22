#!/bin/bash
set -x
tc qdisc del dev eth0 root
tc qdisc add dev eth0 root handle 2:0 tbf rate 300Kbit latency 50ms burst 1540
