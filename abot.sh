#!/bin/bash
export PATH="$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin"
ver="0.81"

#переменные
fhome=/usr/share/abot2/
fhsender=$fhome"sender/"
fhsender1=$fhsender"1/"
fhsender2=$fhsender"2/"
dir_queue_rc=$fhsender"queue_rc/"
dir_queue_mm=$fhsender"queue_mm/"
dir_queue_tg=$fhsender"queue_tg/"
fstat=$fhome"stat/"
fPID=$fhome"pid/abot_pid.txt"
sender_list=$fhome"sender_list.txt"
perl -pi -e "s/\r\n/\n/" $fhome"sc/setup.sh"
chmod +rx $fhome"sc/setup.sh"
$fhome"sc/setup.sh"
echo $ver > $fstat"ver.txt"
cp -f $fhome"settings.conf" $fhome"sett.conf"








function Init2() 
{
logger "Init"
#rm -rf $fhsender
mkdir -p $fhsender1
mkdir -p $fhsender2

token=$(sed -n "1p" $fhome"sett.conf"| awk -F"|" '{print $1}' | tr -d '\r')
tproxy=$(sed -n "1p" $fhome"sett.conf"| awk -F"|" '{print $2}' | tr -d '\r')
chat_id=$(sed -n "2p" $fhome"sett.conf" | sed 's/z/-/g' | tr -d '\r')
#proxy=$(sed -n 5"p" $fhome"sett.conf" | tr -d '\r')
opov=$(sed -n 6"p" $fhome"sett.conf" | tr -d '\r')

startid=$(sed -n 7"p" $fhome"sett.conf" | tr -d '\r')
#start number notify
! [ -f $fstat"alert_id.txt" ] && echo $startid > $fstat"alert_id.txt"

ssec1=$(sed -n 8"p" $fhome"sett.conf" | tr -d '\r')
logger "ssec1="$ssec1
bui=$(sed -n 9"p" $fhome"sett.conf" | tr -d '\r')
progons=$(sed -n 10"p" $fhome"sett.conf" | tr -d '\r')

ssec=$(sed -n 13"p" $fhome"sett.conf" | tr -d '\r')

bicons=$(sed -n 41"p" $fhome"sett.conf" | tr -d '\r')
sty=$(sed -n 42"p" $fhome"sett.conf" | tr -d '\r')

em=$(sed -n 60"p" $fhome"sett.conf" | tr -d '\r')

rocketchat_url=$(sed -n 15"p" $fhome"sett.conf"| awk -F"|" '{print $1}' | tr -d '\r')
rocketchat_userid=$(sed -n 15"p" $fhome"sett.conf"| awk -F"|" '{print $2}' | tr -d '\r')
rocketchat_token=$(sed -n 15"p" $fhome"sett.conf"| awk -F"|" '{print $3}' | tr -d '\r')
rocketchat_channel=$(sed -n 15"p" $fhome"sett.conf"| awk -F"|" '{print $4}' | tr -d '\r')
rocketchat_tproxy=$(sed -n 15"p" $fhome"sett.conf"| awk -F"|" '{print $5}' | tr -d '\r')

mattermost_url=$(sed -n 16"p" $fhome"sett.conf"| awk -F"|" '{print $1}' | tr -d '\r')
mattermost_ab=$(sed -n 16"p" $fhome"sett.conf"| awk -F"|" '{print $2}' | tr -d '\r')
mattermost_chid=$(sed -n 16"p" $fhome"sett.conf"| awk -F"|" '{print $3}' | tr -d '\r')
mattermost_tproxy=$(sed -n 16"p" $fhome"sett.conf"| awk -F"|" '{print $4}' | tr -d '\r')

#logger "Init oko="$oko
logger "Init token="$token
logger "Init rocketchat_url="$rocketchat_url
logger "Init mattermost_url="$mattermost_url

kkik=0

#stat
#sendok=$(sed -n 1"p" $fstat"stat_tok_out.txt" | tr -d '\r')
#senderr=$(sed -n 1"p" $fstat"stat_terr_out.txt" | tr -d '\r')
#stat tlg
stat_send_tlg_col=$(sed -n "1p" $fstat"stat_send_tlg_col.txt" | tr -d '\r')
stat_send_tlg_col_err=$(sed -n "1p" $fstat"stat_send_tlg_col_err.txt" | tr -d '\r')
stat_send_tlg_col_ok=$(sed -n "1p" $fstat"stat_send_tlg_col_ok.txt" | tr -d '\r')

stat_send_rc_col=$(sed -n "1p" $fstat"stat_send_rc_col.txt" | tr -d '\r')
stat_send_rc_col_err=$(sed -n "1p" $fstat"stat_send_rc_col_err.txt" | tr -d '\r')
stat_send_rc_col_ok=$(sed -n "1p" $fstat"stat_send_rc_col_ok.txt" | tr -d '\r')

stat_send_mm_col=$(sed -n "1p" $fstat"stat_send_mm_col.txt" | tr -d '\r')
stat_send_mm_col_err=$(sed -n "1p" $fstat"stat_send_mm_col_err.txt" | tr -d '\r')
stat_send_mm_col_ok=$(sed -n "1p" $fstat"stat_send_mm_col_ok.txt" | tr -d '\r')

}




