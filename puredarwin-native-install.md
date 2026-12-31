---
layout: default
title: PureDarwinを実機にインストールする
permalink: /puredarwin-native-install.html
date: 2026-12-26
sort_date: 2026-12-26
category: 技術記事
card_category: technology
tags:
  - PureDarwin
  - Darwin
  - Native Install
description: Mouse ComputerのノートPC（LB-F551XN-S5-A）にPureDarwinをインストールし、実機で起動した記録。
published: true
---

# PureDarwinを実機にインストールする

> この記事は、生成AI（AnthropicのClaudeとOpenAIのChatGPT）を使用して書いています。内容は筆者自身の体験と考えにもとづいています。

PureDarwinを仮想マシンではなく、実際のPCにインストールして起動してみました。使用したのはMouse Computer製のノートPC「LB-F551XN-S5-A」です。

起動には成功しましたが、実際の操作ではカクつきがあり、動作は不安定でした。

## PureDarwinとは

PureDarwinは、Appleが公開しているDarwinをもとに、起動して使えるOSを作るコミュニティプロジェクトです。DarwinはmacOSの土台となる部分で、XNUカーネルと基本的なユーザーランドで構成されます。PureDarwinはmacOSそのものではありません。

### XNUとLinuxのカーネル構成

XNUは「Machマイクロカーネルを使っている」と紹介されることがありますが、純粋なマイクロカーネル構成ではありません。MachにBSD層とI/O Kit（ドライバーの枠組み）を組み合わせ、すべてをカーネル空間で動かす**ハイブリッドカーネル**です。

![LinuxとXNUのカーネル構成の比較図]({{ '/assets/images/puredarwin/xnu-linux-kernel.svg' | relative_url }})

| 比較項目 | Linux | XNU |
| --- | --- | --- |
| 方式 | モノリシック | ハイブリッド |
| 構成 | 各機能を1つのカーネルに統合 | Mach、BSD層、I/O Kitの組み合わせ |
| ドライバー | 主にカーネル空間（モジュールで追加可能） | 主にカーネル空間（I/O Kit） |

本来のマイクロカーネルは、カーネルに残す機能をスケジューリングやプロセス間通信などに絞り、ドライバーやファイルシステムをユーザー空間で動かします。XNUはMachの仕組みを受け継ぎつつ、性能などのためにBSD層も同じカーネル空間に置いています。

### カーネル方式の長所と短所

| 方式（例） | 長所 | 短所 |
| --- | --- | --- |
| モノリシック（Linux） | 機能間の呼び出しが速い。対応ドライバーを組み込みやすい | ドライバーの不具合がシステム全体の停止につながりやすい。コードが大規模になりやすい |
| マイクロカーネル（MINIX 3、seL4） | 障害を分離しやすい。カーネルが小さく、検証しやすい | プロセス間通信のコストがかかる。サービス間の設計が複雑になる |
| ハイブリッド（XNU） | MachのIPCとBSDのPOSIX機能を併用できる。主要機能を同じ空間で呼び出せる | 構造が複雑。カーネル空間の不具合は全体に影響する |

表は設計上の一般的な傾向です。実際の性能や安定性は実装やドライバーに左右され、今回のカクつきの原因がカーネル方式にあるとは確認していません。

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

![PureDarwinのネイティブインストール構成図]({{ '/assets/images/puredarwin/puredarwin-native-install.svg' | relative_url }})

### データの流れ

システム構成に加えて、起動から書き込み、再起動までのデータの流れを示します。

![PureDarwinインストール時のデータの流れ]({{ '/assets/images/puredarwin/puredarwin-data-flow.svg' | relative_url }})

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

LB-F551XN-S5-AでPureDarwinの起動を確認できました。以下は、実機でPureDarwinを起動した際のスクリーンショットです。

![実機で起動したPureDarwinのスクリーンショット]({{ '/assets/images/puredarwin/pd_scr.png' | relative_url }})

一方で、起動後の操作にはカクつきがあり、安定して使える状態ではありませんでした。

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
4. [XNU ソースコード（Apple OSS Distributions）](https://github.com/apple-oss-distributions/xnu)
