#!/bin/bash
user_id=$(id -u)

log_dir="/var/log/shell-logs"
log_file="${log_dir}/${0}.log"

if [ ${user_id} -ne 0 ]; then
    echo "please make this user as psudo user"
    exit 1
fi
mkdir -p ${log_dir}

validate(){
    if [ $1 -ne 0 ]; then
    echo "$timestamp ERROR=======$2 is failed" | tee -a $log_file
    exit 1
else 
    echo "$(timestamp) INFO========$2 is succesfull" | tee -a $log_file
fi
}

timestamp(){
date +"%d %b %Y"
}
echo "$(timestamp) INFO=====before installing the rabbitmq"

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo

dnf install erlang rabbitmq-server -y &>> $log_file
validate $? "rabbitmq installation"

systemctl enable mysqld &>> $log_file
systemctl start mysqld &>> $log_file
validate $? "starting and enabling mysql"

systemctl enable rabbitmq-server | tee -a $log_file
validate $? "enabling rabbitmq"
systemctl start rabbitmq-server | tee -a $log_file
validate $? "starting rabbitmq"

echo "$(timestamp) INFO=====after installing the rabbitmq"