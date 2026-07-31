#!/bin/bash
# CSV → 1Password インポートスクリプト
#
# 使用方法:
#   ./scripts/import-csv.sh [--dry-run] <csv-file>
#   ./scripts/import-csv.sh --add-quantity   # 既存アイテムに quantity=1 を追加

set -euo pipefail

VAULT="${OP_VAULT:-home-inventory}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DRY_RUN=false
ADD_QUANTITY=false

usage() {
    cat << 'EOF'
使用方法:
  ./scripts/import-csv.sh [--dry-run] <csv-file>
  ./scripts/import-csv.sh --add-quantity

オプション:
  --dry-run        実行せずに内容を表示
  --add-quantity   CSV にないアイテムに quantity=1 を追加
EOF
    exit 1
}

# 1Passwordセッション確認
check_op_session() {
    if ! op account get &>/dev/null; then
        echo -e "${RED}エラー: 1Passwordにサインインしてください${NC}"
        echo "  eval \$(op signin)"
        exit 1
    fi
}

# 既存アイテム一覧を取得
get_existing_items() {
    op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title'
}

# アイテムJSONを組み立て（op の stdin テンプレート入力用）
#
# op CLI は stdin が端末でない場合（スクリプトの非対話実行・CI・エージェント経由など）、
# 常に stdin を JSON テンプレートとして読もうとするため、`field[text]=value` 形式の
# 引数指定だけでは "invalid JSON in piped input" で失敗する。
# そのため create / edit いずれも JSON テンプレートをパイプで渡す方式に統一する。
build_item_json() {
    local item_name="$1" model="$2" price="$3" quantity="$4" shop="$5"
    local purchase_date="$6" type="$7" location="$8" machine="$9" category="${10}"

    jq -n \
        --arg title "$item_name" \
        --arg model "$model" \
        --arg price "$price" \
        --arg quantity "$quantity" \
        --arg shop "$shop" \
        --arg purchase_date "$purchase_date" \
        --arg type "$type" \
        --arg location "$location" \
        --arg category "$category" \
        --arg machine "$machine" \
        '{
            title: $title,
            category: "SECURE_NOTE",
            fields: [
                {id: "model",         type: "STRING", label: "model",         value: $model},
                {id: "price",         type: "STRING", label: "price",         value: $price},
                {id: "quantity",      type: "STRING", label: "quantity",      value: $quantity},
                {id: "shop",          type: "STRING", label: "shop",          value: $shop},
                {id: "purchase_date", type: "STRING", label: "purchase_date", value: $purchase_date},
                {id: "type",          type: "STRING", label: "type",          value: $type},
                {id: "location",      type: "STRING", label: "location",      value: $location},
                {id: "machine",       type: "STRING", label: "machine",       value: $machine},
                {id: "category",      type: "STRING", label: "category",      value: $category}
            ]
        }'
}

# アイテム作成
create_item() {
    local item_name="$1" model="$2" price="$3"

    if $DRY_RUN; then
        echo -e "  ${GREEN}[作成]${NC} $item_name ($model, ¥$price)"
        return
    fi

    build_item_json "$@" | op item create --vault="$VAULT" > /dev/null

    echo -e "  ${GREEN}[作成]${NC} $item_name"
}

# アイテム更新
update_item() {
    local item_name="$1" model="$2" price="$3"

    if $DRY_RUN; then
        echo -e "  ${YELLOW}[更新]${NC} $item_name ($model, ¥$price)"
        return
    fi

    build_item_json "$@" | op item edit "$item_name" --vault="$VAULT" > /dev/null

    echo -e "  ${YELLOW}[更新]${NC} $item_name"
}

# 既存アイテムに quantity=1 を追加
add_quantity_to_existing() {
    check_op_session
    echo -e "${BLUE}=== 既存アイテムに quantity=1 を追加 ===${NC}"
    echo ""

    local titles_arr
    readarray -t titles_arr < <(get_existing_items)

    for title in "${titles_arr[@]}"; do
        # 既に quantity フィールドがあるかチェック
        local existing_qty
        existing_qty=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null | \
            jq -r '.fields[]? | select(.label == "quantity") | .value // empty' | head -1)

        if [[ -n "$existing_qty" ]]; then
            echo -e "  ${BLUE}[スキップ]${NC} $title (quantity=$existing_qty)"
            continue
        fi

        if $DRY_RUN; then
            echo -e "  ${YELLOW}[追加]${NC} $title に quantity=1"
        else
            jq -n --arg title "$title" \
                '{title: $title, category: "SECURE_NOTE",
                  fields: [{id: "quantity", type: "STRING", label: "quantity", value: "1"}]}' \
                | op item edit "$title" --vault="$VAULT" > /dev/null
            echo -e "  ${GREEN}[追加]${NC} $title に quantity=1"
        fi
    done
}

# CSVインポート
import_csv() {
    local csv_file="$1"

    if [[ ! -f "$csv_file" ]]; then
        echo -e "${RED}エラー: ファイルが見つかりません: $csv_file${NC}"
        exit 1
    fi

    check_op_session

    echo -e "${BLUE}=== CSVインポート ===${NC}"
    $DRY_RUN && echo -e "${YELLOW}(ドライラン)${NC}"
    echo ""

    # 既存アイテム一覧を取得
    local existing
    existing=$(get_existing_items)

    local created=0 updated=0

    # CSV読み込み（ヘッダースキップ）
    # ループ内で op に JSON をパイプするため、CSV は stdin ではなく fd 3 から読む
    local line_num=0
    while IFS= read -r line <&3; do
        line_num=$((line_num + 1))
        [[ $line_num -eq 1 ]] && continue  # ヘッダースキップ
        [[ -z "$line" ]] && continue       # 空行スキップ

        # CSV パース（ダブルクォート対応）- タブ区切りで分割
        local item_name model price quantity shop purchase_date type location machine category
        IFS=$'\t' read -r item_name model price quantity shop purchase_date type location machine category <<< \
            "$(echo "$line" | python3 -c "
import csv, sys
for row in csv.reader(sys.stdin):
    print('\t'.join(row))
")"

        [[ -z "$item_name" ]] && continue

        # 既存チェック
        if echo "$existing" | grep -Fqx "$item_name"; then
            update_item "$item_name" "$model" "$price" "$quantity" "$shop" \
                "$purchase_date" "$type" "$location" "$machine" "$category"
            updated=$((updated + 1))
        else
            create_item "$item_name" "$model" "$price" "$quantity" "$shop" \
                "$purchase_date" "$type" "$location" "$machine" "$category"
            created=$((created + 1))
        fi
    done 3< "$csv_file"

    echo ""
    echo -e "${GREEN}完了: 作成 ${created}件, 更新 ${updated}件${NC}"
}

# 引数解析
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=true; shift ;;
        --add-quantity) ADD_QUANTITY=true; shift ;;
        -*) echo "不明なオプション: $1"; usage ;;
        *) break ;;
    esac
done

if $ADD_QUANTITY; then
    add_quantity_to_existing
elif [[ $# -ge 1 ]]; then
    import_csv "$1"
else
    usage
fi
