#!/bin/bash

if ! which xterm  ; then
 echo "Falta el programa xterm, debe instalarlo (apt install xterm) antes de usar este script"
 exit 255
fi;

if [ -z $1 ] || [ -z $2 ] ;  then
 echo "Uso: $0 NUMERO_DESCARGAS URL_COMPLETA"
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


LIMIT=$1
for ((a=1; a <= LIMIT  ; a++))
do
  xterm -T "Descargando"  -bg blue -fg white -geometry 80x5+10+$(( $a*120 )) -e "wget $2 -O /dev/null"&
  echo -n "$a"
  #sleep 0.1
  echo -n ".."
done
echo " "
echo "Pulsa INTRO para parar todas las descargas ..."
read
kill $(list_descendants $$) 2> /dev/null
echo "¡Hecho!"
