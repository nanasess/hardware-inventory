# Gaming PC

| 項目 | 値 |
|------|-----|
| 用途 | ゲーム、開発 |
| ケース | Fractal Design Define 7 Compact |
| 初回構築 | 2021-02 |

---

## CPU

| 項目 | 値 |
|------|-----|
| モデル | AMD Ryzen 9 5950X |
| ソケット | AM4 |
| コア/スレッド | 16/32 |
| 購入日 | 2022-12-24 |
| 購入店 | {{ op://home-inventory/gaming-pc-cpu/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-cpu/price }} |

---

## マザーボード

| 項目 | 値 |
|------|-----|
| モデル | MSI MEG B550 UNIFY |
| チップセット | B550 |
| 購入日 | 2022-12-22 |
| 購入店 | {{ op://home-inventory/gaming-pc-motherboard/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-motherboard/price }} |

---

## メモリ

| # | モデル | 容量 | 規格 | 購入日 | 購入店 | 価格 |
|---|--------|------|------|--------|--------|------|
| 1 | CFD W4U3200CM-16GR | 16GB x 2 | DDR4-3200 | 2021-02-04 | {{ op://home-inventory/gaming-pc-memory/shop }} | ¥{{ op://home-inventory/gaming-pc-memory/price }} |
| 2 | CFD W4U3200CM-16GR | 16GB x 2 | DDR4-3200 | 2022-04-22 | {{ op://home-inventory/gaming-pc-memory-2022/shop }} | ¥{{ op://home-inventory/gaming-pc-memory-2022/price }} |

合計: 64GB (16GB x 4)

---

## GPU

| 項目 | 値 |
|------|-----|
| モデル | NVIDIA GeForce RTX 3090 |
| VRAM | 24GB |
| 購入日 | 2021-01-30 |
| 購入店 | {{ op://home-inventory/gaming-pc-gpu/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-gpu/price }} |

### 水冷ブロック

| パーツ | 型番 | 購入日 | 購入店 | 価格 |
|--------|------|--------|--------|------|
| GPUブロック | EK-Quantum Vector RE RTX 3080/3090 - Full Nickel | 2022-01-08 | {{ op://home-inventory/gaming-pc-gpu-block/shop }} | ¥{{ op://home-inventory/gaming-pc-gpu-block/price }} |
| アクティブバックプレート | EK-Quantum Vector RE RTX 3080/3090 Active Backplate - Acetal | 2022-01-08 | {{ op://home-inventory/gaming-pc-gpu-backplate/shop }} | ¥{{ op://home-inventory/gaming-pc-gpu-backplate/price }} |

---

## ストレージ

| # | モデル | 容量 | 用途 | 購入日 | 購入店 | 価格 |
|---|--------|------|------|--------|--------|------|
| 1 | CFD CSSD-M2M1TPG4VNZ | 1TB | システム | 2021-02-04 | {{ op://home-inventory/gaming-pc-ssd1/shop }} | ¥{{ op://home-inventory/gaming-pc-ssd1/price }} |
| 2 | Seagate FireCuda 530 | 2TB | ゲーム | 2024-06-02 | {{ op://home-inventory/gaming-pc-ssd2/shop }} | ¥{{ op://home-inventory/gaming-pc-ssd2/price }} |

---

## 電源

| 項目 | 値 |
|------|-----|
| モデル | FSP HPT2-850M |
| 容量 | 850W |
| 購入日 | 2021-02-04 |
| 購入店 | {{ op://home-inventory/gaming-pc-psu/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-psu/price }} |

---

## ケース

| 項目 | 値 |
|------|-----|
| モデル | Fractal Design Define 7 Compact |
| 購入日 | 2021-02-04 |
| 購入店 | {{ op://home-inventory/gaming-pc-case/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-case/price }} |

---

## 水冷システム

### 構成概要

| 項目 | 値 |
|------|-----|
| タイプ | カスタムループ |
| ラジエーター | 360mm x 1 |
| 冷却対象 | CPU + GPU (アクティブバックプレート含む) |

### ループ構成図

```mermaid
graph LR
    A[リザーバー\nCoolplex Pro 10 LT] --> B[ポンプ+CPU\nFORKIS DDC ULTRA\n+ Ryzen 9 5950X]
    B --> D[GPU\nRTX 3090\n+ Active Backplate]
    D --> E[フローメーター\nHigh Flow NEXT]
    E --> F[ラジエーター\n360mm]
    F --> A
```

### ラジエーター

| 項目 | 値 |
|------|-----|
| モデル | Alphacool Eiswolf 2 AIO - 360mm (ラジエーター部のみ使用) |
| 購入日 | 2021-11-29 |
| 購入店 | {{ op://home-inventory/gaming-pc-radiator/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-radiator/price }} |

### ポンプ・リザーバー

| パーツ | 型番 | 購入日 | 購入店 | 価格 |
|--------|------|--------|--------|------|
| ポンプ | RAIJINTEK FORKIS DDC ULTRA | 2025-12-31 | {{ op://home-inventory/gaming-pc-cpu-block-2024/shop }} | ¥{{ op://home-inventory/gaming-pc-cpu-block-2024/price }} |
| リザーバー | ACool Cape Corp Coolplex Pro 10 LT | 2025-12-31 | {{ op://home-inventory/gaming-pc-reservoir/shop }} | ¥{{ op://home-inventory/gaming-pc-reservoir/price }} |
| マウントブラケット | Alphacool 120/140mm mounting bracket for Eisbecher | 2025-12-31 | {{ op://home-inventory/gaming-pc-reservoir-bracket/shop }} | ¥{{ op://home-inventory/gaming-pc-reservoir-bracket/price }} |

### ファン

| パーツ | 型番 | 数量 | 購入日 | 購入店 | 価格 |
|--------|------|------|--------|--------|------|
| ラジエーターファン (前面 x3、上部 x2) | Noctua NF-A12x25 PWM | 5 | 2022-01-17 | {{ op://home-inventory/gaming-pc-fan/shop }} | ¥{{ op://home-inventory/gaming-pc-fan/price }} |
| 背面ファン | Noctua NF-S12A PWM | 1 | 2021-12-07 | {{ op://home-inventory/gaming-pc-rear-fan/shop }} | ¥{{ op://home-inventory/gaming-pc-rear-fan/price }} |
| ファン (予備) | Noctua NF-F12 industrialPPC-3000 PWM | 1 | 2021-04-05 | {{ op://home-inventory/gaming-pc-fan-spare/shop }} | ¥{{ op://home-inventory/gaming-pc-fan-spare/price }} |

#### ファンカーブ

MSI Center のユーザーシナリオで設定。CPU 温度に対する出力 (%) で、点の間は直線補間される。

| ファン | 用途 | モード | 点 1 | 点 2 | 点 3 | 点 4 |
|--------|------|--------|------|------|------|------|
| CPU Fan | ラジエーター前面 x3 | Smart | 0°C → 20% | 20°C → 20% | 50°C → 48% | 81°C → 100% |
| Pump Fan | ポンプ | Smart | 19°C → 39% | 29°C → 42% | 50°C → 49% | 70°C → 69% |
| System Fan #2 | 上部 x2 | Smart | 41°C → 49% | 50°C → 53% | 60°C → 58% | 81°C → 100% |
| System Fan #5 | 背面 x1 | Smart | 40°C → 50% | 50°C → 54% | 60°C → 58% | 80°C → 100% |
| System Fan #1 / #3 / #4 / #6 | 未使用 | 固定 | 50% | - | - | - |

- エクスポートファイル: [`configs/gaming-pc/msi-center/ProfileData.dat`](../configs/gaming-pc/msi-center/ProfileData.dat) (2026-12-29 取得)。設定が消えたときは MSI Center でこのファイルをインポートする
- エクスポートファイルにファン名は含まれないため、並び順と LibreHardwareMonitor の実測値 (2026-01-29 / 05-24 / 12-29) の一致から対応づけた
- ポンプは 70°C 以上でも 69% で頭打ちになる
- カーブを変更したら、再エクスポートしてファイルと上の表を更新する

### フローメーター

| 項目 | 値 |
|------|-----|
| モデル | Aquacomputer High Flow NEXT |
| 購入日 | 2025-12-22 |
| 購入店 | {{ op://home-inventory/gaming-pc-flow-sensor/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-flow-sensor/price }} |

### クイックディスコネクト

| パーツ | 型番 | 購入日 | 購入店 | 価格 |
|--------|------|--------|--------|------|
| QDC | Alphacool HF quick release connector kit G1/4 OT/OT (17536) | 2025-12-22 | {{ op://home-inventory/gaming-pc-qdc/shop }} | ¥{{ op://home-inventory/gaming-pc-qdc/price }} |

### チューブ・フィッティング

| パーツ | 型番 | 数量 | 購入日 | 購入店 | 価格 |
|--------|------|------|--------|--------|------|
| チューブ＆フィッティングセット | Alphacool Eisbaer GPX 拡張セット | 1 | 2022-01-02 | {{ op://home-inventory/gaming-pc-tube-set/shop }} | ¥{{ op://home-inventory/gaming-pc-tube-set/price }} |
| チューブ＆フィッティングセット (交換用・予備含む) | Alphacool Eisbaer GPX 拡張セット (12563) | 2 | 2026-12-28 | {{ op://home-inventory/gaming-pc-tube-set-2026/shop }} | ¥{{ op://home-inventory/gaming-pc-tube-set-2026/price }} |
| 90°エクステンション (水漏れのため取り外し済み) | Alphacool Eisbaer TPV Extension Set 90° | 1 | 2022-01-10 | {{ op://home-inventory/gaming-pc-extension-90/shop }} | ¥{{ op://home-inventory/gaming-pc-extension-90/price }} |
| ボールバルブ | Alphacool 2 ウェイ ボール バルブ G1/4 | 1 | 2026-01-06 | {{ op://home-inventory/gaming-pc-ball-valve/shop }} | ¥{{ op://home-inventory/gaming-pc-ball-valve/price }} |
| Tピースフィッティング (ドレン用) | Alphacool HF接続端子 TEE Tピース丸型 G1/4 | 1 | 2026-01-06 | {{ op://home-inventory/gaming-pc-tee-fitting/shop }} | ¥{{ op://home-inventory/gaming-pc-tee-fitting/price }} |
| ロータリー M-M エクステンダー | dracaena.io G1/4 ロータリーオス-オス (ブラック) | 6 | 2025-12-29 | {{ op://home-inventory/gaming-pc-rotary-mm/shop }} | ¥{{ op://home-inventory/gaming-pc-rotary-mm/price }} |
| ソフトチューブ圧縮継手 | dracaena.io G1/4→3/8"ID 1/2"OD (シルバー) | 6 | 2025-12-31 | {{ op://home-inventory/gaming-pc-compression-fitting/shop }} | ¥{{ op://home-inventory/gaming-pc-compression-fitting/price }} |
| 90°ロータリーフィッティング | dracaena.io G1/4 M-F 90° (シルバー) | 6 | 2025-12-31 | {{ op://home-inventory/gaming-pc-rotary-90/shop }} | ¥{{ op://home-inventory/gaming-pc-rotary-90/price }} |
| 90°ロータリーフィッティング (予備) | dracaena.io G1/4 M-F 90° (シルバー) | 6 | 2026-12-28 | {{ op://home-inventory/gaming-pc-rotary-90-2026/shop }} | ¥{{ op://home-inventory/gaming-pc-rotary-90-2026/price }} |
| 止水プラグ | dracaena.io G1/4 薄型止水プラグ (ホワイト) | 6 | 2025-12-30 | {{ op://home-inventory/gaming-pc-stop-plug/shop }} | ¥{{ op://home-inventory/gaming-pc-stop-plug/price }} |
| T字スプリッタ | Richer-R G1/4 3ウェイ T形継手 | 1 | 2025-12-31 | {{ op://home-inventory/gaming-pc-splitter/shop }} | ¥{{ op://home-inventory/gaming-pc-splitter/price }} |
| 固定ネジ | ダイドーハント 超低頭小ねじ M4x20mm ステンレス | 4 | 2025-12-31 | {{ op://home-inventory/gaming-pc-low-head-screw/shop }} | ¥{{ op://home-inventory/gaming-pc-low-head-screw/price }} |
| ソフトチューブ (予備・未使用) | NATRUSS 水冷PVCパイプ 約1m 内径約9.5mm | 2 | 2025-12-31 | {{ op://home-inventory/gaming-pc-pvc-tube/shop }} | ¥{{ op://home-inventory/gaming-pc-pvc-tube/price }} |

### モニタリング

| パーツ | 型番 | 数量 | 購入日 | 購入店 | 価格 |
|--------|------|------|--------|--------|------|
| USB接続ケーブル (1個使用中、2個予備) | アクアコンピュータ内蔵 USB接続ケーブル VISION 100cm用 | 3 | 2026-01-06 | {{ op://home-inventory/gaming-pc-vision-cable/shop }} | ¥{{ op://home-inventory/gaming-pc-vision-cable/price }} |

---

## モニター

メイン + ポータブルの 2 台を併用中。

### メイン

| 項目 | 値 |
|------|-----|
| モデル | IODATA GigaCrysta EX-GDQ271JLAQ |
| サイズ | 27インチ |
| 解像度 | WQHD (2560x1440) |
| リフレッシュレート | 200Hz |
| 応答速度 | 0.9ms (GTG) |
| パネル | AHVA (量子ドット) |
| バックライト | Mini LED 576分割 / HDR1000 |
| 購入日 | 2026-07-29 |
| 購入店 | {{ op://home-inventory/gaming-pc-monitor/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-monitor/price }} |

### ポータブル

| 項目 | 値 |
|------|-----|
| モデル | ASUS ROG Strix XG17AHPE |
| サイズ | 17.3インチ |
| 解像度 | フルHD (1920x1080) |
| リフレッシュレート | 240Hz |
| 応答速度 | 3ms (GTG) |
| パネル | IPS (sRGB 100%) |
| バッテリー | 内蔵 7800mAh |
| 接続 | USB Type-C / Micro HDMI |
| 購入日 | 2021-09-18 |
| 購入店 | {{ op://home-inventory/gaming-pc-monitor-portable/shop }} |
| 価格 | ¥{{ op://home-inventory/gaming-pc-monitor-portable/price }} |

---

## 周辺機器

| カテゴリ | モデル | 購入日 | 購入店 | 価格 |
|----------|--------|--------|--------|------|
| キーボード | PFU Happy Hacking Keyboard Professional 無刻印 (PD-KB300NL) | 不明 (2003-07 製造) | 不明 | 不明 |
| マウス | Logicool G502 X LIGHTSPEED (ブラック) | 2023-11-09 | {{ op://home-inventory/gaming-pc-mouse-2023/shop }} | ¥{{ op://home-inventory/gaming-pc-mouse-2023/price }} |

キーボード (PD-KB300NL) の参考資料:

- [PFU プレスリリース (2003-04-24)](https://www.pfu.ricoh.com/hhkeyboard/new030424.pdf)
- [ASCII.jp の発表時の記事](https://ascii.jp/elem/000/000/337/337444/)

---

## 変更履歴

| 日付 | 変更内容 | 理由 |
|------|----------|------|
| 2026-12-29 | ファン: 背面の Noctua NF-S12A PWM (2021-12-07 購入) と予備の NF-F12 industrialPPC-3000 PWM (2021-04-05 購入) を追記し、NF-A12x25 PWM x5 の内訳 (前面 x3、上部 x2) を明記 | 記載漏れの補記。背面の型番は注文確認メールと最大回転数 (約 1,280 RPM) から判断 |
| 2026-12-29 | キーボード: 記載を Microsoft Surface キーボード (2021-02-05 購入) から、使用中の PFU PD-KB300NL に訂正 | 実機のラベルで確認。Surface キーボードの購入情報は 1Password の `gaming-pc-keyboard` |
| 2026-12-29 | チューブ: Eisbaer TPV Extension Set 90° を Eisbaer GPX 拡張セット (12563) へ交換。GPU ブロックとの接続は 90° からストレートに変更 | GPU 側フィッティング回転部の水漏れ対応。交換直後に d0 (CPU LED) で起動せず、メモリ 1 枚の緩みを挿し直して解消 |
| 2026-12-28 | 清掃: 冷却水の交換と同時に、ラジエーター・ファン・ケースを電動エアダスター (200-CD079) で清掃 | 前回の清掃は 1 年以上前で、軽くほこりを払う程度だった。冷却水の水抜きにも同じエアダスターを使い、その後に 90° チューブの回転部の水漏れを発見 (圧力がきっかけになった可能性あり、未確認) |
| 2026-12-28 | 90°ロータリーフィッティング: dracaena.io 1個を手持ちの同製品と交換、予備として 6個パックを追加購入 | 冷却水交換中に回転部から水漏れ (約1年使用)。基板への被害なし |
| 2026-12-28 | Eisbaer GPX 拡張セット x2 (予備含む) 追加購入 | 冷却水交換中に Eisbaer TPV Extension Set 90° (2022-01-10 購入) の GPU 側フィッティング回転部から水漏れ。基板への被害なし |
| 2026-07-31 | モニター: IODATA GigaCrysta EX-GDQ271JLAQ 追加 | WQHD 200Hz MiniLED 環境へ |
| 2026-01-06 | VISIONケーブル x3, ボールバルブ, Tピースフィッティング追加 | 水冷メンテナンス・モニタリング強化 |
| 2025-12-31 | ポンプ: FORKIS DDC ULTRA, リザーバー: Coolplex Pro 10 LT へ換装 | Eisbaer ソロ故障のためアップグレード |
| 2025-12-22 | フローメーター: High Flow NEXT 追加 | 水冷モニタリング追加 |
| 2024-06-02 | FireCuda 530 2TB 追加 | ストレージ増設 |
| 2023-11-09 | マウス: Logicool G604 LIGHTSPEED を G502 X LIGHTSPEED へ交換 | 旧マウスの購入情報は 1Password の `gaming-pc-mouse-2021` |
| 2022-12-24 | CPU: 5950X, MB: B550 UNIFY へ換装 | X570 UNIFY 故障のためアップグレード |
| 2022-04-22 | メモリ: W4U3200CM-16GR 追加 | メモリ追加 |
| 2022-01-02〜01-17 | 水冷カスタムループ構築 (Eisbaer ソロ, EK GPUブロック, Noctua ファン, チューブ・フィッティング) | KRAKEN X63 / Eiswolf 2 AIO からアップグレード |
| 2021-11-29 | Alphacool Eiswolf 2 AIO 導入 (GPU水冷化) | GPU冷却強化 |
| 2021-09-30 | マウス: Microsoft Surface マウス (2021-02-05 購入) を Logicool G604 LIGHTSPEED (910-005654) へ交換 | 旧マウスの購入情報は 1Password の `gaming-pc-mouse` |
| 2021-09-18 | ポータブルモニター: ASUS ROG Strix XG17AHPE 追加 | サブディスプレイ (記載漏れを後日補記) |
| 2021-02 | 初期構築 (3950X, X570 UNIFY, KRAKEN X63, RTX 3090) | 新規 |
