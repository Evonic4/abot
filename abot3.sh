#!/bin/bash
export PATH="$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin"

#переменные
fhome=/usr/share/abot2/
fhsender=$fhome"sender/"
fhsender1=$fhsender"1/"
fhsender2=$fhsender"2/"
fhsendmail=$fhome"sendmail/"
fstat=$fhome"stat/"
f_send=$fhome"send_abot3.txt"
lev_log=$(sed -n 11"p" $fhome"sett.conf" | tr -d '\r')
fPID=$fhome"pid/abot3_pid.txt"
rm -f $fhome"alerts3.txt"
rm -f $fhome"alerts4.txt"



function Init() 
{
[ "$lev_log" == "1" ] && logger "Init"
regim=$(sed -n 3"p" $fhome"sett.conf" | tr -d '\r')
pproxy=$(sed -n 5"p" $fhome"sett.conf" | tr -d '\r')
bui=$(sed -n 9"p" $fhome"sett.conf" | tr -d '\r')
progons=$(sed -n 10"p" $fhome"sett.conf" | tr -d '\r')
lev_log=$(sed -n 11"p" $fhome"sett.conf" | tr -d '\r')
tst=$(sed -n 12"p" $fhome"sett.conf" | tr -d '\r')
rocketchat=$(sed -n 15"p" $fhome"sett.conf" | tr -d '\r')

mdt_start=$(sed -n 21"p" $fhome"sett.conf" | sed 's/\://g' | tr -d '\r')
mdt_end=$(sed -n 22"p" $fhome"sett.conf" | sed 's/\://g' | tr -d '\r')

echo $(sed -n 30"p" $fhome"sett.conf" | tr -d '\r') > $fhome"promapi_list.txt"
ssec=$(sed -n 31"p" $fhome"sett.conf" | tr -d '\r')
label1=$(sed -n 32"p" $fhome"sett.conf" | tr -d '\r')
groupp=$(sed -n 33"p" $fhome"sett.conf" | tr -d '\r')
pappi=$(sed -n 34"p" $fhome"sett.conf" | tr -d '\r')

bicons=$(sed -n 41"p" $fhome"sett.conf" | tr -d '\r')
sty=$(sed -n 42"p" $fhome"sett.conf" | tr -d '\r')

special_mute=0

em=$(sed -n 60"p" $fhome"sett.conf" | tr -d '\r')

severity4=$(sed -n 90"p" $fhome"sett.conf" | tr -d '\r')
unic4=$(sed -n 91"p" $fhome"sett.conf" | tr -d '\r')
#mutejf=$(sed -n 49"p" $fhome"sett.conf" | tr -d '\r')



kkik=0
kkik1=0
bic="0"
styc="0"

snu=0	#номер файла sender_queue
}


function logger()
{
local date1=$(date '+ %Y-%m-%d %H:%M:%S')
echo $date1" abot3_"$bui": "$1
}



function alert_bot()
{
logger "alert_bot "$promapi
str_col_p=0
#[ "$lev_log" == "1" ] && logger "prom api checks"

autohcheck;
if [ "$autohcheck_rez" -eq "0" ]; then
	[ -z "$pproxy" ] && curl -k -s -m 4 "$promapi" | jq '.' > $fhome"a3.txt"
	! [ -z "$pproxy" ] && curl -k -s -m 4 --proxy $pproxy "$promapi" | jq '.' > $fhome"a3.txt"
	
	[ "$lev_log" == "1" ] && cat $fhome"a3.txt"
	if [ $(grep -c '\"status\"\: \"success\"' $fhome"a3.txt" ) -eq "1" ]; then
		logger "alert_bot GET status success promapi="$promapi
		str_col_p=$(grep -c '' $fhome"a3.txt")
		logger "alert_bot bot api str_col_p="$str_col_p

		if [ "$str_col_p" -gt "6" ]; then
			num_alerts=$(grep -c 'alertname' $fhome"a3.txt")
			#echo "" > $fhome"newalerts.txt"
			redka;
		fi
	
	[ "$str_col_p" -gt "5" ] && str_col_p_all=$((str_col_p_all+1)); 	#если по нулям
	fi
else
	logger "alert_bot GET status ERROR promapi="$promapi
fi

#[ "$lev_log" == "1" ] && logger "prom api checks end"
}



function gen_id_alert()
{
local oldid=$(sed -n 1"p" $fstat"alert_id.txt" | tr -d '\r')
newid=$((oldid+1))
[ "$?" -ne "0" ] && newid=$(sed -n 7"p" $fhome"sett.conf" | tr -d '\r')

echo $newid > $fstat"alert_id.txt"
newid1=$newid
}


