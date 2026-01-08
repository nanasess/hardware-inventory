# 1Password セットアップガイド

## Vault の作成

1Passwordで `home-inventory` という名前のVaultを作成してください。

## アイテム構造

各ハードウェアは **セキュアノート** として登録します。

### 必須フィールド

| フィールド名 | 説明 | 例 |
|-------------|------|-----|
| model | モデル名 | Example CPU Pro X |
| price | 価格（数値のみ） | 12345 |
| shop | 購入店 | サンプル電機 |
| purchase_date | 購入日 | 2024-01-15 |
| type | 機器タイプ | pc |
| location | 設置場所 | 書斎 |

### 任意フィールド

| フィールド名 | 説明 | 例 |
|-------------|------|-----|
| machine | 所属PC（パーツの場合） | main-pc |
| category | カテゴリ | cpu |
| serial | シリアル番号 | ABC123XYZ |
| warranty_until | 保証期限 | 2027-01-15 |
| notes | メモ | 動作良好 |

## 機器タイプ (type)

| タイプ | 説明 |
|--------|------|
| pc | PCパーツ（CPU, GPU, メモリ等） |
| network | ネットワーク機器（ルーター、スイッチ、AP） |
| peripheral | 周辺機器（キーボード、マウス） |
| storage | ストレージ（NAS、外付けHDD） |
| display | ディスプレイ、モニター |
| audio | オーディオ機器 |
| other | その他 |

## カテゴリ (category)

### PC パーツ
`cpu`, `gpu`, `memory`, `motherboard`, `storage`, `psu`, `case`, `cooling`

### ネットワーク
`router`, `switch`, `access-point`, `firewall`, `modem`

### 周辺機器
`keyboard`, `mouse`, `webcam`, `headset`, `speaker`

## CLI でのアイテム作成例

```bash
# PCパーツの例
op item create \
  --category "Secure Note" \
  --vault "home-inventory" \
  --title "example-cpu" \
  model="Example CPU Pro X" \
  price="12345" \
  shop="サンプル電機" \
  purchase_date="2024-01-15" \
  type="pc" \
  location="書斎" \
  machine="main-pc" \
  category="cpu"

# ネットワーク機器の例
op item create \
  --category "Secure Note" \
  --vault "home-inventory" \
  --title "sample-router" \
  model="Sample Router 3000" \
  price="9999" \
  shop="ダミーショップ" \
  purchase_date="2023-06-01" \
  type="network" \
  location="リビング" \
  category="router" \
  serial="SAMPLE-001"
```

## Markdownファイルでの参照

Markdownファイル内で1Passwordの値をプレースホルダーとして記載できます：

```markdown
## CPU

| 項目 | 値 |
|------|-----|
| モデル | Example CPU Pro X |
| 購入店 | {{ op://home-inventory/example-cpu/shop }} |
| 価格 | ¥{{ op://home-inventory/example-cpu/price }} |
```

- GitHubではプレースホルダーがそのまま表示される
- `op inject` で実際の値に展開したファイルを生成

生成コマンド：
```bash
./scripts/inventory.sh generate
# → _generated/ ディレクトリに展開済みファイルを出力
```

## ファイル構成

```
hardware-inventory/
├── machines/
│   └── gaming-pc.md        # プレースホルダー入り（GitHub公開）
├── peripherals/
│   └── input-devices.md
├── _generated/             # 展開済みファイル（.gitignore）
│   └── machines/
│       └── gaming-pc.md
└── scripts/
    └── inventory.sh
```

## スクリプトの使用方法

```bash
# 総額表示
./scripts/inventory.sh total

# 期間指定で総額表示
./scripts/inventory.sh total --from 2024-01-01 --to 2024-12-31

# タイプ指定で総額表示
./scripts/inventory.sh total --type network

# アイテム一覧
./scripts/inventory.sh list
./scripts/inventory.sh list --type pc
./scripts/inventory.sh list --location 書斎

# 集計
./scripts/inventory.sh by-shop   # 店舗別
./scripts/inventory.sh by-type   # タイプ別
./scripts/inventory.sh by-year   # 年別
```