check_ps ()
{
logger "check_ps start------------<<<<<<<"

local ps1=""
local ps2=""
local ps3=""
local ps4=""

! [ -f $fhome"pid/trbot_pid.txt" ] && echo "00000" > $fhome"pid/trbot_pid.txt"
! [ -f $fhome"pid/abot3_pid.txt" ] && echo "00000" > $fhome"pid/abot3_pid.txt"
! [ -f $fhome"pid/metrics_pid.txt" ] && echo "00000" > $fhome"pid/metrics_pid.txt"
! [ -f $fhome"pid/sendmail_pid.txt" ] && echo "00000" > $fhome"pid/sendmail_pid.txt"

ps1=$(ps axu|grep trbot.sh| grep $(sed -n 1"p" $fhome"pid/trbot_pid.txt")" ")
ps2=$(ps axu|grep abot3.sh| grep $(sed -n 1"p" $fhome"pid/abot3_pid.txt")" ")
ps3=$(ps axu|grep metrics.sh| grep $(sed -n 1"p" $fhome"pid/metrics_pid.txt")" ")
ps4=$(ps axu|grep sendmail.sh| grep $(sed -n 1"p" $fhome"pid/sendmail_pid.txt")" ")

logger "check_ps trbot ps1="$ps1
logger "check_ps abot3 ps2="$ps2
logger "check_ps metrics ps3="$ps3
logger "check_ps sendmail ps4="$ps4

local date_chps=$(date '+ %Y-%m-%d %H:%M:%S')

if [ -z "$ps1" ] && [ "$opov" == "0" ]; then
logger "check_ps start trbot" 
${fhome}"trbot.sh" &
echo $date_chps" check_ps start trbot.sh" >> $fhome"pid/restart_pid_log.txt"
sleep 2
fi

if [ -z "$ps2" ]; then
logger "check_ps start abot3" 
${fhome}"abot3.sh" &
echo $date_chps" check_ps start abot3.sh" >> $fhome"pid/restart_pid_log.txt"
sleep 2
fi

if [ -z "$ps3" ]; then
logger "check_ps start metrics" 
${fhome}"metrics.sh" &
echo $date_chps" check_ps start metrics.sh" >> $fhome"pid/restart_pid_log.txt"
sleep 2
fi

if [ -z "$ps4" ] && [ "$em" -eq "1" ]; then
logger "check_ps start sendmail" 
${fhome}"sendmail.sh" &
echo $date_chps" check_ps start sendmail.sh" >> $fhome"pid/restart_pid_log.txt"
sleep 2
fi

}


check_ne_port()
{
logger "check_ne_port port start"
netstat -tupln| grep 9100 > ${fhome}check_ne_port.txt
coll_str14=$(grep -c '' $fhome"check_ne_port.txt"| tr -d '\r')
if [ $coll_str14 -eq "0" ]; then
	logger "check_ne_port port=9100 DOWN"
	local date_ne=$(date '+ %Y-%m-%d %H:%M:%S')
	echo $date_ne" check_ne_port start metrics.sh" >> $fhome"pid/restart_pid_log.txt"
	if [ -f $fhome"pid/metrics_pid.txt" ]; then
		cpid2=$(sed -n 1"p" $fhome"pid/metrics_pid.txt" | tr -d '\r')
	else
		cpid2=$(ps axu| grep metrics.sh |head -1|awk '{print $2}')
	fi
	kill -9 $cpid2
	logger "check_ne_port start metrics"
	${fhome}metrics.sh &
else
	logger "check_ne_port port=9100 OK"
fi
}