function redka()
{
special_mute=1
[ "$lev_log" == "1" ] && logger "start redka"
logger "redka num_alerts="$num_alerts

for (( i1=0;i1<$num_alerts;i1++)); do
rm -f $f_send

state=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].state' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
if [ "$state" == "firing" ]; then

alertname=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.alertname' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
groupp1=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.'${label1}'' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
inst=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.instance' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
jober=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.job' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
severity=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.'${severity4}'' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
urler=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.url' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
desc=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].annotations.description' | sed 's/"/ /g' | sed 's/UTC/ /g' | sed 's/+0000/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
unic=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.'${unic4}'' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
#unic=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].annotations.unicum' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')

webhook=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.webhook' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
annot_url=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.annot_url' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
annot_text=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.annot_text' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
annot_tag=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.annot_tag' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
annot_atoken=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.annot_atoken' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')

script=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].labels.script' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')
annot_scenv=$(cat $fhome"a3.txt" | jq '.data.alerts['${i1}'].annotations.annot_scenv' | sed 's/"/ /g' | sed 's/^[ \t]*//;s/[ \t]*$//')

[ "$urler" == "null" ] && urler=""
[ "$webhook" == "null" ] && webhook=""
[ "$annot_url" == "null" ] && annot_url=""
[ "$annot_text" == "null" ] && annot_text=""
[ "$annot_tag" == "null" ] && annot_tag=""
[ "$annot_atoken" == "null" ] && annot_atoken=""
[ "$script" == "null" ] && script=""
[ "$annot_scenv" == "null" ] && annot_scenv=""

[ "$lev_log" == "1" ] && logger "redka i1="$i1
[ "$lev_log" == "1" ] && logger "redka alertname="$alertname
[ "$lev_log" == "1" ] && logger "redka groupp1="$groupp1
[ "$lev_log" == "1" ] && logger "redka severity="$severity
[ "$lev_log" == "1" ] && logger "redka inst="$inst
[ "$lev_log" == "1" ] && logger "redka jober="$jober
[ "$lev_log" == "1" ] && logger "redka desc="$desc
[ "$lev_log" == "1" ] && logger "redka unic="$unic
[ "$lev_log" == "1" ] && logger "redka urler="$urler

[ "$lev_log" == "1" ] && logger "redka webhook="$webhook
[ "$lev_log" == "1" ] && logger "redka annot_url="$annot_url
[ "$lev_log" == "1" ] && logger "redka annot_text="$annot_text
[ "$lev_log" == "1" ] && logger "redka annot_tag="$annot_tag
[ "$lev_log" == "1" ] && logger "redka annot_atoken="$annot_atoken

[ "$lev_log" == "1" ] && logger "redka script="$script
[ "$lev_log" == "1" ] && logger "redka annot_scenv="$annot_scenv


#-----------------процедура-------
fromm="t"
redka2;
#--------------------процедура-------

fi	#state=firing
done
#to_send;
}


