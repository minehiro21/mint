---
layout: default
title: PureDarwinを実機にインストールする
permalink: /puredarwin-native-install.html
date: 2026-12-26
category: Open Source
description: Mouse ComputerのノートPC（LB-F551XN-S5-A）でPureDarwinを起動した記録。起動はできたものの、動作はカクついて不安定でした。
published: false
---

# PureDarwinを実機にインストールする

> この記事は、生成AI（AnthropicのClaude）を使用して下書きを作成しています。
> 【TODO】は筆者が実機の結果を記入する箇所です。手順は公式ドキュメント（2026年12月26日時点）にもとづきます。

Mouse ComputerのノートPC「LB-F551XN-S5-A」で試したところ、**起動はできましたが、動作はカクついて不安定でした。**

## PureDarwinとは

PureDarwinは、Appleが公開しているDarwin（XNUカーネルとユーザーランド）をもとに、起動して使えるOSを作るコミュニティプロジェクトです。2026年12月に公開された2026.12はDarwin 25.5ベースで、約8年ぶりのリリースです。macOSそのものではありません。

## 試した理由

【TODO】

## 検証環境

| 項目 | 内容 |
| --- | --- |
| マシン | Mouse Computer LB-F551XN-S5-A |
| CPU | Intel Core i5-6200U（第6世代 Skylake、2コア4スレッド）【TODO：実機で確認】 |
| GPU | Intel HD Graphics 520（CPU内蔵）【TODO：実機で確認】 |
| メモリ | 16GB |
| ストレージ / USBメモリ | 【TODO】 |
| ファームウェア | 【TODO：UEFI / BIOS、Secure Bootの状態】 |
| 使用イメージ | 【TODO：ファイル名】 |
| 作業用OS | 【TODO】 |

## 1. イメージを選ぶ

専用のインストーラーはありません。インストール済みのディスクイメージを、USBメモリやディスクに書き込みます。

| 環境 | イメージ |
| --- | --- |
| AMD、Intel、古めのNVIDIA GPU | wayland |
| Maxwell / Pascal世代のNVIDIA GPU | nvidia-580（先にKnown Issuesを確認） |
| UEFIがない、または32bit UEFIの古いPC | full |
| まず起動するかだけを確認 | minimal |

Secure Bootを有効にしたまま使う場合は sb イメージを選び、初回に証明書を登録します。

## 2. ダウンロードと検証

GitHubのv2026.12リリースページから、イメージと `SHA256SUMS`（署名付き）を取得します。以下はLinuxでの例です。

```bash
sha256sum -c SHA256SUMS --ignore-missing
unzstd puredarwin-wayland-*-x86_64.img.zst -o puredarwin.img
```

## 3. 書き込む

**書き込み先のディスクは全て上書きされます。** `lsblk` でデバイス名を必ず2回確認してください。`/dev/sdX` は実際のデバイス名に置き換えます。

```bash
lsblk
sudo dd if=puredarwin.img of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

## 4. ファームウェアを設定する

- UEFIで起動する（fullイメージはBIOSでも起動可能）
- Secure Bootを無効にする（sbイメージなら有効のまま）
- SATAはAHCIモードにする（RAIDとIntel RSTは非対応）

## 5. 起動結果

LB-F551XN-S5-Aで起動できました。ただし、動作はカクついて不安定でした。

【TODO：起動画面の写真、どの操作でカクついたか、不安定の具体的な症状（フリーズ、再起動、panicなど）】

## カクつきの切り分け（未検証）

原因は特定できていません。公式ドキュメントでは、Intel GPUは第9世代（Gen9）で動作するとされています。HD Graphics 520はこの世代にあたりますが、この機種での動作を保証するものではありません。次の順に確認する予定です。

1. `/var/log/dmesg-boot.0.txt` で、i915ドライバーのエラーを確認する
2. 起動引数に `pdi915=0` を指定してi915を無効にし、動作を比べる
3. USBメモリから起動した場合は、別のUSBポートや高速なドライブで比べる

起動引数は、EFIパーティションの `EFI/BOOT/boot-args.txt` に1行で記述します。

## 動作確認の結果

| 機能 | 結果 |
| --- | --- |
| 起動 | できた |
| 動作の安定性 | カクつきがあり不安定 |
| キーボード / タッチパッド | 【TODO】 |
| 有線LAN / Wi-Fi | 【TODO】 |
| サウンド | 【TODO】 |
| シャットダウン | 【TODO】 |

## つまずいた点と感想

【TODO】

## 参考文献

1. [PureDarwin 2026.12 リリースノート](https://puredarwin.org/handbook/release-notes/2026.12.html)
2. [Running on Real Hardware](https://puredarwin.org/handbook/images/hardware.html)
3. [Secure Boot](https://puredarwin.org/handbook/images/secure-boot.html)
4. [Image Flavours](https://puredarwin.org/handbook/images/flavours.html)