logger()
{
local date1=$(date '+ %Y-%m-%d %H:%M:%S')
echo $date1" abot_"$bui": "$1

}



zacurlo_mm () {
logger "zacurlo_mm"
oko_mm_err=0

echo "mattermost_url="$mattermost_url" mattermost_chid="$mattermost_chid
echo $text

if ! [ -z "$text" ]; then
	if [ -z "$mattermost_tproxy" ]; then
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text=${code1}${text}
		curl -s -k -m $ssec -X POST -H "Authorization: Bearer ${mattermost_ab}" -H "Content-Type: application/json" -d "{\"channel_id\": \"${mattermost_chid}\", \"message\": \"${text}\"}" "${mattermost_url}/api/v4/posts" 1>$fhome"out_mm.txt" 2>$fhome"out_mm_err.txt"
	else
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text=${code1}${text}
		curl -s -k -m $ssec --proxy $mattermost_tproxy -X POST -H "Authorization: Bearer ${mattermost_ab}" -H "Content-Type: application/json" -d "{\"channel_id\": \"${mattermost_chid}\", \"message\": \"${text}\"}" "${mattermost_url}/api/v4/posts" 1>$fhome"out_mm.txt" 2>$fhome"out_mm_err.txt"
	fi
fi

stat_send_mm_col=$((stat_send_mm_col+1))
[ "$?" -ne "0" ] && stat_send_mm_col=0

if [ "$(cat $fhome"out_mm.txt" | grep "channel_id")" ]; then
	stat_send_mm_col_ok=$((stat_send_mm_col_ok+1))
	[ "$?" -ne "0" ] && stat_send_mm_col_ok=0
	logger "zacurlo_mm send OK"
	cat $fhome"out_mm.txt"
else
	stat_send_mm_col_err=$((stat_send_mm_col_err+1))
	[ "$?" -ne "0" ] && stat_send_mm_col_err=0
	logger "zacurlo_mm send ERROR "$stat_send_mm_col_err
	cat $fhome"out_mm_err.txt"
	oko_mm_err=1
fi
}



zacurlo_rc () {
logger "zacurlo_rc"
oko_rc_err=0
echo "rocketchat_url="$rocketchat_url" rocketchat_channel="$rocketchat_channel
echo $text

if ! [ -z "$text" ]; then
	if [ -z "$rocketchat_tproxy" ]; then
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text=${code1}${text}
		curl -s -k -m $ssec -X POST -H "X-User-Id: ${rocketchat_userid}" -H "X-Auth-Token: ${rocketchat_token}" -H "Content-Type: application/json" -d "{\"channel\": \"${rocketchat_channel}\", \"text\": \"${text}\"}" "${rocketchat_url}/api/v1/chat.postMessage" 1>$fhome"out_rc.txt" 2>$fhome"out_rc_err.txt"
	else
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text=${code1}${text}
		curl -s -k -m $ssec --proxy $rocketchat_tproxy -X POST -H "X-User-Id: ${rocketchat_userid}" -H "X-Auth-Token: ${rocketchat_token}" -H "Content-Type: application/json" -d "{\"channel\": \"${rocketchat_channel}\", \"text\": \"${text}\"}" "${rocketchat_url}/api/v1/chat.postMessage" 1>$fhome"out_rc.txt" 2>$fhome"out_rc_err.txt"
	fi
fi

stat_send_rc_col=$((stat_send_rc_col+1))
[ "$?" -ne "0" ] && stat_send_rc_col=0

if [ "$(cat $fhome"out_rc.txt" | grep "\"success\":true")" ]; then
	stat_send_rc_col_ok=$((stat_send_rc_col_ok+1))
	[ "$?" -ne "0" ] && stat_send_rc_col_ok=0
	logger "zacurlo_rc send OK"
	cat $fhome"out_rc.txt"
else
	oko_rc_err=1
	stat_send_rc_col_err=$((stat_send_rc_col_err+1))
	[ "$?" -ne "0" ] && stat_send_rc_col_err=0
	logger "zacurlo_rc send ERROR "$stat_send_rc_col_err
	cat $fhome"out_rc_err.txt"
fi
}


