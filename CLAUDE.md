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
- `configs/` - アプリ設定のエクスポートファイル（MSI Center のファンカーブ等）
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

### Mackerel（時系列・アラート履歴）

LHM の `data.json` は瞬間値（Min/Max は計測セッション内の範囲）しか持たないため、**過去の推移やゲーム負荷のピーク時刻を遡る場合は Mackerel を使う**。LHM 側に Mackerel メトリックプラグインが仕込まれており、全 LHM センサーが `custom.lhm.*` として送信されている。

- API キー: `op read 'op://skirnir-infrastructure/terraform-secrets/mackerel_api_key'`（ファイルに復号値を残さない）
- ホスト: `DESKTOP-HV9026L` / ホスト ID `5NJf3iwZsN5` / ロール `client-pc:gaming-pc`

```bash
MK=$(op read 'op://skirnir-infrastructure/terraform-secrets/mackerel_api_key')
HID=5NJf3iwZsN5
# メトリック時系列（from/to は epoch 秒）
curl -s -H "X-Api-Key: $MK" "https://api.mackerelio.com/api/v0/hosts/$HID/metrics?name=<metric>&from=$(date +%s -d '2 hours ago')&to=$(date +%s)"
# 監視ルール一覧 / アラート履歴（発報・自動復旧の確認）
curl -s -H "X-Api-Key: $MK" https://api.mackerelio.com/api/v0/monitors
curl -s -H "X-Api-Key: $MK" "https://api.mackerelio.com/api/v0/alerts?withClosed=true&limit=10"
```

主要メトリック名（LHM センサー → Mackerel メトリック）:

| センサー | メトリック名 |
|---|---|
| Water Temperature | `custom.lhm.usbhid.0C70.F012.03325.27018.temperature.0` |
| Flow / Water Quality / Conductivity | `...usbhid.0C70.F012.03325.27018.flow.0` / `.level.0` / `.conductivity.0` |
| CPU Tctl/Tdie（監視対象） | `custom.lhm.amdcpu.0.temperature.2` |
| CPU Package 電力 | `custom.lhm.amdcpu.0.power.0` |
| GPU 電力 / Core / Hot Spot / Mem Junction | `custom.lhm.gpu.nvidia.0.power.0` / `.temperature.0` / `.2` / `.3` |
| ファン CPU / Pump / System #2 / #5 | `custom.lhm.lpc.nct6687d.0.fan.0` / `.1` / `.3` / `.6` |

- GamingPC 固有の監視は 9 ルール（水温 warn62/crit68、流量 warn60/crit40、導電率 warn95/crit115、各ファン停止 <200rpm、GPU Hotspot warn102/crit108、CPU 温度 warn85/crit90、C: 残量）。残りの監視ルールは EC サイトの外形監視で無関係。
- **CPU 温度監視 (warn85/crit90) はゲーム負荷のたびに発報→約10分で自動復旧する**。5950X が単発スレッドで Tjmax 近傍まで素直にブーストする正常挙動であり、しきい値は現状維持の方針。

### 計測のコツ

- **ゲーム終了直後にスナップショットを取ると、現在値は冷却下降中だが Max 列がセッション中のピークを保持している**ため、`Max` を「負荷時の到達値」として読む。正確な時刻・推移は Mackerel で裏取りする。

### 静的レポート

- テキストエクスポート: `LibreHardwareMonitor.Report/*.txt`（`LibreHardwareMonitor.Report_YYYYMMDD.txt`）
- 分析結果（HTML）: `LibreHardwareMonitor.Report/analysis-report_*.html`（`analysis-report_YYYYMMDD.html`、ダークテーマ・既存ファイルの CSS を踏襲）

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
