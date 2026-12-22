#!/bin/bash

if ! which xterm  ; then
 echo "Falta el programa xterm, debe instalarlo (apt install xterm) antes de usar este script"
 exit 255
fi;

if [ -z $1 ] || [ -z $2 ] || [ -z $3 ] ;  then
 echo "Uso: $0 NUMERO_DESCARGAS IP PUERTO"
 echo "Ejemplo: ./descargas2.sh 5 10.10.0.3 25"
 exit 255
fi;

#set -x

list_descendants ()
{
  local children=$(ps -o pid= --ppid "$1")

  for pid in $children
  do
    list_descendants "$pid"
  done
  echo "$children"
}

DST=/tmp
LIMIT=$1
for ((a=1; a <= LIMIT  ; a++))
do
  xterm -T "Descarga puerto $3 " -bg red -fg white -geometry 80x3+10+$(( $a*75 ))  -e "echo '';nc $2 $3 | pv > /dev/null"&
  echo -n "$a"
  sleep 0.1
  echo -n ".."
done
echo " "
echo "Pulsa INTRO para parar todas las descargas ... "
read
#pkill nc
#pkill pv
#pkill xterm
kill $(list_descendants $$) 2> /dev/null
echo "¡Hecho!"