zacurlo_tg () {
logger "zacurlo_tg"
oko_tg_err=0

IFS=$'\x10'
echo $text

if ! [ -z "$text" ]; then
	if [ -z "$tproxy" ]; then
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text="<b>${code1}</b>"$text
		curl -k -m $ssec -L -X POST https://api.telegram.org/bot$token/sendMessage -d disable_notification=$muter -d chat_id="$chat_id" -d message_thread_id="$message_thread_id" -d 'parse_mode=HTML' --data-urlencode "text="$text 1>$fhome"out2.txt" 2>$fhome"out2_err.txt"
	else
		[ "$Z1" != "0" ] || [ "$Z2" != "0" ] && text="<b>${code1}</b>"$text
		curl -k -m $ssec --proxy $tproxy -L -X POST https://api.telegram.org/bot$token/sendMessage  -d disable_notification=$muter -d message_thread_id="$message_thread_id" -d chat_id="$chat_id" -d 'parse_mode=HTML' --data-urlencode "text="$text 1>$fhome"out2.txt" 2>$fhome"out2_err.txt"
	fi
fi

unset IFS

stat_send_tlg_col=$((stat_send_tlg_col+1))
[ "$?" -ne "0" ] && stat_send_tlg_col=0

	#statistic
	if [ "$(cat $fhome"out2.txt" | grep "\"ok\":true,")" ]; then	
		stat_send_tlg_col_ok=$((stat_send_tlg_col_ok+1))
		[ "$?" -ne "0" ] && stat_send_tlg_col_ok=0
		logger "zacurlo_tg send OK "$stat_send_tlg_col_ok
		cat $fhome"out2.txt"
	else
		stat_send_tlg_col_err=$((stat_send_tlg_col_err+1))
		[ "$?" -ne "0" ] && stat_send_tlg_col_err=0
		logger "zacurlo_tg send ERROR "$stat_send_tlg_col_err
		cat $fhome"out2_err.txt"
		oko_tg_err=1
	fi
}


queue_mm()
{
logger "queue_mm "$str_col_queue_mm
for (( numstr2=1;numstr2<=$str_col_queue_mm;numstr2++)); do
	fq=$(sed -n $numstr2"p" $fhsender"queue_list_mm.txt" | tr -d '\r')
	text=$(sed -n "1p" $fq | tr -d '\r')
	zacurlo_mm;
	[ $oko_mm_err -gt "0" ] && return 3;
	rm -f $fq
done
}


queue_rc()
{
logger "queue_rc "$str_col_queue_rc
for (( numstr=1;numstr<=$str_col_queue_rc;numstr++)); do
	fq=$(sed -n $numstr"p" $fhsender"queue_list_rc.txt" | tr -d '\r')
	text=$(sed -n "1p" $fq | tr -d '\r')
	zacurlo_rc;
	[ $oko_rc_err -gt "0" ] && return 2;
	rm -f $fq
done
}


queue_tg()
{
logger "queue_tg "$str_col_queue_tg
for (( numstr3=1;numstr3<=$str_col_queue_tg;numstr3++)); do
	fq=$(sed -n $numstr3"p" $fhsender"queue_list_tg.txt" | tr -d '\r')
	text=$(sed -n "1p" $fq | tr -d '\r')
	zacurlo_tg;
	[ $oko_tg_err -gt "0" ] && return 1;
	rm -f $fq
done
}