function redka2()
{
logger "redka2"
bic="0"
styc="0"
code2=""
local desc11=""

if [ "$severity" != "keepalive" -a "$groupp" == "$groupp1" ]; then

finger=$(echo -n $alertname$inst$jober$severity$unic | md5sum | awk '{print $1}')
echo $finger >> $fhome"newalerts.txt"
logger "redka2 finger="$finger

[ "$severity" == "info" ] && styc="1" && code2=$(echo "<b><a href=\"$urler\" target=\"_blank\">⚪</a></b>")
[ "$severity" == "warning" ] && styc="2" && code2=$(echo "<b><a href=\"$urler\" target=\"_blank\">🟡</a></b>")
[ "$severity" == "average" ] && styc="3" && code2=$(echo "<b><a href=\"$urler\" target=\"_blank\">🟠</a></b>")
[ "$severity" == "high" ] && styc="4" && code2=$(echo "<b><a href=\"$urler\" target=\"_blank\">🔴</a></b>")
[ "$severity" == "disaster" ] && styc="5" && code2=$(echo "<b><a href=\"$urler\" target=\"_blank\">🟤</a></b>")

severity1=""
severity2=", severity: "$severity
[ "$sty" == "2" ] && severity1=$severity2


desc3=""
if ! [ -z "$tst" ]; then
desc1=$(echo $desc | awk -F", ${tst}:" '{print $1}')
desc2=$(echo $desc | awk -F", ${tst}:" '{print $2}'| awk -F"." '{print $1}')
desc=$desc1
desc11=$(echo $desc1 | sed 's/^[ \t]*//;s/[ \t]*$//')
logger "redka2 desc11="$desc11
[ -z "$desc11" ] && return 1;

desc3=", "$tst":"$desc2 #Started at 
desc4=", Started at "$desc2
[ "$lev_log" == "1" ] && logger "redka2 new desc="$desc
fi

logger "redka2 finger="$finger
if ! [ "$(grep $finger $fhome"alerts.txt")" ]; then
	logger "- new alert"
	#if ! [ "$(grep $finger $fhome"delete.txt")" ]; then		#более не используется com_mutej
		[ "$lev_log" == "1" ] && logger "-1"
		gen_id_alert;
		[ "$bicons" == "1" ] && bic="1"
		echo $newid1": "$finger >> $fhome"alerts.txt"
		logger "redka2 newid1="$newid1
		
		[ "$sty" == "0" ] && echo $newid1": "$desc$desc4 >> $fhome"alerts2.txt"
		[ "$sty" == "1" ] && echo $code2$newid1": "$desc$desc4 >> $fhome"alerts2.txt"
		[ "$sty" == "2" ] && echo $newid1": "$desc$severity1$desc4 >> $fhome"alerts2.txt"
		
		[ "$silent_mode" == "on" ] && ! [ "$severity" == "high" ] && ! [ "$severity" == "disaster" ] && add_alerts34;
		
		[ "$bicons" == "0" ] && [ "$sty" == "0" ] && echo "[ALERT] "$newid1": "$desc$desc3 >> $f_send
		[ "$bicons" == "0" ] && [ "$sty" == "1" ] && echo "[ALERT] "$newid1": "$desc$desc3 >> $f_send
		[ "$bicons" == "0" ] && [ "$sty" == "2" ] && echo "[ALERT] "$newid1": "$desc$severity1$desc3 >> $f_send
		[ "$bicons" == "1" ] && [ "$sty" == "0" ] && echo $newid1": "$desc$desc3 >> $f_send
		[ "$bicons" == "1" ] && [ "$sty" == "1" ] && echo $code2$newid1": "$desc$desc3 >> $f_send
		[ "$bicons" == "1" ] && [ "$sty" == "2" ] && echo $newid1": "$desc$severity1$desc3 >> $f_send
		
		[ "$em" == "1" ] && MSUBJ="[ALERT] "$bui" Problem "$newid1$severity2 && MBODY="[ALERT] "$newid1": "$desc$desc3 && smail;
		! [ -z "$webhook" ] && webhooker;
		! [ -z "$annot_url" ] && annoter;
		! [ -z "$script" ] && scripter;
		
		[ "$fromm" == "m" ] && echo $finger >> $fhome"alerts_mail.txt"
		cat $fhome"alerts_mail.txt"
		
		#silent_mode
		s_url=$urler
		if [ "$silent_mode" == "on" ]; then
		[ "$severity" == "high" ] && s_mute=$(sed -n 48"p" $fhome"sett.conf" | tr -d '\r') && to_send;
		[ "$severity" == "disaster" ] && s_mute=$(sed -n 48"p" $fhome"sett.conf" | tr -d '\r') && to_send;
		else
		s_mute=$(sed -n 48"p" $fhome"sett.conf" | tr -d '\r')
		to_send;
		fi
	#else
	#logger "redka2 finger "$finger" already removed earlier"
	#fi
else
logger "redka2 finger "$finger" is already in alerts"
fi
fi

}


annoter ()
{
logger "annoter start "$finger
cp -f $fhome"0.sh" $fhome"annot/annot_"$finger".sh"

echo "curl -X POST "$annot_url" \\" >> $fhome"annot/annot_"$finger".sh"
echo "  -H 'Content-Type: application/json' \\" >> $fhome"annot/annot_"$finger".sh"
echo "  -H 'Authorization: Bearer "$annot_atoken"' \\" >> $fhome"annot/annot_"$finger".sh"
echo "--data '{" >> $fhome"annot/annot_"$finger".sh"
echo "\"text\": \""$annot_text"\"," >> $fhome"annot/annot_"$finger".sh"
echo "\"tags\": [\""$annot_tag"\"]" >> $fhome"annot/annot_"$finger".sh"
echo "  }' 1>"$fhome"annot/annot_"$finger".log 2>&1" >> $fhome"annot/annot_"$finger".sh"

perl -pi -e "s/\r\n/\n/" $fhome"annot/annot_"$finger".sh"
chmod +rx $fhome"annot/annot_"$finger".sh"
$fhome"annot/annot_"$finger".sh" 1>$fhome"annot/"$finger".log" 2>&1 &
}


webhooker()
{
logger "webhooker start "$finger
cp -f $fhome"0.sh" $fhome"wh/webhooker_"$finger".sh"
echo "curl -L -k -m 13 "$webhook" 1>"$fhome"wh/webhooker_"$finger".log 2>&1" >> $fhome"wh/webhooker_"$finger".sh"

perl -pi -e "s/\r\n/\n/" $fhome"wh/webhooker_"$finger".sh"
chmod +rx $fhome"wh/webhooker_"$finger".sh"
$fhome"wh/webhooker_"$finger".sh" 1>$fhome"wh/"$finger".log" 2>&1 &
}


