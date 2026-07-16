#!/bin/bash
# 1. 패키지 리스트 업데이트 및 비대화형 설치
# 데비안 계열인 우분투에서 모든 사용자 선택을 기본값으로 정의하여 사용자 입력을 요구하지 않도록 합니다.
export DEBIAN_FRONTEND=noninteractive
# apt 패키지 리스트 업데이트
apt update -y
# iptables-persistent 설치 (규칙 저장을 위해 필수)
apt install -y iptables-persistent mariadb-client curl

# 2. IP 포워딩 활성화
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
# 위 수정된 커널 파라미터(/etc/sysctl.conf)를 즉시 적용
sysctl -p

# 3. iptables NAT 규칙 설정
# 인터페이스 이름이 ens5인지 반드시 확인하세요.
iptables -t nat -A POSTROUTING -o ens5 -j MASQUERADE
# -i(ens5)에서 들어오는 패킷을 -o(ens5)로 전달하도록 허용
iptables -A FORWARD -i ens5 -o ens5 -j ACCEPT

# 4. 규칙 영구 저장
# 현재 메모리에 적용된 iptables 규칙을 파일로 저장하여 재부팅 시 자동 로드
netfilter-persistent save
# 서비스가 부팅 시 자동으로 시작되도록 설정
systemctl enable netfilter-persistent