function sender()
{
#logger "sender"
code1=""
oko_tg_err=0
oko_rc_err=0
oko_mm_err=0


#if [ $oko -eq "1" ]; then
	find $dir_queue_tg -maxdepth 1 -type f -name '*.txt' | sort > $fhsender"queue_list_tg.txt"
	str_col_queue_tg=$(grep -c '' $fhsender"queue_list_tg.txt"| tr -d '\r')
	[ $str_col_queue_tg -gt "0" ] && queue_tg;
#fi
#if [ $oko -eq "2" ]; then
	find $dir_queue_rc -maxdepth 1 -type f -name '*.txt' | sort > $fhsender"queue_list_rc.txt"
	str_col_queue_rc=$(grep -c '' $fhsender"queue_list_rc.txt"| tr -d '\r')
	[ $str_col_queue_rc -gt "0" ] && queue_rc;
#fi
#if [ $oko -eq "3" ]; then
	find $dir_queue_mm -maxdepth 1 -type f -name '*.txt' | sort > $fhsender"queue_list_mm.txt"
	str_col_queue_mm=$(grep -c '' $fhsender"queue_list_mm.txt"| tr -d '\r')
	[ $str_col_queue_mm -gt "0" ] && queue_mm;
#fi


find $fhsender1 -maxdepth 1 -type f -name '*.txt' | sort > $sender_list
str_col=$(grep -cv "^---" $sender_list)
#logger "sender str_col="$str_col

if [ "$str_col" -gt "0" ]; then
for (( i=1;i<=$str_col;i++)); do
test=$(sed -n $i"p" $sender_list | tr -d '\r')
logger "sender str_col>0"

#logger "sender test="$test

Z1="0"
Z2="0"
mess_path=$(sed -n "1p" $test | tr -d '\r')			#путь к мессаджу
bic1=$(sed -n "2p" $test | tr -d '\r')				#спец картинок в уведомлениях 0-2
styc1=$(sed -n "3p" $test | tr -d '\r')				#показ спец картинок severity 0-6
url1=$(sed -n "4p" $test | tr -d '\r')				#урл
muter=$(sed -n "5p" $test | tr -d '\r')				#mute


if ! [ -z "$test" ] && ! [ -z "$mess_path" ]; then
	[ "$bicons" == "1" ] && Z1=$bic1
	[ "$sty" == "1" ] && Z2=$styc1
	
	[ "$bic1" == "1" ] && code1="❌"
	[ "$bic1" == "2" ] && code1="✅"
	
	[ "$muter" == "0" ] && muter="false"
	[ "$muter" == "1" ] && muter="true"
	
	str_col_mess_path=$(grep -c '' $mess_path| tr -d '\r')
	logger "sender str_col_mess_path="$str_col_mess_path
	logger "sender mess_path="$mess_path
	logger "sender bic1="$bic1
	logger "sender styc1="$styc1
	logger "sender url1="$url1"<"
	logger "sender muter="$muter

	
	dtu=$(date '+ %s' |sed 's/^[ \t]*//;s/[ \t]*$//' | tr -d '\r')
	if ! [ -z "$rocketchat_url" ]; then
		[ "$str_col_mess_path" -eq "1" ] && directly_rc;
		if [ "$oko_rc_err" -eq "1" ]; then
			echo $text > $dir_queue_rc$dtu".txt"
			logger "sender rc ERROR, to queue"
		fi
	fi
	if ! [ -z "$mattermost_url" ]; then
		[ "$str_col_mess_path" -eq "1" ] && directly_mm;
		if [ "$oko_mm_err" -eq "1" ]; then
			echo $text > $dir_queue_mm$dtu".txt"
			logger "sender mm ERROR, to queue"
		fi
	fi
	if ! [ -z "$token" ]; then
		directly_tlg;
		if [ "$oko_tg_err" -eq "1" ]; then
			echo $text > $dir_queue_tg$dtu".txt"
			logger "sender tg ERROR, to queue"
		fi
	fi
	
	rm -f $test
	rm -f $mess_path
fi

sleep $ssec1
done


#stat tlg
echo $stat_send_tlg_col > $fstat"stat_send_tlg_col.txt"
echo $stat_send_tlg_col_err > $fstat"stat_send_tlg_col_err.txt"
echo $stat_send_tlg_col_ok > $fstat"stat_send_tlg_col_ok.txt"

echo $stat_send_rc_col > $fstat"stat_send_rc_col.txt"
echo $stat_send_rc_col_err > $fstat"stat_send_rc_col_err.txt"
echo $stat_send_rc_col_ok > $fstat"stat_send_rc_col_ok.txt"

echo $stat_send_mm_col > $fstat"stat_send_mm_col.txt"
echo $stat_send_mm_col_err > $fstat"stat_send_mm_col_err.txt"
echo $stat_send_mm_col_ok > $fstat"stat_send_mm_col_ok.txt"
fi

}


