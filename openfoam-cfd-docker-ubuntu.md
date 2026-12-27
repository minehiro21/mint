---
layout: default
title: UbuntuでDockerを使ってOpenFOAMの学習環境を作る
permalink: /openfoam-cfd-docker-ubuntu.html
date: 2026-12-27
category: 技術記事
card_category: technology
tags:
  - OpenFOAM
  - CFD
  - Ubuntu
  - Docker
  - ParaView
description: Ubuntu 26.04でDocker Composeを使い、OpenFOAMのCavity Flow解析とParaViewの表示環境を構築した記録。
---

# UbuntuでDockerを使ってOpenFOAMの学習環境を作る

Ubuntu 26.04上にDocker ComposeでOpenFOAMの学習環境を作り、公式のCavity Flowチュートリアルを実行しました。可視化用のParaViewもコンテナで起動します。

OpenFOAMをホストへ直接インストールせず、解析ケースをホスト側に保存する構成です。この記事では、実際に試した手順と、途中でつまずいた点を記録します。

## 使用した環境

| 項目 | 実測・設定 |
|---|---|
| OS | Ubuntu 26.04.1 LTS |
| CPU | AMD Ryzen 5 5625U、6コア/12スレッド |
| メモリ | `free -h`で14 GiB、確認時のavailableは4.7 GiB |
| ルート領域の空き | 448 GiB |
| デスクトップ | Wayland（XWayland経由でParaViewを表示） |
| OpenFOAM | OpenCFD OpenFOAM-2512 |
| ParaView | 6.0.1（Ubuntu 26.04コンテナ内） |

OpenFOAMサービスのCompose上限はCPU 4コア、メモリ8 GBです。これはコンテナの上限であり、実際の使用量ではありません。ParaViewサービスはCPU 2コア、メモリ3 GBを上限にしています。

## Dockerを準備する