scripter()
{
logger "scripter finger="$finger" start "$fhome"sc/"$script" "$annot_scenv
export scenv=$annot_scenv

perl -pi -e "s/\r\n/\n/" $fhome"sc/"$script
chmod +rx $fhome"sc/"$script
$fhome"sc/"$script 1>$fhome"sc/"$finger".log" 2>&1 &
}



sender_queue_mail ()
{
snu_mail="B_"$(date +%s%N)
logger "smail sender_queue_mail snu_mail="$snu_mail
}


smail()
{
sender_queue_mail;
echo $MSUBJ > $fhsendmail$snu_mail".txt"
echo $MBODY >> $fhsendmail$snu_mail".txt"
}



resolv_sever2()
{
smt1=""; smt2=""; smt3=""; smt4=""
smt1=$(grep $alerts_id $fhome"alerts2.txt" | grep "&#128996;" )
! [ -z "$smt1" ] && severity2=", severity: disaster"
smt2=$(grep $alerts_id $fhome"alerts2.txt" | grep "&#128308;" )
! [ -z "$smt2" ] && severity2=", severity: high"
smt3=$(grep $alerts_id $fhome"alerts2.txt" | grep "severity: high" )
! [ -z "$smt3" ] && severity2=", severity: high"
smt4=$(grep $alerts_id $fhome"alerts2.txt" | grep "severity: disaster" )
! [ -z "$smt4" ] && severity2=", severity: disaster"
}


comm_vessels()
{
local str_col=0
special_mute=2
[ "$lev_log" == "1" ] && logger "comm_vessels checks"
str_col=$(grep -c '' $fhome"alerts.txt")
logger "comm_vessels alerts str_col="$str_col
for (( i=1;i<=$str_col;i++)); do
	rm -f $f_send
	alerts_fp=$(sed -n $i"p" $fhome"alerts.txt" | awk '{print $2}' | tr -d '\r')
	alerts_id=$(sed -n $i"p" $fhome"alerts.txt" | awk '{print $1}' | tr -d '\r')
	
	newalerts_num=$(grep -n "$alerts_fp" $fhome"newalerts.txt" | awk -F":" '{print $1}' | tr -d '\r')
	[ "$lev_log" == "1" ] && logger "comm_vessels alerts_fp="$alerts_fp
	[ "$lev_log" == "1" ] && logger "comm_vessels alerts_id="$alerts_id
	[ "$lev_log" == "1" ] && logger "comm_vessels newalerts_num="$newalerts_num
	if [ -z "$newalerts_num" ] && [ "$(grep -c $alerts_fp $fhome"alerts_mail.txt")" -eq "0" ]; then 	#если нет в newalerts и нет в почта-алертах
		[ "$lev_log" == "1" ] && logger "comm_vessels check RESOLV alerts_fp="$alerts_fp
		
		#---resolved
		[ "$bicons" == "1" ] && bic="2"
		[ "$lev_log" == "1" ] && logger "comm_vessels resolved bic="$bic
		
		desc4=$(grep $alerts_id $fhome"alerts2.txt" | tr -d '\r')
		[ "$lev_log" == "1" ] && logger "comm_vessels resolved desc4="$desc4
		local date2=$(date '+ %Y-%m-%d %H:%M:%S')
		desc3=", timestamp: "$date2
		[ "$bicons" == "0" ] && echo "[OK] "$desc4$desc3 >> $f_send && idprob=$(sed -n "1p" $f_send | tr -d '\r' | awk '{print $2}')
		[ "$bicons" != "0" ] && echo $desc4$desc3 >> $f_send && idprob=$(sed -n "1p" $f_send | tr -d '\r' | awk -F"</b>" '{print $2}' | awk '{print $1}')
		logger "comm_vessels RESOLVED idprob="$idprob" finger="$alerts_fp
		
		resolv_sever2;
		[ "$lev_log" == "1" ] && logger "comm_vessels resolv_sever2"
		desc4=$(grep $alerts_id $fhome"alerts2.txt" | tr -d '\r' | awk -F"</b>" '{print $2}')
		[ "$lev_log" == "1" ] && logger "comm_vessels resolved desc4="$desc4
		[ "$em" == "1" ] && MSUBJ="[OK] "$bui" Resolved "$idprob$severity2 && MBODY="[OK] "$desc4$desc3 && smail;
		
		
		#--silent_mode
		if [ "$silent_mode" == "on" ]; then
		logger "comm_vessels resolved smt1="$smt1", smt2="$smt2", smt3="$smt3", smt4="$smt4
		! [ -z "$smt1" ] || ! [ -z "$smt2" ] || ! [ -z "$smt3" ] || ! [ -z "$smt4" ] && s_mute=$(sed -n 49"p" $fhome"sett.conf" | tr -d '\r') && to_send;
		else
			[ "$lev_log" == "1" ] && logger "comm_vessels to_send"
			s_mute=$(sed -n 49"p" $fhome"sett.conf" | tr -d '\r')
			! [ -z "$alerts_id" ] && to_send
			#to_send;
		fi
		
		#--resolv
		sed -i "/$alerts_id/d" $fhome"alerts.txt"
		sed -i "/$alerts_id/d" $fhome"alerts2.txt"
		sed -i "/$alerts_fp/d" $fhome"alerts_mail.txt"
		[ "$silent_mode" == "on" ] && resolv_alerts34;
	else
		[ "$lev_log" == "1" ] && logger "comm_vessels check "$alerts_fp" in newalerts.txt or alerts_mail detected"
	fi

done

echo "" > $fhome"newalerts.txt"
}