#pravka_teg () 
#{
#"<b>" "</b>" " >" все конечные теги дб ОБЯЗАТЕЛЬНо!
#sed 's/ >/B000000000003/g' $mess_path > $fhome"sender_pravkateg_b3.txt"
#sed 's/<b>/B000000000001/g' $fhome"sender_pravkateg_b3.txt" > $fhome"sender_pravkateg_b1.txt"
#sed 's/<\/b>/B000000000002/g' $fhome"sender_pravkateg_b1.txt" > $fhome"sender_pravkateg_b2.txt"
#sed 's/</ /g' $fhome"sender_pravkateg_b2.txt" > $fhome"sender_pravkateg1.txt"
#sed 's/>/ /g' $fhome"sender_pravkateg1.txt" > $fhome"sender_pravkateg2.txt"
#sed 's/B000000000001/<b>/g' $fhome"sender_pravkateg2.txt" > $fhome"sender_pravkateg_b01.txt"
#sed 's/B000000000002/<\/b>/g' $fhome"sender_pravkateg_b01.txt" > $fhome"sender_pravkateg_b02.txt"
#sed 's/B000000000003/ >/g' $fhome"sender_pravkateg_b02.txt" > $fhome"sender_pravkateg_b03.txt"
#cp -f $fhome"sender_pravkateg_b03.txt" $mess_path
#}




