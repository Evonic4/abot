#!/bin/bash

fhome=/usr/share/abot2/
fPID=$fhome"cu1_pid.txt"

Z1=$1

if ! [ -f $fPID ]; then	
	PID=$$
	echo $PID > $fPID
	ssec=5
	#token=$(sed -n 1"p" $fhome"sett.conf" | tr -d '\r')
	#proxy=$(sed -n 5"p" $fhome"sett.conf" | tr -d '\r')
	
	token=$(sed -n "1p" $fhome"sett.conf"| awk -F"|" '{print $1}' | tr -d '\r')
	tproxy=$(sed -n "1p" $fhome"sett.conf"| awk -F"|" '{print $2}' | tr -d '\r')
	ssec=$(sed -n 13"p" $fhome"sett.conf" | tr -d '\r')
	
	! [ -z "$Z1" ] && Z1="?offset="$Z1
	if [ -z "$tproxy" ]; then
		curl -k -s -L -m $ssec https://api.telegram.org/bot$token/getUpdates$Z1 1>$fhome"in.txt" 2>$fhome"in_err.txt"
	else
		curl -k -s -m $ssec --proxy $tproxy -L https://api.telegram.org/bot$token/getUpdates$Z1 1>$fhome"in.txt" 2>$fhome"in_err.txt"
	fi


fi
rm -f $fPID