function add_alerts34()
{
[ "$lev_log" == "1" ] && logger "add_alerts34 "$newid1": "$finger
echo $newid1": "$finger >> $fhome"alerts3.txt"
[ "$sty" == "0" ] && echo $newid1": "$desc$desc4 >> $fhome"alerts4.txt"
[ "$sty" == "1" ] && echo $code2$newid1": "$desc$desc4 >> $fhome"alerts4.txt"
[ "$sty" == "2" ] && echo $newid1": "$desc$severity1$desc4 >> $fhome"alerts4.txt"
}
function resolv_alerts34()
{
[ "$lev_log" == "1" ] && logger "resolv_alerts34 alerts_id="$alerts_id
#--resolved
sed -i "/$alerts_id/d" $fhome"alerts3.txt"
sed -i "/$alerts_id/d" $fhome"alerts4.txt"
}

send_def ()
{
s_url=""
s_sty=0
s_bic=0
}


resolved_mail () 
{
logger "resolved_mail"
local idfp=""
local descrip1=""
local descrip2=""
local col1=0
local col2=0
rm -f $f_send

finger=$(echo -n $alertname$inst$jober$severity$unic | md5sum | awk '{print $1}')

logger "resolved_mail finger="$finger

if [ "$(grep -c $finger $fhome"alerts.txt")" -gt "0" ]; then
	alerts_id=$(grep $finger $fhome"alerts.txt" | awk '{print $1}' | tr -d '\r')
	logger "resolved_mail alerts_id="$alerts_id

	
	[ "$bicons" == "1" ] && bic="2"
	descrip1=$(grep $alerts_id $fhome"alerts2.txt" | tr -d '\r')
	local date2=$(date '+ %Y-%m-%d %H:%M:%S')
	descrip2=", timestamp: "$date2
	[ "$bicons" == "0" ] && echo "[OK] "$descrip1$descrip2 >> $f_send && idprob=$(sed -n "1p" $f_send | tr -d '\r' | awk '{print $2}')
	[ "$bicons" != "0" ] && echo $descrip1$descrip2 >> $f_send && idprob=$(sed -n "1p" $f_send | tr -d '\r' | awk -F"</b>" '{print $2}' | awk '{print $1}')
	logger "resolved_mail idprob="$idprob" finger="$finger
	
	resolv_sever2;
	
	desc4=$(grep $alerts_id $fhome"alerts2.txt" | tr -d '\r' | awk -F"</b>" '{print $2}')
	[ "$em" == "1" ] && MSUBJ="[OK] "$bui" Resolved "$idprob$severity2 && MBODY="[OK] "$desc4$descrip2 && smail;
	
	#--silent_mode
	if [ "$silent_mode" == "on" ]; then
	logger "resolved_mail resolved smt1="$smt1", smt2="$smt2", smt3="$smt3", smt4="$smt4
	! [ -z "$smt1" ] || ! [ -z "$smt2" ] || ! [ -z "$smt3" ] || ! [ -z "$smt4" ] && s_mute=$(sed -n 49"p" $fhome"sett.conf" | tr -d '\r') && to_send;
	else
		[ "$lev_log" == "1" ] && logger "resolved_mail to_send"
		s_mute=$(sed -n 49"p" $fhome"sett.conf" | tr -d '\r')
		! [ -z "$alerts_id" ] && to_send
		#to_send;
	fi
	
	#--resolved
	sed -i "/$alerts_id/d" $fhome"alerts.txt"
	sed -i "/$alerts_id/d" $fhome"alerts2.txt"
	sed -i "/$finger/d" $fhome"alerts_mail.txt"
	
	[ "$silent_mode" == "on" ] && resolv_alerts34;
else
	logger "resolved_mail ERROR -> finger not found"
fi

}



