#!/bin/bash
mkdir -p /home/panxuqian/bin/net_check/
logs="/home/panxuqian/bin/net_check/net_check.log"
touch $logs
while [ 1 -eq 1 ];
do
read -p '请输入ip地址:' ip
read -p '请输入端口号:' port
if [[ $ip =~ ^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$ ]];then
	if [[ $port =~ ^[0-9]+$ ]] && [ "$port" -ge 1 ] && [ "$port" -le 65535 ]; then
       		echo "$ip $port"
		break
	else
                        echo "端口号为整数形式请重新输入"
	fi
else
	echo "$ip地址格式输入错误，请重新输入"
fi
done
check_ping()
{	
	ping -c 1 -w 1 "$ip" > /dev/null 2>&1
	if [ $? -ne 0 ];then
		echo '无法ping通目标ip'
		echo " $(date +'%Y-%m-%d %H:%M:%S') ${ip} --无法ping通目标ip" >> $logs
		exit 1
	else
		echo '成功访问目标ip'
		echo " $(date +'%Y-%m-%d %H:%M:%S') ${ip} --成功访问目标ip" >> $logs
		port_nc
	fi	


}
port_nc()
{
			for i in {1..3};do
			nc -zv -w 2 "$ip" "$port" > /dev/null 2>&1
			if [ $? -ne 0 ];then
				echo "$ip---端口$port被关闭或防火墙拦截"
				echo " $(date +'%Y-%m-%d %H:%M:%S') ${ip} ${port}--被关闭或防火墙拦截" >> $logs
				echo "正在重试连接第${i}次"
				if [ $i -eq 3 ];then
					echo "已重连${i}次，放弃连接"
					exit 1
				else
					sleep 2
				fi
			else
				echo "$ip---端口$port为开放状态可以访问"
				echo " $(date +'%Y-%m-%d %H:%M:%S') ${ip} ${port}--连接成功" >> $logs
				break
			fi
			done

}
check_ping