Docker EngineがまだないUbuntuでは、Docker公式APTリポジトリを使ってEngine、CLI、Buildx、Compose pluginを導入します。公式手順は[Docker EngineのUbuntu向けインストールガイド](https://docs.docker.com/engine/install/ubuntu/)を参照してください。

Dockerを入れる前に、既存パッケージと利用中のコンテナ・イメージ・ボリュームを確認します。既存環境があれば削除せず、現在の利用状況を調べてから作業します。

```bash
dpkg -l | grep -E 'docker|containerd|runc'
docker ps -a
docker image ls
docker volume ls
```

Dockerグループを使う場合は、所属ユーザーにホスト上でroot相当の操作ができる権限を与えることになります。個人PCで利便性を優先して設定する場合も、この点を理解したうえで追加してください。設定後はログアウトして再ログインします。詳しくは[DockerのLinux post-installation手順](https://docs.docker.com/engine/install/linux-postinstall/)にあります。

```bash
sudo usermod -aG docker "$USER"
```

この作業では、実行環境側からのsudo操作が制限されました。そのためDockerのホストへの導入とユーザー設定は、Ubuntuの端末で行いました。OpenFOAM自体はホストにインストールしていません。

## Composeプロジェクト

リポジトリの`_lab/openfoam/`にCompose設定があります。OpenFOAMにはOpenCFDが公開する`opencfd/openfoam-default`を使いました。`default`イメージには実行環境、開発ツール、チュートリアルが含まれます。

今回は`opencfd/openfoam-default:2512`を指定しました。Docker Hubからのpullは約1.5秒だったと報告されています。

```bash
cd oss-blog/_lab/openfoam
printf 'LOCAL_UID=%s\nLOCAL_GID=%s\n' "$(id -u)" "$(id -g)" > .env
docker compose config --quiet
docker compose pull
docker compose run --rm openfoam bash
```

ケースを`./cases`にbind mountするため、コンテナを終了してもケースと計算結果はホストに残ります。ユーザーIDとグループIDも合わせ、生成ファイルをホスト側から扱いやすくしています。

### OpenFOAMのコマンドを確認

```bash
foamVersion
icoFoam -help
```

`foamVersion`は`OpenFOAM-v2512`を示し、`icoFoam -help`も正常に表示されました。イメージはOpenCFD版です。この版では今回のCavityケースに`icoFoam`を使います。別系統のOpenFOAMで使われる`foamRun`が見つからなくても、この構成では異常ではありません。

最初に`docker compose run ... bash -lc`で試したとき、ログインシェルの初期化が違い`foamVersion`が見つかりませんでした。対話シェルで確認すると関数が定義されていました。コンテナ内の環境設定を読むシェルでコマンドを実行するのがポイントです。

## Cavity Flowを計算する

公式チュートリアルは、OpenFOAMイメージ内の次の場所にあります。

```text
$FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity
```

ケースをホスト側の`cases`へコピーしてから計算します。

```bash
docker compose run --rm openfoam bash -ic '
  cp -a "$FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity" /home/openfoam/workingDir/cavity
  cd /home/openfoam/workingDir/cavity
  blockMesh
  icoFoam | tee log.icoFoam
'
```

`blockMesh`は400セル、882点、1,640面のメッシュを作成しました。`icoFoam`は`Time = 0.5`まで進み、ログ末尾に`End`を出して終了しました。取得できたログに致命的エラーはありません。

| コマンド | 実時間 | user | sys | 結果 |
|---|---:|---:|---:|---|
| `blockMesh` | 0.022秒 | 0.014秒 | 0.008秒 | 400セルを作成 |
| `icoFoam` | 0.085秒 | 0.072秒 | 0.013秒 | 時刻0.5まで計算し`End` |

OpenFOAMのログに記録された`ExecutionTime`は0.06秒でした。これはこの小さなチュートリアルケースでの実測値で、一般的な性能を示すものではありません。ピークメモリ使用量は測定していません。

## ParaViewをComposeで起動する

ParaViewはホストに入れず、Ubuntu 26.04ベースの専用イメージとしてビルドします。ケースディレクトリを`/cases`にマウントし、`cavity.foam`を開く設定です。

```bash
docker compose --profile visualization build paraview
docker compose --profile visualization run --rm paraview
```

最初はWaylandソケットをコンテナへ渡して直接表示しようとしましたが、ParaView 6.0.1のQtはX11用の`xcb`プラグインを選び、ディスプレイへ接続できませんでした。Qtのプラグイン診断でもWaylandプラグインは試されていませんでした。ParaView 6.0以前のLinux版はX11を使うため、WaylandデスクトップではXWayland経由で表示する構成にしました（[Kitware Discourse: ParaView and Wayland](https://discourse.paraview.org/t/how-does-paraview-work-with-wayland-and-how-will-it-work-in-the-future/16770)）。

Composeではホストの`DISPLAY`とXWayland認証ファイルを渡し、`/tmp/.X11-unix`をマウントします。認証ファイルは読み取り専用です。`libxcb-cursor0`もイメージ内に導入しました。ユーザーの再実行でParaViewの起動に成功しました。ホストへのParaViewやOpenFOAMの直接インストールはありません。

## つまずいた点

### `foamVersion`や`icoFoam`が見つからない

`bash -lc`で起動したときはOpenFOAMの初期化が行われず、コマンドが見つからないことがありました。`bash -ic`で初期化済みの対話シェルとして実行すると、`foamVersion`が関数として登録され、`icoFoam`も使えました。

### `foamRun`がない

今回のイメージはOpenCFD版です。Cavity tutorialに含まれる`icoFoam`で確認・実行できました。バージョン系統によってソルバーの呼び出し方が違うため、チュートリアルとイメージの系統を合わせます。

### ParaViewの`xcb`接続エラー

Waylandソケットがコンテナ内に見えても、ParaView 6.0.1がWaylandプラグインを使うとは限りませんでした。Qtの診断ログを確認し、XWaylandのソケットと認証情報を渡す方式に変更して起動できました。

## まとめと次の課題

Docker上でOpenFOAM-2512を起動し、公式Cavity Flowケースを400セルで計算できました。ParaViewもComposeから起動できました。短い実行時間は小規模ケースに限った値であり、メモリ使用量は未計測です。

ParaViewのCompose起動は確認できましたが、Cavityケースの読み込み後の表示や画像保存は未確認です。次の題材にはDrivAerを選び、v2612への移植から進めます。

## 次の作業：v2612とDrivAer

この先は、まずcoarseモデルでメッシュ変換から解析・可視化まで一通り試します。そこで手順やケース設定がうまくいったら、より細かい本番モデルへ進む流れです。coarseモデルでの収束性チェックは、必要に応じて行う任意の確認として扱います。

```mermaid
flowchart TD
  A[1. OpenFOAM v2612 Docker imageをビルド]
  B[2. DrivAer coarseモデルをv2612へ移植]
  C[3. coarseモデルを解析]
  D[4. ParaViewで結果を可視化]
  E[5. 問題がなければ本番モデルへ]
  F[6. 実測結果を記事ドラフトに記録]
  A --> B --> C --> D --> E --> F
```

### 1. OpenFOAM v2612 Docker imageをビルド — 完了

OpenCFD v2612のDocker Hubイメージが見つからなかったため、ホストにはOpenFOAMを入れず、公式ソースからCPU版イメージをビルドしました。Dockerfileやビルド用ファイルは[`_lab/openfoam/v2612/`](https://github.com/minehiro21/oss-blog/tree/draft/openfoam-cfd-docker/_lab/openfoam/v2612)にあります。ThirdPartyは使わず、Ubuntu 26.04のライブラリを使う構成です。

| 項目 | 実測 |
|---|---|
| 結果 | 成功（exit 0） |
| 所要時間 | 4661秒（約1時間18分） |
| 条件 | 2並列、CPU 4相当、RAM上限4 GiB、swap上限1 GiB |
| `memory.peak` | 約3.39 GiB（ファイルキャッシュを含む） |
| OOM | `oom` 0、`oom_kill` 0 |
| イメージサイズ | 4.08 GB |
| 版 | v2612 |

公式Cavityケース（400セル）は、直列とscotchで4分割した並列の両方で完了しました。

### 2. DrivAer coarseモデルをv2612へ移植 — メッシュ変換完了

OpenFOAM 9向けのDrivAer coarseケースをOpenCFD v2612で使うケースへ移植し、Fluentメッシュを変換しました。変換後は**669,416セル**です。境界パッチも確認できました。

`checkMesh`では最大非直交性80.48度、平均6.40度、最大スキューネス4.316を報告し、**高スキュー面が1つ**検出されました。メッシュチェックは1項目不合格です。計算自体は後述の10反復を完了しましたが、このメッシュ品質上の警告は結果を見る際の注意点として残します。

### 3. coarseモデルを解析 — 10反復の動作確認完了

まず10反復だけ実行し、前処理からsimpleFoamまで動くことを確認しました。

| 項目 | 実測 |
|---|---:|
| simpleFoam wall time | 23秒 |
| OpenFOAM ExecutionTime | 22.32秒 |
| `memory.peak` | 1,830,830,080 bytes（約1.71 GiB） |
| 10反復時点のCd | 約0.397 |
| 終了 | ログ末尾に`End`。Fatal errorや発散の記録なし |

この10反復はスモークテストです。Cdなどの係数は途中経過であり、収束値や実験値との比較には使いません。

**任意の追加確認:** coarseモデルで解析を深める場合は、100反復などで残差とCd・Clの推移を確認できます。係数がまだ動いていれば反復を増やすか、設定を見直します。この記事の基本フローでは必須にせず、収束性の評価は発展的な確認として扱います。

### 4. ParaViewで結果を可視化 — これから

ParaViewはComposeから起動し、coarseモデルの速度・圧力場や車体周りの流線を表示します。ParaView自体のWaylandホストからの起動は確認済みですが、DrivAerケースを読み込んだ可視化はまだ行っていません。

### 5. 問題がなければ本番モデルへ — これから

coarseモデルでケース設定、解析、可視化の流れが成立したら、本番モデルへ進むか判断します。本番モデルではセル数やメモリ使用量が増える可能性があるため、規模を確認してから計算条件を決めます。

### 6. 実測結果を記事ドラフトに記録

実行したコマンド、メッシュ数、終了状態、所要時間、エラー、計測できたCPU・メモリ量を記録します。未計測の項目や未実施の手順は、その状態が分かるように書きます。