silent_mode ()
{
local sm=0
local sm2=0
local vivod=0
local silent_mode2=""
silent_mode2=$silent_mode

silent_mode="off"

[ "$lev_log" == "1" ] && logger "--------------silent_mode------------------"
sm=$(sed -n 20"p" $fhome"sett.conf" | tr -d '\r')			#тихий режим по ночам 0-выключен, 1-включен
if [ "$sm" == "1" ]; then
		mdt1=$(date '+%H:%M:%S' | sed 's/\://g' | tr -d '\r')
		[ "$lev_log" == "1" ] && logger "silent_mode mdt1="$mdt1
		[ "$lev_log" == "1" ] && logger "silent_mode mdt_start="$mdt_start
		[ "$lev_log" == "1" ] && logger "silent_mode mdt_end="$mdt_end
		if ([ "$mdt1" \> "$mdt_start" ] && [ "$mdt1" \> "$mdt_end" ] && [ "$mdt_start" \> "$mdt_end" ]) || ([ "$mdt1" \> "$mdt_start" ] && [ "$mdt1" \< "$mdt_end" ] && [ "$mdt_start" \< "$mdt_end" ]) || ([ "$mdt_start" \= "$mdt_end" ])	|| ([ "$mdt1" \< "$mdt_start" ] && [ "$mdt1" \< "$mdt_end" ] && [ "$mdt_start" \> "$mdt_end" ]); then
			silent_mode="on"
			sm2=1
		fi
		vivod=$(sed -n 23"p" $fhome"sett.conf" | tr -d '\r')		#выводить нерезолвные алерты за время тихого режим, если manager + если не замьючены системные
		[ "$regim" == "1" ] && [ "$silent_mode2" == "on" ] && [ "$silent_mode" == "off" ] && [ "$vivod" == "1" ] && $fhome"job2.sh" && otv=$fhome"job2.txt" && send_def && send2	#вывод в бота alerts4.txt
		[ "$silent_mode2" == "off" ] && [ "$silent_mode" == "on" ] && rm -f $fhome"alerts3.txt" && rm -f $fhome"alerts4.txt"
fi
logger "silent_mode="$silent_mode
echo $sm2 > $fstat"silent_mode.txt"

}



function to_send()
{
[ "$lev_log" == "1" ] && logger "to_send start"

regim=$(sed -n 3"p" $fhome"sett.conf" | tr -d '\r')

if [ -f $f_send ]; then
	if [ "$regim" == "1" ]; then
		logger "Regim ON"
		otv=$f_send
		send
		rm -f $f_send
	fi
fi

}



send ()
{
logger "send start otv="
local mute_job=0
local gftest1=0
local gftest2=0
local gftest3=0

cat $otv

#special_mute=1 alerts; =2 resolv 

#mute mask alerts
if [ "$special_mute" -eq "1" ]; then
	[ "$lev_log" == "1" ] && logger "send special_mute=1"
	if [ "$(sed -n 50"p" $fhome"sett.conf" | tr -d '\r')" == "1" ]; then
		[ "$lev_log" == "1" ] && logger "send conf32=1"
		if ! [ -z "$(sed -n 51"p" $fhome"sett.conf" | tr -d '\r')" ]; then
			[ "$lev_log" == "1" ] && logger "send conf33!=_"
			gftest1=$(sed -n 51"p" $fhome"sett.conf" | tr -d '\r')
			gftest2=$(cat $otv | grep -cE $gftest1)
			[ "$lev_log" == "1" ] && logger "send gftest1="$gftest1
			[ "$lev_log" == "1" ] && logger "send gftest2="$gftest2
			if [ "$gftest2" -gt "0" ]; then
				[ "$lev_log" == "1" ] && logger "send otv alert mask >0"
				s_mute=1
			fi
		fi
	fi
fi
#mute mask resolv
if [ "$special_mute" -eq "2" ]; then
	[ "$lev_log" == "1" ] && logger "send special_mute=1"
	if [ "$(sed -n 52"p" $fhome"sett.conf" | tr -d '\r')" == "1" ]; then
		[ "$lev_log" == "1" ] && logger "send conf34=1"
		if ! [ -z "$(sed -n 53"p" $fhome"sett.conf" | tr -d '\r')" ]; then
			[ "$lev_log" == "1" ] && logger "send conf35!=_"
			gftest1=$(sed -n 53"p" $fhome"sett.conf" | tr -d '\r')
			gftest2=$(cat $otv | grep -cE $gftest1)
			[ "$lev_log" == "1" ] && logger "send gftest1="$gftest1
			[ "$lev_log" == "1" ] && logger "send gftest2="$gftest2
			if [ "$gftest2" -gt "0" ]; then
				[ "$lev_log" == "1" ] && logger "send otv resolv mask >0"
				s_mute=1
			fi
		fi
	fi
fi
logger "send mutej !!!!!!!!!!"
#mutej mask mutejf mutej_onof
mutejf=$(sed -n 54"p" $fhome"sett.conf" | tr -d '\r')
mutej_onof=$(sed -n 55"p" $fhome"sett.conf" | tr -d '\r')
if [ "$mutej_onof" == "1" ]; then
	[ "$lev_log" == "1" ] && logger "send mutej_onof=1"
	logger "send mutejf="$mutejf; echo $mutejf
	if ! [ -z "$mutejf" ]; then
		gftest3=$(cat $otv | grep -cE "${mutejf}")
		[ "$lev_log" == "1" ] && logger "send gftest3="$gftest3
		[ "$gftest3" -gt "0" ] && mute_job=1
	fi
fi
[ "$lev_log" == "1" ] && logger "send mute_job="$mute_job
logger "send mutej !!!!!!!"

[ "$mute_job" -eq "0" ] && send2;

}


