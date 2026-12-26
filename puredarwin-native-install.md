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
| 作業用OS | Ubuntu（USBメモリから起動） |
| 起動方式 | UEFI |

## インストール構成

今回の構成では、1本のUSBメモリにVentoy、UbuntuのISOイメージ、PureDarwinのディスクイメージを格納しました。USBメモリからUbuntuを起動し、そのUbuntu上でPureDarwinのイメージをPC本体の内蔵SSDに書き込みます。

```text
+----------------------------------+
| USBメモリ                       |
|                                  |
|  Ventoy                          |
|    +-- Ubuntu ISO                |
|    +-- PureDarwin image (.img)   |
+----------------+-----------------+
                 |
                 | USB Boot
                 v
+----------------------------------+
| Mouse Computer LB-F551XN-S5-A    |
|                                  |
|  Ubuntu Live                     |
|    |                             |
|    +-- ddでイメージを書き込み ---+----+
|                                  |    |
|  内蔵SSD                         |<---+
|    |                             |
|    +-- PureDarwin                |
|          Native Boot             |
+----------------------------------+
```

USBメモリはUbuntuの起動環境とPureDarwinイメージの保存先を兼ねています。PureDarwinのインストール先・起動先はPC本体の内蔵SSDです。

## インストール手順

### 1. USBメモリにVentoyをインストール

USBメモリにVentoyをインストールし、UbuntuのISOイメージとPureDarwinのディスクイメージをコピーします。

### 2. USBメモリからUbuntuを起動

対象PCにUSBメモリを接続し、UEFIのブートメニューからUSBメモリを選択します。Ventoyのメニューが表示されたらUbuntuのISOイメージを選択して起動します。

### 3. PureDarwinのイメージを内蔵SSDに書き込む

Ubuntu上でUSBメモリに保存したPureDarwinのイメージを指定し、`dd` コマンドでPC本体の内蔵SSDに書き込みます。

~~~bash
sudo dd if=/path/to/puredarwin.img of=/dev/sdX bs=4M status=progress conv=fsync
sync
~~~

`if` は入力イメージ、`of` は書き込み先デバイスです。`/path/to/puredarwin.img` はUSBメモリ上のイメージファイルのパス、`/dev/sdX` はPC本体の内蔵SSDを表すデバイス名に置き換えてください。

**`dd` の書き込み先を間違えると、そのデバイスのデータは失われます。実行前に対象を必ず確認してください。**

### 4. PureDarwinを起動

書き込み完了後、PCを再起動します。USBメモリを取り外し、UEFIのブートメニューから内蔵SSDを選択してPureDarwinを起動します。

## 起動結果

LB-F551XN-S5-AでPureDarwinの起動を確認できました。一方で、起動後の操作にはカクつきがあり、安定して使える状態ではありませんでした。

今回は実機で起動できることの確認が目的だったため、動作の遅さや不安定さの原因究明は今後の課題です。

## まとめ

- VentoyをインストールしたUSBメモリにUbuntuとPureDarwinのイメージを格納した
- USBメモリからUbuntuを起動し、`dd` でPureDarwinのイメージを内蔵SSDに書き込んだ
- Mouse Computer LB-F551XN-S5-AでPureDarwinの起動に成功した
- 起動後の動作にはカクつきがあり、不安定だった

仮想マシン上だけでなく、手元の実機でPureDarwinを起動できたことは確認できました。今後、ハードウェアとの相性や動作の安定性についても調べていきたいと思います。

## 参考文献

1. [PureDarwin 2026.12 リリースノート](https://puredarwin.org/handbook/release-notes/2026.12.html)
2. [Running on Real Hardware](https://puredarwin.org/handbook/images/hardware.html)
3. [Image Flavours](https://puredarwin.org/handbook/images/flavours.html)
