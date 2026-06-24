# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## リポジトリ概要

個人用ハードウェア構成管理リポジトリ。ソフトウェアコードは含まれず、Markdownファイルでハードウェア情報を管理する。

## 注意事項

店名、価格は秘匿情報なので絶対にコミットしないでください

## ディレクトリ構成

- `machines/` - PC本体の構成情報
- `peripherals/` - 周辺機器情報
- `spare-parts/` - 予備パーツ
- `archive/` - 過去の構成記録
- `scripts/` - ユーティリティスクリプト

## 1Password統合

購入店・価格などの情報は1Passwordの `home-inventory` vaultで管理し、Markdownファイル内でテンプレート参照する。

### 参照形式

```
{{ op://home-inventory/<item-name>/<field> }}
```

例:
```
{{ op://home-inventory/gaming-pc-cpu/shop }}
{{ op://home-inventory/gaming-pc-cpu/price }}
```

### フィールド構成

各アイテムは以下のフィールドを持つ（TEXTタイプ）:

| フィールド | 説明 |
|------------|------|
| `model` | モデル名 |
| `price` | 価格（数値のみ） |
| `shop` | 購入店 |
| `purchase_date` | 購入日（YYYY-MM-DD） |
| `type` | タイプ（pc等） |
| `location` | 設置場所 |
| `machine` | 所属マシン |
| `category` | カテゴリ（cpu, gpu等） |

### 登録スクリプト

```bash
# サンプルをコピーして編集
cp scripts/register-1password.sh.sample scripts/register-1password.sh
# プレースホルダーを実際の値に置換後、実行
./scripts/register-1password.sh
```

### 値の展開

```bash
op inject -i machines/gaming-pc.md
```

## ハードウェアモニタリング

Gaming PC (DESKTOP-HV9026L / Ryzen 9 5950X + RTX 3090 カスタム水冷ループ) のセンサー値取得方法。

### リアルタイム計測（推奨）

LibreHardwareMonitor 内蔵 Web サーバーが稼働中。WSL からも到達可能。

```bash
# JSON フィード（全センサーをツリー構造で返す。各ノードは Text/Value/Min/Max/Children）
curl http://localhost:8100/data.json

# HTML 版 UI
curl http://localhost:8100/
```

- WebFetch は localhost に到達できないため、必ず Bash の `curl` を使う。
- 主要センサー名: `Core (Tctl/Tdie)`, `Package`(CPU電力), `Water Temperature`, `Flow`, `Water Quality`, `Conductivity`, `GPU Hot Spot`, `GPU Memory Junction`, `CPU Fan` / `Pump Fan` / `System Fan #2`(上部) / `#5`。

### 静的レポート

- テキストエクスポート: `LibreHardwareMonitor.Report/*.txt`（`LibreHardwareMonitor.Report_YYYYMMDD.txt`）
- 分析結果（HTML）: `LibreHardwareMonitor.Report/analysis-report_*.html`

## コミット規則

| タイプ | 用途 |
|--------|------|
| `add` | パーツ追加 |
| `replace` | パーツ交換 |
| `remove` | パーツ撤去 |
| `fix` | 記載ミス修正 |
| `archive` | アーカイブ移動 |

## パーツ情報のフォーマット

各パーツはMarkdownテーブル形式で記載。基本項目:
- モデル名（平文）
- 購入日（平文）
- 購入店（1Password参照）
- 価格（1Password参照）

パーツ交換時は「変更履歴」セクションに旧構成を記録してから新情報に更新する。
