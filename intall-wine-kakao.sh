#!/bin/bash

################################################################################
# Script Name: install_kakaotalk_ubuntu.sh
# Description: Installs KakaoTalk on Ubuntu using WineHQ and Winetricks.
# Author:      [YS NA]
# Date:        2026-03-31
# Usage:       chmod +x install_kakaotalk.sh && ./install_kakaotalk.sh
################################################################################
# 매번 까먹어서 스크립트로 만듬.

# sudo 권한 확인 및 자동 재실행
if [ "$EUID" -ne 0 ]; then
    echo "sudo 권한이 필요합니다. sudo로 다시 실행합니다..."
    exec sudo "$0" "$@"
fi

# 32비트 아키텍처 활성화
dpkg --add-architecture i386

# 키 저장용 디렉토리 생성
mkdir -pm 755 /etc/apt/keyrings

# WineHQ 키 다운로드
wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key

# 저장소 추가 -- Ubuntu 22.04 기준 - 버전이 다르면 아래 설명 참조
wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/$(lsb_release -sc)/winehq-$(lsb_release -sc).sources

apt update
apt install --install-recommends winehq-stable


# winetricks 설치
apt install winetricks

# 필수 라이브러리(gdiplus) 및 한글 폰트(cjkfonts) 설치
# 실행 시 창이 뜨면 'Install'을 눌러 진행하세요.
winetricks gdiplus cjkfonts


# window 버전 다운로드
# 안될경우 직접 다운로드 할 것.
# https://kakaotalk.download.beer/#download
wget https://app-pc.kakaocdn.net/talk/win32/KakaoTalk_Setup.exe -O KakaoTalk_Setup.exe

echo "KakaoTalk_Setup.exe Download complete."
echo "Contiue to installer window."

wine KakaoTalk_Setup.exe

echo "Create KakaoTalk desktop shortcut."
DESKTOP_DIR="/home/$SUDO_USER/Desktop/KakaoTalk.desktop"
if [ ! -d "$DESKTOP_DIR" ]; then
    DESKTOP_DIR="/home/$SUDO_USER/바탕화면/KakaoTalk.desktop"
fi

SHORTCUT_PATH="/home/$SUDO_USER/.local/share/applications/kakaotalk.desktop"


echo "[Desktop Entry]"                                                                                >  $SHORTCUT_PATH
echo "Name=KakaoTalk"                                                                                 >> $SHORTCUT_PATH
echo "Exec=wine \"/home/$SUDO_USER/.wine/drive_c/Program Files (x86)/Kakao/KakaoTalk/KakaoTalk.exe\"" >> $SHORTCUT_PATH
echo "Type=Application"                                                                          >> $SHORTCUT_PATH
echo "Categories=Network;Messenger;"                                                             >> $SHORTCUT_PATH
echo "Icon=wine"                                                                                 >> $SHORTCUT_PATH
echo "Terminal=false"                                                                            >> $SHORTCUT_PATH
echo "StartupNotify=true"                                                                        >> $SHORTCUT_PATH

chown $SUDO_USER:$SUDO_USER $SHORTCUT_PATH
chmod +x $SHORTCUT_PATH

ln -sf "$SHORTCUT_PATH" "$DESKTOP_DIR"

echo "KakaoTalk desktop shortcut created at $DESKTOP_DIR"
echo "# NOTE:"
echo ""
echo "# This launcher requires manual permission to run."
echo ""
echo "# Please right-click the file in the GUI and select "Allow Launching""
echo ""
echo "# (or enable "Execute as a program" in Properties) before using it."
echo ""