---
layout: default
title: Getting Started with OpenFOAM on Ubuntu using Docker
permalink: /openfoam-cfd-docker-ubuntu.html
date: 2026-12-27
category: 技術記事
card_category: technology
tags:
  - OpenFOAM
  - CFD
  - Ubuntu
  - Docker
description: Ubuntu上にDockerを使ってOpenFOAMの学習環境を構築する記録。Ryzen 5 5625Uと16GB RAMで小規模な流体解析から始める。
---

# Getting Started with OpenFOAM on Ubuntu using Docker

> この記事は、生成AI（AnthropicのClaudeとOpenAIのChatGPT）を活用して執筆しています。実際のコマンド実行結果や検証内容は、筆者自身の環境で確認して追記します。

## 目的

Ubuntu上でCFD（Computational Fluid Dynamics）を学ぶため、OpenFOAMの実行環境をDockerで構築します。

今回は、流体解析の基礎を理解することを優先し、まずは熱伝導や電子機器の熱設計には進まず、流れ場そのものを扱うチュートリアルから始めます。

ホスト環境を汚さないこと、解析ケースをコンテナの外に保存すること、同じ環境を再現できることを重視します。

## 使用環境

| 項目 | 構成 |
|---|---|
| OS | Ubuntu 26.04 |
| CPU | AMD Ryzen 5 5625U（6 cores / 12 threads） |
| Memory | 16 GB dual-channel |
| CFD | OpenFOAM |
| Container | Docker Compose |
| Visualization | ParaView（Ubuntu host） |

最初はコンテナにCPU 4コア、メモリ8GBを割り当てます。これは性能測定に基づく最適値ではなく、ホストOSと可視化ツールのための余裕を残した初期設定です。

## OpenFOAMのDockerイメージ

OpenCFDは、用途に応じて複数のDockerイメージを公開しています。

- `openfoam-run`：実行環境のみ
- `openfoam-dev`：実行環境と開発ツール
- `openfoam-default`：実行環境、開発ツール、チュートリアル

今回は学習用チュートリアルを利用するため、`opencfd/openfoam-default` を選びました。

2026年12月にOpenFOAM v2612が発表されていますが、2026年12月27日にDocker Hubで確認した `openfoam-default` の公開タグは v2512 が最新でした。そのため、今回は v2512 に固定します。タグを固定することで、後日イメージが更新されても同じバージョンを再現できます。

## Docker環境

Docker Composeの設定はリポジトリ内の `_lab/openfoam/compose.yaml` に保存しています。

主な設定は次の通りです。

- OpenFOAMの実行環境をコンテナに隔離
- ホスト側の `cases` ディレクトリをbind mount
- コンテナを終了・削除しても解析ケースは保持
- ホストのユーザーID・グループIDで実行し、生成ファイルの所有者を合わせる
- CPU 4コア、メモリ8GBを初期上限に設定

### リポジトリを取得

```bash
git clone --branch draft/openfoam-cfd-docker \
  https://github.com/minehiro21/oss-blog.git
cd oss-blog/_lab/openfoam
```

### ユーザーIDを設定して起動

```bash
printf 'LOCAL_UID=%s\nLOCAL_GID=%s\n' "$(id -u)" "$(id -g)" > .env
docker compose config --quiet
docker compose pull
docker compose run --rm openfoam bash
```

初回はDocker Hubからイメージを取得します。

### OpenFOAMの確認

コンテナ内で次のコマンドを実行します。

```bash
foamVersion
foamRun -help
printf 'FOAM_TUTORIALS=%s\n' "$FOAM_TUTORIALS"
```

ここでバージョン、コマンド、チュートリアルの配置を確認します。

> **検証状況：準備中**  
> これらのコマンドは構成ファイルに記録した実行手順です。実機での実行結果、エラーの有無、実際に使用したチュートリアルのパスは、Ubuntuホストで確認後に追記します。

## 最初の解析テーマ：Cavity Flow

環境構築後は、Lid-driven cavity flow（上面駆動キャビティ流れ）を題材にする予定です。

四角い空間の上面を一定速度で動かすと、内部に循環流れが生じます。単純な形状ですが、境界条件、速度場、圧力場、メッシュ、収束性など、CFDの基本を学ぶのに適しています。

最初の目標は、公式チュートリアルをそのまま実行し、ParaViewで速度ベクトルと流線を確認することです。その後、Reynolds数やメッシュ数を変えて結果の違いを比較します。

## 参考文献

1. [OpenCFD Docker images](https://hub.docker.com/u/opencfd) — OpenCFDが公開するDockerイメージ一覧
2. [opencfd/openfoam-default](https://hub.docker.com/r/opencfd/openfoam-default) — チュートリアルを含むDockerイメージ
3. [opencfd/openfoam-default tags](https://hub.docker.com/r/opencfd/openfoam-default/tags) — 公開タグと対応アーキテクチャ
4. [OpenFOAM v2612 release](https://www.openfoam.com/news/main-news/openfoam-v2612) — 2026年12月リリース情報
5. [OpenFOAM v2512 release](https://www.openfoam.com/news/main-news/openfoam-v2512) — v2512リリース情報
6. [OpenFOAM installation on Windows using Docker](https://www.openfoam.com/download/openfoam-installation-on-windows-docker) — OpenCFD公式のコンテナ利用案内\n7. [Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) — Docker EngineのUbuntu向け公式手順\n8. [Post-installation steps for Linux](https://docs.docker.com/engine/install/linux-postinstall/) — dockerグループなどの設定

## 次に確認すること

- [ ] UbuntuホストでDocker Composeのバージョンを確認
- [ ] Dockerイメージをpull
- [ ] コンテナ内でOpenFOAMのバージョンを確認
- [ ] チュートリアルの配置を確認
- [ ] Cavity Flowを実行
- [ ] ParaViewで結果を可視化
- [ ] 実行時間とメモリ使用量を記録
