---
layout: default
title: PureDarwinを実機にインストールする
permalink: /puredarwin-native-install.html
date: 2026-12-26
category: Open Source
description: PureDarwin 2026.12のディスクイメージを書き込み、仮想マシンではなく実機で起動するまでの記録。
published: false
---

# PureDarwinを実機にインストールする

> この記事は、生成AI（AnthropicのClaude）を使用して下書きを作成しています。
> 【TODO】は筆者が実機の結果を記入する箇所です。手順は公式ドキュメント（2026年12月26日時点）にもとづきます。

## PureDarwinとは

PureDarwinは、Appleが公開しているDarwin（XNUカーネルとユーザーランド）をもとに、起動して使えるOSを作るコミュニティプロジェクトです。2026年12月に公開された2026.12はDarwin 25.5ベースで、約8年ぶりのリリースです。macOSそのものではありません。

## 試した理由

【TODO】

## 検証環境

| 項目 | 内容 |
| --- | --- |
| マシン | 【TODO】 |
| CPU | 【TODO】 |
| GPU | 【TODO】 |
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

## 5. 起動する

起動時は詳細ログが表示されます。ローダー、カーネルとACPI、各CPU、デバイス、ルートディスク、launchdの順に進み、デスクトップ版はArgonデスクトップが表示されます。minimalは `#` プロンプトで止まります。

【TODO：起動画面の写真と、実際にどこまで進んだか】

## 起動しないとき

| 画面の状態 | 考えられる原因と対処 |
| --- | --- |
| ローダーの `MCFG` の行で止まる | 未対応CPUの可能性。CPU型番を添えて報告する |
| `watching for ext4 boot volume` で止まる | ルートディスク未検出。別のUSBポート、またはAHCIモードを試す |
| 画面が黒や灰色になる | GPUドライバー。`pdamdgpu=0`、`pdi915=0`、`pdnouveau=0` のうち該当するものを指定する |
| `panic(` が表示される | カーネルパニック。画面全体を撮影する |

起動引数は、EFIパーティションの `EFI/BOOT/boot-args.txt` に1行で記述します。

## 動作確認の結果

| 機能 | 結果 |
| --- | --- |
| 画面表示 / GPU | 【TODO】 |
| キーボード / タッチパッド | 【TODO】 |
| 有線LAN / Wi-Fi | 【TODO】 |
| サウンド | 【TODO】 |
| シャットダウン | 【TODO】 |

`uname -a` の出力：

```text
【TODO】
```

## つまずいた点と感想

【TODO】

## 参考文献

1. [PureDarwin 2026.12 リリースノート](https://puredarwin.org/handbook/release-notes/2026.12.html)
2. [Running on Real Hardware](https://puredarwin.org/handbook/images/hardware.html)
3. [Secure Boot](https://puredarwin.org/handbook/images/secure-boot.html)
4. [Image Flavours](https://puredarwin.org/handbook/images/flavours.html)
