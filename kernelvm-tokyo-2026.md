---
layout: default
title: Kernel/VM探検隊@東京 No.19 参加記
permalink: /kernelvm-tokyo-2026.html
date: 2026-12-28
sort_date: 2026-08-22
category: 体験記
card_category: experience
tags:
  - KernelVM Tokyo
  - Linux Kernel
  - Community
role: Participant
event_date: 2026-08-22
description: Kernel/VM探検隊@東京 No.19に参加し、印象に残った発表や質疑応答、感じたことをまとめた参加記。
---

# Kernel/VM探検隊@東京 No.19 参加記

> この記事は、生成AI（AnthropicのClaudeとOpenAIのChatGPT）を使用して書いています。内容は筆者自身の体験と考えにもとづいています。

- 開催日：2026年8月22日
- 会場：東京・飯田橋
- [イベント全体のYouTubeアーカイブ](https://www.youtube.com/live/_p2Q7SDGGLE)

Kernel/VM探検隊@東京に参加し、印象に残った発表や質疑応答、感じたことをまとめた参加記です。

<p style="text-align: center;"><img src="{{ '/assets/images/kernelvm2026/iidabashi.jpg' | relative_url }}" alt="当日の飯田橋の様子" style="width: 30%; height: auto;"></p>

## 1. 参加のきっかけ

KubeConが楽しかったので、興味があるカンファレンスに、どれでも1つ参加してみたいと思っていました。このイベントはconnpassというサイトで知りました。

## 2. 参加目的

KubeConは有料のカンファレンスでしたが、今回は無料でした。国内のコミュニティがどんな感じなのかを知る機会にもなると思いました。

自分が興味を持っている低レイヤー、OS/Kernel周りには、どんな開発者がいて、どんなことを考えているのか。どんなPCを使い、どんな暮らし方をしているのかも知りたいと思っていました。

## 3. 参加前の準備

一般の参加者として参加しました。持っていったのはスマホだけです。発表を聞きながら、わからないことはChatGPTやClaudeに質問して、理解を深めました。

## 4. 当日の内容

### 関数電卓でTransformerを動かす

**stepney141（みゅずさん）「関数電卓プログラミングの世界: Transformer On Calc」**

Texas InstrumentsのTI-Nspire CX II CAS上でTransformerを動かす取り組みです。限られた計算資源の中で実装する工夫が面白かったです。

関数電卓という身近な機器を、通常とは違う方向に活用している点も印象的でした。

- [YouTube（2:28:40から）](https://www.youtube.com/live/Bfgra2hZnK0?t=8920)
- [発表スライド](https://docswell.com/s/stepney141/5GN6DJ-kernel-vm-tokyo-19)

### コンパイラの定数整数除算を改善する

**光成滋生さん（herumi）「30年振りにコンパイラの定数整数除算を改善した」**

定数による整数除算を、コンパイラがどのように最適化するかについての発表です。

今回の改善はLLVMに取り込まれたものです。Rustそのものに直接実装されたわけではありませんが、RustはLLVMをバックエンドとして利用しているため、その恩恵を受けられます。

- [YouTube（30:22から）](https://www.youtube.com/watch?v=_p2Q7SDGGLE&t=1822s)
- [発表スライド](https://speakerdeck.com/herumi/improved-constant-integer-division-in-compilers-after-30-years)

### シンクライアント端末にPoEモジュールを自作する

**Takuto Nagamiさん「型落ちシンクライアント端末のPoEモジュールを自作した話」**

型落ちのシンクライアント端末向けに、PoEモジュールを自作したという発表です。ハードウェアとソフトウェアの両方にまたがる自作の工夫が印象的でした。

Nagamiさんとは、KubeConでもお会いしていました。

- [YouTube（1:49:51から）](https://www.youtube.com/live/Bfgra2hZnK0?t=6591)
- [発表スライド](https://speakerdeck.com/logica0419/thin-client-poe-module)

## 5. 質疑応答での具体的な議論

今回、発表と同じくらい印象に残ったのが質疑応答です。

例えば、参加者からは「動いてるならeBPFでフックして〜」という具体的な提案が出ていました。

実際に調査やデバッグをするときに使えるアプローチが、議論の中で自然に出てきます。こうしたやり取りがとても有意義でした。

## 6. おわりに

今回の参加で、現実社会の厳しさも知りました。社会人として見ると、仕事の技術は、給料がもらえるからこそ成り立っているという印象があります。

でも、この場には、給料がもらえなくても、また学生の方でも、ここまでの技術を完成させて、オープンに議論している人たちがいました。

逆に、技術コミュニティとはこういうことなんだな、と感じました。

帰りには、夏の大雨に見舞われました。

## 参考文献

- [イベント全体のYouTubeアーカイブ](https://www.youtube.com/live/_p2Q7SDGGLE)
- Transformer On Calc：[YouTube](https://www.youtube.com/live/Bfgra2hZnK0?t=8920)／[スライド](https://docswell.com/s/stepney141/5GN6DJ-kernel-vm-tokyo-19)
- 定数整数除算の改善：[YouTube](https://www.youtube.com/watch?v=_p2Q7SDGGLE&t=1822s)／[スライド](https://speakerdeck.com/herumi/improved-constant-integer-division-in-compilers-after-30-years)
- PoEモジュールの自作：[YouTube](https://www.youtube.com/live/Bfgra2hZnK0?t=6591)／[スライド](https://speakerdeck.com/logica0419/thin-client-poe-module)
