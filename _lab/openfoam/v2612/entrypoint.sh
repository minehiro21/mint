#!/bin/bash
# bashrcに引数を解釈させないよう、退避してから読み込む
args=("$@")
set --
source /opt/OpenFOAM/OpenFOAM-v2612/etc/bashrc
exec "${args[@]}"