sender_queue ()
{
#snu=$(sed -n 1"p" $sender_id | tr -d '\r')
#snu=$((snu+1))
#echo $snu > $sender_id

snu="B_"$(date +%s%N)
logger "sender_queue snu="$snu
}


send1 () 
{

logger "send1 start-------------------------------------------------------"
[ "$lev_log" == "1" ] && logger "send1 mute_job="$mute_job

	sender_queue
	echo $fhsender2$snu".txt" > $fhome"sender3.txt"
	echo $bic >> $fhome"sender3.txt"							#спец картинок в уведомлениях 0-2
	echo $styc >> $fhome"sender3.txt"							#показ спец картинок severity 0-6
	echo $s_url >> $fhome"sender3.txt"							#урл
	echo $s_mute >> $fhome"sender3.txt"							#mute
	mv -f $otv $fhsender2$snu".txt"
	mv -f $fhome"sender3.txt" $fhsender1$snu".txt"


logger "send1 end-------------------------------------------------------"
}



send2 ()
{
logger "send2 start"

dl=$(wc -m $otv | awk '{ print $1 }')
echo "dl="$dl
if [ "0$dl" -gt "4000" ]; then
	sv=$(echo "$dl/4000" | bc)
	sv=$((sv+1))
	echo "sv="$sv
	$fhome"rex3.sh" $otv
	logger "send2 obrezka3"
	for (( i4=1;i4<=$sv;i4++)); do
		otv=$fhome"rez3"$i4".txt"
		send1;
		rm -f $fhome"rez3"$i4".txt"
	done
	
else
	if [ "0$dl" -lt "2" ]; then
		logger "send2 ERROR minimum dl<2"
	else
		send1;
	fi
fi
}



