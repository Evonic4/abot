#!/bin/bash
export PATH="$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin"


#переменные
fhome=/usr/share/abot2/
fhsendmail=$fhome"sendmail/"
fstat=$fhome"stat/"
fPID=$fhome"pid/sendmail_pid.txt"
send_mail_list=$fhome"send_mail_list.txt"
#stat
stat_send_mail_col=0
stat_send_mail_col_err=0
stat_send_mail_col_ok=0


function Init2() 
{
logger "Init"
em=$(sed -n 60"p" $fhome"sett.conf" | tr -d '\r')
[ "$em" -eq "0" ] && logger "Init em=0 -> exit" && exit 2;

ssec1=$(sed -n 8"p" $fhome"sett.conf" | tr -d '\r')
bui=$(sed -n 9"p" $fhome"sett.conf" | tr -d '\r')
progons=$(sed -n 10"p" $fhome"sett.conf" | tr -d '\r')
SMTP_SERVER=$(sed -n 62"p" $fhome"sett.conf" | tr -d '\r')
USERNAME=$(sed -n 63"p" $fhome"sett.conf"| awk -F"|" '{print $1}' | tr -d '\r')
FROM=$(sed -n 63"p" $fhome"sett.conf"| awk -F"|" '{print $2}' | tr -d '\r')
PASSWORD=$(sed -n 64"p" $fhome"sett.conf" | tr -d '\r')


kkik=0
stat_send_mail_col_err=0
}



logger()
{
local date1=$(date '+ %Y-%m-%d %H:%M:%S')
echo $date1" sendmail_"$bui": "$1

}



function check_mail()
{
#logger "check_mail"

find $fhsendmail -maxdepth 1 -type f -name '*.txt' | sort > $send_mail_list
str_col=$(grep -c '' $send_mail_list)
#logger "check_mail str_col="$str_col

if [ "$str_col" -gt "0" ]; then
for (( i=1;i<=$str_col;i++)); do
	test=$(sed -n $i"p" $send_mail_list | tr -d '\r')
	logger "check_mail str_col="$str_col

	#logger "check_mail test="$test

	MSUBJ=$(sed -n "1p" $test | tr -d '\r')
	MBODY=$(sed -n "2p" $test | tr -d '\r')
	logger "check_mail MSUBJ="$MSUBJ
	#" MBODY="$MBODY
	
	sendmail;

	sleep $ssec1
done

#stat
echo $stat_send_mail_col > $fstat"stat_send_mail_col.txt"
echo $stat_send_mail_col_err > $fstat"stat_send_mail_col_err.txt"
echo $stat_send_mail_col_ok > $fstat"stat_send_mail_col_ok.txt"

fi


}



curlsendmail () {
logger "curlsendmail start"

curl --ssl-reqd \
  --url "$SMTP_SERVER" \
  --user "$USERNAME:$PASSWORD" \
  --mail-from "$FROM" \
  --mail-rcpt "$MADDR" \
  --upload-file - <<EOF
From: $FROM
To: $MADDR
Subject: $MSUBJ
Content-Type: text/html; charset="utf-8"

$MBODY
EOF
}




sendmail () {
logger " "
logger "sendmail start"

to_mail=$(sed -n 61"p" $fhome"sett.conf" | tr -d '\r')

if ! [ "$to_mail" == "" ]; then
	for MADDR in $(echo $to_mail | tr " " "\n")
	do
	logger "sendmail send mail to "$MADDR
#cp -f $fhome"0.sh" $fhsendmail"sendmail.sh"
#	#echo "su monitoring -c 'cd; echo \""$MBODY"\" | mail -s \""$MSUBJ"\" "$MADDR"' -s /bin/bash" >> $fhome"sendmail.sh"
#	echo "cd; echo \""$MBODY"\" | mail -s \""$MSUBJ"\" "$MADDR >> $fhsendmail"sendmail.sh"
#	chmod +rx $fhsendmail"sendmail.sh"
#	$fhsendmail"sendmail.sh"

	curlsendmail;
	
	if [ "$?" -ne "0" ]; then
		stat_send_mail_col_err=$((stat_send_mail_col_err+1))
		logger "sendmail ERROR to "$MADDR" "$stat_send_mail_col_err
	else
		stat_send_mail_col_ok=$((stat_send_mail_col_ok+1))
		logger "sendmail ok to "$MADDR" "$stat_send_mail_col_ok
		rm -f $test
	fi
	
	stat_send_mail_col=$((stat_send_mail_col+1))
	done
else
	logger "sendmail to_mail is NULL"
fi

}






PID=$$
echo $PID > $fPID
logger "sendmail start"
Init2;

while true
do
sleep 1
[ "$stat_send_mail_col_err" -le "100" ] && check_mail;

kkik=$(($kkik+1))
[ "$kkik" -ge "$progons" ] && Init2
done

rm -f $fPID
