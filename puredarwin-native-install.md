---
layout: default
title: PureDarwinを実機にインストールする
permalink: /puredarwin-native-install.html
date: 2026-12-26
category: Open Source
description: Mouse ComputerのノートPC（LB-F551XN-S5-A）にPureDarwinをインストールし、実機で起動した記録。
published: false
---

# PureDarwinを実機にインストールする

PureDarwinを仮想マシンではなく、実際のPCにインストールして起動してみました。使用したのはMouse Computer製のノートPC「LB-F551XN-S5-A」です。

起動には成功しましたが、実際の操作ではカクつきがあり、動作は不安定でした。

## 検証環境

| 項目 | 内容 |
| --- | --- |
| メーカー / 機種 | Mouse Computer LB-F551XN-S5-A |
| CPU | Intel Core i5-6200U |
| GPU | Intel HD Graphics 520 |
| メモリ | 16GB |
| 作業用OS | Ubuntu |
| 起動方式 | UEFI |

## インストール手順

今回のポイントは、Ventoyを使ってUbuntuを起動し、そのUbuntu上からPureDarwinのディスクイメージを書き込んだことです。

### 1. VentoyからUbuntuを起動

USBメモリにVentoyをセットアップし、UbuntuのISOイメージを配置しました。そのUSBメモリからPCを起動して、Ubuntuの作業環境を用意します。

### 2. PureDarwinのイメージを書き込む

Ubuntu上でPureDarwinのディスクイメージを用意し、\`dd\` コマンドでインストール先のディスクに書き込みます。

\`\`\`bash
sudo dd if=puredarwin.img of=/dev/sdX bs=4M status=progress conv=fsync
sync
\`\`\`

\`/dev/sdX\` は書き込み先ディスクのデバイス名に置き換えてください。**指定したディスクの内容はすべて上書きされます。** デバイス名を間違えると、別のディスクのデータを失います。

圧縮されたイメージ（\`.zst\`）を使う場合は、書き込み前に展開します。

\`\`\`bash
unzstd puredarwin.img.zst -o puredarwin.img
\`\`\`

### 3. PureDarwinを起動

書き込み後、PCを再起動してUEFIのブートメニューからインストール先のディスクを選択します。

## 起動結果

LB-F551XN-S5-AでPureDarwinの起動を確認できました。一方で、起動後の操作にはカクつきがあり、安定して使える状態ではありませんでした。

今回は「実機で起動できること」の確認が目的だったため、動作の遅さや不安定さの原因究明は今後の課題です。

## まとめ

- VentoyからUbuntuを起動し、Ubuntu上でPureDarwinのイメージを書き込んだ
- Mouse Computer LB-F551XN-S5-AでPureDarwinの起動に成功した
- 起動後の動作にはカクつきがあり、不安定だった

仮想マシン上だけでなく、手元の実機でPureDarwinを起動できたことは確認できました。今後、ハードウェアとの相性や動作の安定性についても調べていきたいと思います。

## 参考文献

1. [PureDarwin 2026.12 リリースノート](https://puredarwin.org/handbook/release-notes/2026.12.html)
2. [Running on Real Hardware](https://puredarwin.org/handbook/images/hardware.html)
3. [Image Flavours](https://puredarwin.org/handbook/images/flavours.html)
