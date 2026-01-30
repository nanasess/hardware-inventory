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

# アイテム作成
create_item() {
    local item_name="$1" model="$2" price="$3" quantity="$4" shop="$5"
    local purchase_date="$6" type="$7" location="$8" machine="$9" category="${10}"

    if $DRY_RUN; then
        echo -e "  ${GREEN}[作成]${NC} $item_name ($model, ¥$price)"
        return
    fi

    op item create --category="Secure Note" --vault="$VAULT" --title="$item_name" \
        "model[text]=$model" \
        "price[text]=$price" \
        "quantity[text]=$quantity" \
        "shop[text]=$shop" \
        "purchase_date[text]=$purchase_date" \
        "type[text]=$type" \
        "location[text]=$location" \
        "machine[text]=$machine" \
        "category[text]=$category" > /dev/null

    echo -e "  ${GREEN}[作成]${NC} $item_name"
}

# アイテム更新
update_item() {
    local item_name="$1" model="$2" price="$3" quantity="$4" shop="$5"
    local purchase_date="$6" type="$7" location="$8" machine="$9" category="${10}"

    if $DRY_RUN; then
        echo -e "  ${YELLOW}[更新]${NC} $item_name ($model, ¥$price)"
        return
    fi

    op item edit "$item_name" --vault="$VAULT" \
        "model[text]=$model" \
        "price[text]=$price" \
        "quantity[text]=$quantity" \
        "shop[text]=$shop" \
        "purchase_date[text]=$purchase_date" \
        "type[text]=$type" \
        "location[text]=$location" \
        "machine[text]=$machine" \
        "category[text]=$category" > /dev/null

    echo -e "  ${YELLOW}[更新]${NC} $item_name"
}

# 既存アイテムに quantity=1 を追加
add_quantity_to_existing() {
    check_op_session
    echo -e "${BLUE}=== 既存アイテムに quantity=1 を追加 ===${NC}"
    echo ""

    local titles
    titles=$(get_existing_items)

    for title in $titles; do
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
            op item edit "$title" --vault="$VAULT" "quantity[text]=1" > /dev/null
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

    local created=0 updated=0 skipped=0

    # CSV読み込み（ヘッダースキップ）
    local line_num=0
    while IFS= read -r line; do
        line_num=$((line_num + 1))
        [[ $line_num -eq 1 ]] && continue  # ヘッダースキップ
        [[ -z "$line" ]] && continue       # 空行スキップ

        # CSV パース（ダブルクォート対応）
        local item_name model price quantity shop purchase_date type location machine category
        IFS= read -r item_name model price quantity shop purchase_date type location machine category < <(
            echo "$line" | python3 -c "
import csv, sys
for row in csv.reader(sys.stdin):
    print('\t'.join(row))
" | awk -F'\t' '{print $1"\t"$2"\t"$3"\t"$4"\t"$5"\t"$6"\t"$7"\t"$8"\t"$9"\t"$10}')

        # タブ区切りで分割
        IFS=$'\t' read -r item_name model price quantity shop purchase_date type location machine category <<< \
            "$(echo "$line" | python3 -c "
import csv, sys
for row in csv.reader(sys.stdin):
    print('\t'.join(row))
")"

        [[ -z "$item_name" ]] && continue

        # 既存チェック
        if echo "$existing" | grep -qx "$item_name"; then
            update_item "$item_name" "$model" "$price" "$quantity" "$shop" \
                "$purchase_date" "$type" "$location" "$machine" "$category"
            updated=$((updated + 1))
        else
            create_item "$item_name" "$model" "$price" "$quantity" "$shop" \
                "$purchase_date" "$type" "$location" "$machine" "$category"
            created=$((created + 1))
        fi
    done < "$csv_file"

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
