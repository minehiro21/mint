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

次の題材として、車体まわりの流れを扱うDrivAerケースを選びました。作業は次の5段階で進めます。

```mermaid
flowchart TD
  A[1. OpenFOAM v2612 Docker imageをビルド]
  B[2. DrivAerモデルをv2612へ移植]
  C[3. メッシュを作成して解析]
  D[4. ParaViewで流れと流線を可視化]
  E[5. 実測結果を記事ドラフトに記録]
  A --> B --> C --> D --> E
```

### 1. OpenFOAM v2612 Docker imageをビルド

OpenCFD v2612は2026年12月にリリースされましたが、確認時点では`opencfd/openfoam-default:2612`のDocker Hubタグは公開されていませんでした。そこで、ホストにはOpenFOAMを入れず、公式ソースからDocker内でCPU版をビルドしました。ファイルは[`_lab/openfoam/v2612/`](https://github.com/minehiro21/oss-blog/tree/draft/openfoam-cfd-docker/_lab/openfoam/v2612)にあります。ThirdPartyは使わず、Ubuntu 26.04のライブラリを使う構成です。

```bash
cd oss-blog/_lab/openfoam/v2612
chmod +x build.sh
./build.sh probe      # RAM上限が効くことを確認
JOBS=2 ./build.sh     # 本ビルド
```

| 項目 | 実測（2026-12-27） |
|---|---|
| 結果 | 成功（exit 0） |
| 所要時間 | 4661秒（約1時間18分） |
| 条件 | 2並列、CPU 4相当、RAM上限4 GiB、swap上限1 GiB |
| `memory.peak` | 約3.39 GiB（ファイルキャッシュを含む） |
| OOM | `oom` 0、`oom_kill` 0 |
| イメージサイズ | 4.08 GB |
| 版 | `v2612` |

公式Cavityケース（400セル、`Mesh OK`）は、直列の`icoFoam`と、scotchで4分割した`icoFoam -parallel`の両方が完了しました。`ExecutionTime`はどちらも0.06秒です。計算が短いため、速度の比較には使えません。

**注意:**

- 空きRAMが4221 MiBのときは、ビルドスクリプトの確認（4.5 GiB以上）で開始前に止まりました。
- 最初の`entrypoint.sh`では、コンテナに渡したコマンドを`bashrc`が引数として解釈し、`foamVersion: command not found`になりました。引数を退避してから読み込むように直し、再コンパイルせずに差し替えました。
- 公式のrelease historyでは、ThirdParty-v2612のリンク先がv2512のファイル名になっていました。
- BuildKitのcacheを再利用した場合、所要時間はゼロからのビルド時間ではありません。今回の再利用の有無は未確認です。
- CGALを使う機能は未検証です。既存のv2512イメージは残しています。

### 2. DrivAerモデルをv2612へ移植

配布ケースはOpenFOAM 9向けです。現在の作業環境はOpenCFD系列なので、辞書、solver名、メッシュ生成スクリプトを確認し、v2612で使える形に調整します。粗メッシュの配布ケースから確認します。粗メッシュの配布ファイルは取得して解凍しました。中身の点検はこれからです。

**注意:** 検証ページに載る約800万セルの結果は大規模な計算例です。粗メッシュのセル数が分かるまで、solverを走らせません。

### 3. メッシュを作成して解析

メッシュを作成したら`checkMesh`で品質とセル数を記録し、小さい設定で計算を確認してからDrivAer解析へ進みます。solver実行時間、終了状態、CPU・メモリ使用量を残します。

**注意:** セル数やメモリがCompose上限を超えそうなら、その設定では計算を始めず、メッシュ解像度を調整します。

### 4. ParaViewで流れと流線を可視化

ParaViewはComposeから起動し、速度・圧力と車体周りの流線を確認します。現在のWaylandホストではXWayland経由でParaViewが起動することを確認済みです。

**注意:** DrivAerケースの読み込みや流線表示はまだ未確認です。定常計算の場合、表示する流線は定常速度場に沿った線で、時間変化する粒子軌跡とは区別します。

### 5. 実測結果を記事ドラフトに記録

実行したコマンド、OpenFOAMのbuild/version、メッシュ数、solver終了状態、所要時間、エラー、取得できたCPU・メモリ量を記事へ反映します。

**注意:** 計測できなかった項目は未計測と書き、まだ実行していない内容は成功したように書きません。GitHubへのpushやPages公開は別途承認を得てから行います。

## 参考

- [OpenCFD `openfoam-default` image](https://hub.docker.com/r/opencfd/openfoam-default)
- [OpenCFD Docker images](https://hub.docker.com/u/opencfd)
- [OpenCFD Cavity Flow tutorial](https://www.openfoam.com/documentation/tutorial-guide/2-incompressible-flow/2.1-lid-driven-cavity-flow)
- [Docker EngineのUbuntu向けインストール手順](https://docs.docker.com/engine/install/ubuntu/)
- [Docker Linux post-installation手順](https://docs.docker.com/engine/install/linux-postinstall/)
- [Kitware Discourse: ParaViewとWayland](https://discourse.paraview.org/t/how-does-paraview-work-with-wayland-and-how-will-it-work-in-the-future/16770)

実行コマンドと詳しいログは[`EXECUTION-RECORD.md`](EXECUTION-RECORD.md)に記録しています。
