# OpenFOAM v2612 ビルドと実行記録

`_lab/openfoam/v2612/` に置く。ホストへのインストールもsudoも不要。

## 手順

    cd _lab/openfoam/v2612
    chmod +x build.sh
    ./build.sh probe    # ubuntu:26.04を取得し、RAM上限が効くかだけ確認
    ./build.sh          # 本ビルド。ログは build-日時.log

ビルド後の確認:

    docker compose -f compose.v2612.yaml run --rm openfoam-v2612 bash -c 'echo $WM_PROJECT_VERSION'
    docker compose -f compose.v2612.yaml run --rm openfoam-v2612 simpleFoam -help

## 止まったとき

- `unknown flag: --resource` や「上限が適用されていない」: そこで中止する。
  Dockerの更新などホストの変更は承認を得てから。
- OOM(`Killed`、`oom_kill` が1以上): `JOBS=2 ./build.sh`。
  コンパイル済みの分はBuildKitのcacheに残る限り再利用される。
- `docker builder prune` はこのcacheも消すので実行しない。

## 注意事項(記事にも残す)

- ThirdPartyは使わずUbuntu 26.04のライブラリを使う構成。
- 公式release historyでは、ThirdParty-v2612のリンク先がv2512のファイル名になっている
  (記載MD5はv2512のものと異なる)。この構成ではダウンロードしない。
- Ubuntu 26.04には `libboost-system-dev` がない。
- CGAL 6.1.1 / Scotch 7.0.11 / Open MPI 5.0.10の構成でビルドとCavity実行を確認。CGALを使う機能は未検証。
- RAM 4GiB、swapを含め5GiB、CPU 4相当に制限。上限はビルドの各stepに適用される。

## 実行記録(2026-12-27、ユーザーのUbuntu 26.04で実測)

| 項目 | 値 |
|---|---|
| ビルド | 成功(exit=0)、4661秒(約1時間18分)、JOBS=2 |
| 制限 | RAM 4GiB、swap 1GiB、CPU 4相当 |
| memory.peak | 3645292544バイト(約3.39GiB、ファイルキャッシュを含む) |
| oom / oom_kill | 0 / 0 |
| イメージ | `openfoam-custom:2612-cpu`、4.08GB(content 965MB)。entrypoint修正前のID `04275cbe089b` |
| 版 | `WM_PROJECT_VERSION=v2612` |
| Cavity | 400 cells、`Mesh OK` |
| 直列 icoFoam | ExecutionTime 0.06s、ClockTime 1s |
| 4並列(scotch) | ExecutionTime 0.06s、reconstructParまで完了 |

- 空きRAMが4221MiBのときは、build.shの確認(4.5GiB以上)で開始前に停止した。
- 途中のcacheを再利用した場合、4661秒はゼロからの所要時間ではない(再利用の有無は未確認)。
- 初版の`entrypoint.sh`は、渡したコマンドを`bashrc`が引数として解釈し
  `foamVersion: command not found`になった。引数を退避する修正をし、再コンパイルせず差し替えた。
- 計算が短いため、直列と並列の速度比較には使えない。

## 次の作業

DrivAer(Wolf Dynamics coarse case)は取得・解凍まで完了。辞書、セル数、v2612への移植は未確認。