directly_mm () {
logger " "
logger "directly_mm sender"
text=""

for (( numstr4=1;numstr4<=$str_col_mess_path;numstr4++)); do
	messfstr=$(sed -n $numstr4"p" $mess_path | tr -d '\r')
		text2=""
	if [ "$(echo $messfstr | grep "href=")" ]; then
		url1=$(echo $messfstr | awk -F"target=" '{print $1}'|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'| sed 's/<a href=/ /g'| sed 's/"/ /g'| sed 's/^[ \t]*//;s/[ \t]*$//')
		[ "$(echo $messfstr | grep "⚪")" ] && sev1=" [⚪](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/⚪//g')
		[ "$(echo $messfstr | grep "🟡")" ] && sev1=" [🟡](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟡//g')
		[ "$(echo $messfstr | grep "🟠")" ] && sev1=" [🟠](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟠//g')
		[ "$(echo $messfstr | grep "🔴")" ] && sev1=" [🔴](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🔴//g')
		[ "$(echo $messfstr | grep "🟤")" ] && sev1=" [🟤](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟤//g')
	else
		[ "$(echo $messfstr | grep "⚪")" ] && sev1="⚪" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/⚪//g')
		[ "$(echo $messfstr | grep "🟡")" ] && sev1="🟡" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟡//g')
		[ "$(echo $messfstr | grep "🟠")" ] && sev1="🟠" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟠//g')
		[ "$(echo $messfstr | grep "🔴")" ] && sev1="🔴" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🔴//g')
		[ "$(echo $messfstr | grep "🟤")" ] && sev1="🟤" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟤//g')
	fi
	text2=$sev1$ale1
	[ -z "$text2" ] && logger "directly_mm text2 is NULL ="$messfstr && text2=$messfstr
	
	[ "$numstr4" -eq "1" ] && text=$text2
	! [ "$numstr4" -eq "1" ] && text=$text"\n"$text2
	#text=$text"\n"$sev1$ale1
	#[ -z "$text" ] && logger "directly_mm sender text is NULL? text=messfstr" && text=$messfstr
	#zacurlo_mm;
done

zacurlo_mm;

}



directly_rc () {
logger " "
logger "directly_rc"
url1=""; sev1=""; ale1="";

for (( numstr5=1;numstr5<=$str_col_mess_path;numstr5++)); do
	messfstr=$(sed -n $numstr5"p" $mess_path | tr -d '\r')
	text2=""
	if [ "$(echo $messfstr | grep "href=")" ]; then
		url1=$(echo $messfstr | awk -F"target=" '{print $1}'|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'| sed 's/<a href=/ /g'| sed 's/"/ /g'| sed 's/^[ \t]*//;s/[ \t]*$//')
		[ "$(echo $messfstr | grep "⚪")" ] && sev1=" [⚪](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/⚪//g')
		[ "$(echo $messfstr | grep "🟡")" ] && sev1=" [🟡](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟡//g')
		[ "$(echo $messfstr | grep "🟠")" ] && sev1=" [🟠](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟠//g')
		[ "$(echo $messfstr | grep "🔴")" ] && sev1=" [🔴](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🔴//g')
		[ "$(echo $messfstr | grep "🟤")" ] && sev1=" [🟤](${url1})" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟤//g')
	else
		[ "$(echo $messfstr | grep "⚪")" ] && sev1="⚪" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/⚪//g')
		[ "$(echo $messfstr | grep "🟡")" ] && sev1="🟡" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟡//g')
		[ "$(echo $messfstr | grep "🟠")" ] && sev1="🟠" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟠//g')
		[ "$(echo $messfstr | grep "🔴")" ] && sev1="🔴" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🔴//g')
		[ "$(echo $messfstr | grep "🟤")" ] && sev1="🟤" && ale1=$(echo $messfstr|sed -e :a -e 's/<[^>]*>//g;/</N;//ba'|sed 's/🟤//g')
	fi
	text2=$sev1$ale1
	[ -z "$text2" ] && logger "directly_rc text2 is NULL ="$messfstr && text2=$messfstr
	
	[ "$numstr5" -eq "1" ] && text=$text2
	! [ "$numstr5" -eq "1" ] && text=$text"\n"$text2
	#text=$sev1$ale1
	#[ -z "$text" ] && logger "directly_rc sender text is NULL? text=messfstr" && text=$messfstr
	#zacurlo_rc;
done

zacurlo_rc;

}


directly_tlg () {
logger " "
logger "directly_tlg sender"
#[ "$(grep -c "<" $mess_path)" -gt "0" ] || [ "$(grep -c ">" $mess_path)" -gt "0" ] && pravka_teg

text=$(cat $mess_path)

echo "token="$token
echo "chat_id="$chat_id


zacurlo_tg;

}


init_to_metrics ()
{
logger "init_to_metrics start"
#stat init
echo 0 > $fstat"prom_api_status0.txt"

echo 0 > $fstat"stat_input_tlg_col_ok.txt"
echo 0 > $fstat"stat_input_tlg_col_err.txt"

echo 0 > $fstat"stat_send_tlg_col.txt";stat_send_tlg_col=0
echo 0 > $fstat"stat_send_tlg_col_err.txt";stat_send_tlg_col_err=0
echo 0 > $fstat"stat_send_tlg_col_ok.txt";stat_send_tlg_col_ok=0

echo 0 > $fstat"stat_send_rc_col.txt";stat_send_rc_col=0
echo 0 > $fstat"stat_send_rc_col_err.txt";stat_send_rc_col_err=0
echo 0 > $fstat"stat_send_rc_col_ok.txt";stat_send_rc_col_ok=0

echo 0 > $fstat"stat_send_mm_col.txt";stat_send_mm_col=0
echo 0 > $fstat"stat_send_mm_col_err.txt";stat_send_mm_col_err=0
echo 0 > $fstat"stat_send_mm_col_ok.txt";stat_send_mm_col_ok=0

echo 0 > $fstat"stat_send_mail_col.txt"
echo 0 > $fstat"stat_send_mail_col_err.txt"
echo 0 > $fstat"stat_send_mail_col_ok.txt"


echo $(sed -n 20"p" $fhome"sett.conf" | tr -d '\r') > $fstat"silent_mode.txt"
echo $(sed -n 3"p" $fhome"sett.conf" | tr -d '\r') > $fstat"alerting_mode.txt"
echo $(sed -n 6"p" $fhome"sett.conf" | tr -d '\r') > $fstat"work_state.txt"
echo $(sed -n 60"p" $fhome"sett.conf" | tr -d '\r') > $fstat"email_send_alert.txt"
echo $(sed -n 62"p" $fhome"sett.conf" | tr -d '\r') > $fstat"email_accept_alert.txt"
echo $(sed -n 43"p" $fhome"sett.conf" | tr -d '\r') > $fstat"hc.txt"
echo $(sed -n 34"p" $fhome"sett.conf" | tr -d '\r') > $fstat"papi.txt"
echo $(sed -n 55"p" $fhome"sett.conf" | tr -d '\r') > $fstat"mutej_mask_on.txt"
echo $(sed -n 40"p" $fhome"sett.conf" | tr -d '\r') > $fstat"start_message.txt"
}






PID=$$
echo $PID > $fPID
logger "abot start "$ver
! [ -f $fhome"sett.conf" ] && logger "Init NO sett.conf! -> exit1" && exit 1

init_to_metrics;

Init2;
check_ps;
sleep 4

kkik2=0

logger "abot go"
while true
do
sleep 1
! [ -z "$token" ] || ! [ -z "$rocketchat_url" ] || ! [ -z "$mattermost_url" ] && sender;
kkik=$(($kkik+1))
kkik2=$(($kkik2+1))

[ "$kkik" -ge "$progons" ] && Init2

if [ "$kkik2" -gt "30" ]; then
	kkik2=0
	check_ps;
	check_ne_port;
fi



done



rm -f $fPID

