#!/bin/bash

home_trbot=/usr/share/abot2/
fhome=$home_trbot

line=$1
fmeaning=$2

meaning=$(sed -n 1p $fmeaning | tr -d '\r')

echo "line="$line", meaning="$meaning > $fhome"to-config-log2.txt"

str_col=$(grep -cv "^TTTTT" $fhome"sett.conf")
echo "str_col="$str_col >> $fhome"to-config-log2.txt"
rm -f $fhome"settings1.conf" && touch $fhome"settings1.conf"

for (( i=1;i<=$str_col;i++)); do
test=$(sed -n $i"p" $fhome"sett.conf")
if [ "$i" -eq "$line" ]; then
	echo "i=line="$i >> $fhome"to-config-log2.txt"
	echo $meaning >> $fhome"settings1.conf"
else
	echo $test >> $fhome"settings1.conf"
fi
done

cp -f $fhome"settings1.conf" $fhome"sett.conf"

