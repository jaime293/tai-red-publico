#!/bin/bash
watch -n0 '
    tc -s -d qdisc show dev eth0
    echo "-- Clases -------------------------------------"
    tc -s -d class show dev eth0'