autohcheck ()
{
[ -z "$pproxy" ] && autohcheck_rez=$(curl -I -k -m 4 "$promapi" 2>&1 | grep -cE 'Failed|Could not resolve')
! [ -z "$pproxy" ] && autohcheck_rez=$(curl -I -k -m 4 --proxy $pproxy "$promapi" 2>&1 | grep -cE 'Failed|Could not resolve')
logger "autohcheck autohcheck_rez="$autohcheck_rez
#[ "$autohcheck_rez" -eq "0" ] && echo "U" > $fstat"prom_api_status"$k".txt"
#[ "$autohcheck_rez" -gt "0" ] && echo "D" > $fstat"prom_api_status"$k".txt"
[ "$autohcheck_rez" -eq "0" ] && echo "1" > $fstat"prom_api_status"$k".txt"
[ "$autohcheck_rez" -gt "0" ] && echo "0" > $fstat"prom_api_status"$k".txt"

#if [ "$autohcheck_rez" == "0" ]; then
#	echo "1" > $fstat"prom_api_status"$k".txt"
#else
#	echo "0" > $fstat"prom_api_status"$k".txt"
#fi
#echo $autohcheck_rez > $fstat"prom_api_status"$k".txt"

pappi=$(sed -n 34"p" $fhome"sett.conf" | tr -d '\r')

if [ "$autohcheck_rez" -gt "0" ]; then
  logger "autohcheck prom api Failed"
  #pappi=$(sed -n 34"p" $fhome"sett.conf" | tr -d '\r')
  [ "0${pappi}" -eq "0" ] && echo 0 > $fhome"pappi1_"$k".txt"		#pappi1=0
  
  if [ "$pappi" -gt "0" ]; then
	logger "autohcheck pappi>0"
	pappi1=$(sed -n 1"p" $fhome"pappi1_"$k".txt" | tr -d '\r')
	if [ "0${pappi1}" -eq "0" ]; then
		#dtna=$(date -d "$RTIME $pappi min" '+ %Y%m%d%H%M%S')
		echo $(date -d "$RTIME $pappi min" '+ %Y%m%d%H%M%S') > $fhome"napip"$k".txt"
		#echo $(date -d "$RTIME 10 sec" '+ %Y%m%d%H%M%S') > $fhome"napip_default"$k".txt"
		#pappi1=1
		echo 1 > $fhome"pappi1_"$k".txt"
		logger "autohcheck pappi1=1"
	else
		logger "autohcheck pappi1>0"
		dtna1=$(echo $(date '+ %Y%m%d%H%M%S') | sed 's/z/-/g' | tr -d '\r')
		dtna=$(sed -n 1"p" $fhome"napip"$k".txt" | sed 's/z/-/g' | tr -d '\r')
		logger "autohcheck dtna="$dtna
		logger "autohcheck dtna1="$dtna1
	
		if [ "$dtna1" -gt "$dtna" ]; then
			logger "autohcheck dtna1="$dtna1" > dtna="$dtna
			! [ -f $fhome"pappi_sum_time_"$k".txt" ] && echo $pappi > $fhome"pappi_sum_time_"$k".txt"
			local pappi_sum_time=$(sed -n 1"p" $fhome"pappi_sum_time_"$k".txt" | tr -d '\r')
			local promapi_vision=$(echo $promapi|sed 's/\/api\/v1\/alerts//g')
			echo "Prom API "$promapi_vision" down "$pappi_sum_time" min" > $fhome"pappi.txt"
			MBODY="Prom API "$promapi_vision" down "$pappi_sum_time" min"
			pappi_sum_time=$((pappi_sum_time+pappi))
			echo $pappi_sum_time > $fhome"pappi_sum_time_"$k".txt"
			#pappi1=0
			echo 0 > $fhome"pappi1_"$k".txt"
			logger "autohcheck pappi1=0"
			#echo > $fhome"alerts.txt"
			#echo > $fhome"alerts2.txt"
			otv=$fhome"pappi.txt"
			[ "$bicons" == "1" ] && bic="1"
			s_mute=$(sed -n 46"p" $fhome"sett.conf" | tr -d '\r')
			#sys
			[ "$(sed -n 45"p" $fhome"sett.conf" | tr -d '\r')" == "1" ] && s_mute="1"
			send;
			[ "$em" == "1" ] && MSUBJ="[papi] "$bui" Problem" && smail;
			#pappiOK=1
			echo 1 > $fhome"pappiOK_"$k".txt"
		else 
			logger "autohcheck >"
		fi
	fi
  fi
else
	logger "autohcheck prom api OK"
	#pappi1=0
	echo 0 > $fhome"pappi1_"$k".txt"
	! [ -f $fhome"pappiOK_"$k".txt" ] && echo 0 > $fhome"pappiOK_"$k".txt"
	pappiOK=$(sed -n 1"p" $fhome"pappiOK_"$k".txt" | tr -d '\r')
	if [ "$pappiOK" -eq "1" ]; then
		local promapi_vision=$(echo $promapi|sed 's/\/api\/v1\/alerts//g')
		echo "Prom API "$promapi_vision" up" > $fhome"pappi.txt"
		echo $pappi > $fhome"pappi_sum_time_"$k".txt"
		otv=$fhome"pappi.txt"
		[ "$bicons" == "1" ] && bic="2"
		s_mute=$(sed -n 46"p" $fhome"sett.conf" | tr -d '\r')
		#sys
		[ "$(sed -n 45"p" $fhome"sett.conf" | tr -d '\r')" == "1" ] && s_mute="1"
		send;
		[ "$em" == "1" ] && [ "$pappi" -gt "0" ] && MBODY="Prom API "$promapi_vision" up"; MSUBJ="[papi] "$bui" Resolved" && smail;
		#pappiOK=0
		echo 0 > $fhome"pappiOK_"$k".txt"
	fi
fi

}


PID=$$
echo $PID > $fPID
logger "start abot3"
Init;

#promapi_list
unset pri; 
declare -a pri;
pri=( $(cat $fhome"promapi_list.txt") )
echo "pri="${pri[@]}



while true
do
sleep $ssec
silent_mode;

echo "" > $fhome"newalerts.txt"
str_col_p_all=0
for k in ${!pri[*]}; do
    logger "promapi k="$k"  -  "${pri[${k}]}
	promapi=${pri[${k}]}
	#logger "promapi="$promapi
	alert_bot
done
[ "$str_col_p_all" -gt "0" ] && comm_vessels;


#[ "$chm" -eq "1" ] && check_mail;

kkik=$(($kkik+1))
[ "$kkik" -ge "$progons" ] && Init

#kkik1=$((kkik%5))
#[ "$kkik1" -eq "0" ] && autohcheck

done



rm -f $fPID

