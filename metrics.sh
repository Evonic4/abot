#!/bin/bash
export PATH="$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin"

fhome=/usr/share/abot2/
fstat=$fhome"stat/"
fPID=$fhome"pid/metrics_pid.txt"

logger()
{
local date1=$(date '+ %Y-%m-%d %H:%M:%S')
echo $date1" metrics_"$bui": "$1
}



init()
{
logger "init start"
bui=$(sed -n 9"p" $fhome"sett.conf" | tr -d '\r')
metric_prefix="abot"
logger "init metric_prefix="$metric_prefix
logger "----"
}



to_metrics()
{
#echo " "
logger "to_metrics start"

rm -f $fhome"1.prom"
local date2=$(date '+ %Y%m%d%H%M%S'| sed 's/^[ \t]*//;s/[ \t]*$//')
local str_col_ml=0
#echo $metric_prefix"_keepalive "${date2} > $fhome"1.prom"

echo $(sed -n 1"p" $fhome"lastid.txt" | tr -d '\r') > $fstat"tlastid.txt"
echo $(sed -n 20"p" $fhome"sett.conf" | tr -d '\r') > $fstat"silent_mode.txt"
echo $(sed -n 3"p" $fhome"sett.conf" | tr -d '\r') > $fstat"alerting_mode.txt"
echo $(sed -n 6"p" $fhome"sett.conf" | tr -d '\r') > $fstat"work_state.txt"
echo $(sed -n 60"p" $fhome"sett.conf" | tr -d '\r') > $fstat"email_send_alert.txt"
echo $(sed -n 62"p" $fhome"sett.conf" | tr -d '\r') > $fstat"email_accept_alert.txt"
echo $(sed -n 43"p" $fhome"sett.conf" | tr -d '\r') > $fstat"hc.txt"
echo $(sed -n 34"p" $fhome"sett.conf" | tr -d '\r') > $fstat"papi.txt"
echo $(sed -n 55"p" $fhome"sett.conf" | tr -d '\r') > $fstat"mutej_mask_on.txt"
echo $(sed -n 40"p" $fhome"sett.conf" | tr -d '\r') > $fstat"start_message.txt"

echo $metric_prefix"_keepalive{bname=\""${bui}"\"} "$date2 > $fhome"1.prom"

find $fstat -maxdepth 1 -type f -name '*.txt' | sort > $fhome"monit_list.txt"
str_col_ml=$(grep -c '' $fhome"monit_list.txt")
#logger "to_metrics str_col_ml="$str_col_ml

if [ "$str_col_ml" -gt "0" ]; then
for (( i=1;i<=$str_col_ml;i++)); do
	test=$(sed -n $i"p" $fhome"monit_list.txt" | tr -d '\r')
	#logger "to_metrics test="$test
	
	basename $test > $fhome"monit_bn.txt"
	metric_name=$(sed -n 1"p" $fhome"monit_bn.txt" | sed 's/.txt//g' | sed 's/^[ \t]*//;s/[ \t]*$//' | tr -d '\r')
	metric_value=$(sed -n 1"p" $test | tr -d '\r')
	
	if ! [ -z "$metric_name" ] && ! [ -z "$metric_value" ]; then
		echo $metric_prefix"_"$metric_name"{bname=\""${bui}"\"} "$metric_value >> $fhome"1.prom"
		#logger "to_metrics metric ["$metric_prefix"_"$metric_name" "$metric_value"]"
	else
		logger "to_metrics metric ERROR from test="$test
	fi
done
else
logger "to_metrics str_col_ml is NULL"
fi

cp -f $fhome"1.prom" $fhome"ne/1.prom"
}



#-----START--------------
PID=$$
echo $PID > $fPID

logger "start metrics"
init

logger "start ne port=9100"
cp -f $fhome"0.sh" $fhome"start_ne.sh"
echo $fhome"node_exporter --collector.textfile --collector.textfile.directory "$fhome"ne --web.listen-address=\":9100\" 1>/dev/null 2>/dev/null &" >> $fhome"start_ne.sh"
chmod +rx $fhome"start_ne.sh"
$fhome"start_ne.sh"

while true; do
	sleep 10
	to_metrics
done

rm -f $fPID

