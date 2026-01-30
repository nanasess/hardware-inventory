#!/bin/bash
# Home Inventory - 1Password連携ハードウェアインベントリ管理
#
# 使用方法:
#   ./scripts/inventory.sh total [--from DATE] [--to DATE] [--type TYPE]
#   ./scripts/inventory.sh list [--type TYPE] [--location LOC]
#   ./scripts/inventory.sh by-shop
#   ./scripts/inventory.sh by-type
#   ./scripts/inventory.sh by-year
#   ./scripts/inventory.sh generate

set -euo pipefail

VAULT="${OP_VAULT:-home-inventory}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# 色定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 1Passwordセッション確認
check_op_session() {
    if ! op account get &>/dev/null; then
        echo -e "${RED}エラー: 1Passwordにサインインしてください${NC}"
        echo "  eval \$(op signin)"
        exit 1
    fi
}

# 全アイテムのJSONを取得（キャッシュ用）
get_all_items() {
    op item list --vault "$VAULT" --format json 2>/dev/null | \
        jq -r '.[].id' | \
        while read -r id; do
            op item get "$id" --format json 2>/dev/null
        done | jq -s '.'
}

# 価格をパース（¥やカンマを除去）
parse_price() {
    echo "$1" | sed 's/[¥￥,、]//g' | grep -oE '^[0-9]+' || echo "0"
}

# 日付フィルタ
date_in_range() {
    local date="$1"
    local from="${2:-}"
    local to="${3:-}"

    [[ -z "$date" || "$date" == "null" ]] && return 1

    if [[ -n "$from" && "$date" < "$from" ]]; then
        return 1
    fi
    if [[ -n "$to" && "$date" > "$to" ]]; then
        return 1
    fi
    return 0
}

# フィールド値を取得
get_field() {
    local json="$1"
    local field="$2"
    echo "$json" | jq -r --arg f "$field" '.fields[]? | select(.label == $f) | .value // empty' | head -1
}

# 総額計算
cmd_total() {
    local from="" to="" filter_type=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --from) from="$2"; shift 2 ;;
            --to) to="$2"; shift 2 ;;
            --type) filter_type="$2"; shift 2 ;;
            *) shift ;;
        esac
    done

    check_op_session
    echo -e "${BLUE}=== 総額計算 ===${NC}"
    [[ -n "$from" ]] && echo "  期間: $from ～ ${to:-現在}"
    [[ -n "$filter_type" ]] && echo "  タイプ: $filter_type"
    echo ""

    local total=0
    local count=0

    # アイテムタイトル一覧を取得
    local titles_arr
    readarray -t titles_arr < <(op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title')

    for title in "${titles_arr[@]}"; do
        local item
        item=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null) || continue

        local item_title=$(echo "$item" | jq -r '.title')
        local price_raw=$(get_field "$item" "price")
        local purchase_date=$(get_field "$item" "purchase_date")
        local item_type=$(get_field "$item" "type")

        # フィルタ
        if [[ -n "$filter_type" && "$item_type" != "$filter_type" ]]; then
            continue
        fi
        if [[ -n "$from" || -n "$to" ]]; then
            if ! date_in_range "$purchase_date" "$from" "$to"; then
                continue
            fi
        fi

        local price=$(parse_price "$price_raw")
        if [[ "$price" -gt 0 ]]; then
            printf "  %-30s ¥%'d\n" "$item_title" "$price"
            total=$((total + price))
            count=$((count + 1))
        fi
    done

    echo ""
    printf "${GREEN}総額: ¥%'d${NC} (%d件)\n" "$total" "$count"
}

# アイテム一覧
cmd_list() {
    local filter_type="" filter_location=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --type) filter_type="$2"; shift 2 ;;
            --location) filter_location="$2"; shift 2 ;;
            *) shift ;;
        esac
    done

    check_op_session
    echo -e "${BLUE}=== アイテム一覧 ===${NC}"
    echo ""
    printf "%-35s %10s %-12s %-10s %s\n" "モデル" "価格" "購入日" "タイプ" "設置場所"
    printf "%s\n" "$(printf '─%.0s' {1..90})"

    local titles_arr
    readarray -t titles_arr < <(op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title')

    for title in "${titles_arr[@]}"; do
        local item
        item=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null) || continue

        model=$(get_field "$item" "model")
        [[ -z "$model" ]] && model=$(echo "$item" | jq -r '.title')
        price_raw=$(get_field "$item" "price")
        purchase_date=$(get_field "$item" "purchase_date")
        item_type=$(get_field "$item" "type")
        location=$(get_field "$item" "location")

        # フィルタ
        [[ -n "$filter_type" && "$item_type" != "$filter_type" ]] && continue
        [[ -n "$filter_location" && "$location" != "$filter_location" ]] && continue

        price=$(parse_price "$price_raw")
        price_fmt=$(printf "¥%'d" "$price")

        printf "%-35s %10s %-12s %-10s %s\n" \
            "${model:0:35}" "$price_fmt" "${purchase_date:--}" "${item_type:--}" "${location:--}"
    done
}

# 店舗別集計
cmd_by_shop() {
    check_op_session
    echo -e "${BLUE}=== 店舗別集計 ===${NC}"
    echo ""

    local titles_arr
    readarray -t titles_arr < <(op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title')

    local data=""
    for title in "${titles_arr[@]}"; do
        local item
        item=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null) || continue

        price_raw=$(get_field "$item" "price")
        shop=$(get_field "$item" "shop")
        [[ -z "$shop" ]] && shop="不明"
        price=$(parse_price "$price_raw")
        [[ "$price" -gt 0 ]] && data+="${shop}\t${price}"$'\n'
    done

    echo -e "$data" | awk -F'\t' '
    NF > 0 {
        shops[$1] += $2
        total += $2
    }
    END {
        n = asorti(shops, sorted)
        for (i = 1; i <= n; i++) {
            printf "%-20s ¥%\047d\n", sorted[i], shops[sorted[i]]
        }
        print "────────────────────────────"
        printf "%-20s ¥%\047d\n", "合計", total
    }'
}

# タイプ別集計
cmd_by_type() {
    check_op_session
    echo -e "${BLUE}=== タイプ別集計 ===${NC}"
    echo ""

    local titles_arr
    readarray -t titles_arr < <(op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title')

    local data=""
    for title in "${titles_arr[@]}"; do
        local item
        item=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null) || continue

        price_raw=$(get_field "$item" "price")
        item_type=$(get_field "$item" "type")
        [[ -z "$item_type" ]] && item_type="未分類"
        price=$(parse_price "$price_raw")
        [[ "$price" -gt 0 ]] && data+="${item_type}\t${price}"$'\n'
    done

    echo -e "$data" | awk -F'\t' '
    NF > 0 {
        types[$1] += $2
        total += $2
    }
    END {
        n = asorti(types, sorted)
        for (i = 1; i <= n; i++) {
            printf "%-20s ¥%\047d\n", sorted[i], types[sorted[i]]
        }
        print "────────────────────────────"
        printf "%-20s ¥%\047d\n", "合計", total
    }'
}

# 年別集計
cmd_by_year() {
    check_op_session
    echo -e "${BLUE}=== 年別購入額 ===${NC}"
    echo ""

    local titles_arr
    readarray -t titles_arr < <(op item list --vault "$VAULT" --format json 2>/dev/null | jq -r '.[].title')

    local data=""
    for title in "${titles_arr[@]}"; do
        local item
        item=$(op item get "$title" --vault "$VAULT" --format json 2>/dev/null) || continue

        price_raw=$(get_field "$item" "price")
        purchase_date=$(get_field "$item" "purchase_date")
        year="${purchase_date:0:4}"
        [[ -z "$year" || "$year" == "null" ]] && year="不明"
        price=$(parse_price "$price_raw")
        [[ "$price" -gt 0 ]] && data+="${year}\t${price}"$'\n'
    done

    echo -e "$data" | awk -F'\t' '
    NF > 0 {
        years[$1] += $2
        total += $2
    }
    END {
        n = asorti(years, sorted)
        for (i = 1; i <= n; i++) {
            printf "%-20s ¥%\047d\n", sorted[i], years[sorted[i]]
        }
        print "────────────────────────────"
        printf "%-20s ¥%\047d\n", "合計", total
    }'
}

# テンプレートからMarkdown生成（op:// プレースホルダーを含む .md を展開）
cmd_generate() {
    check_op_session
    echo -e "${BLUE}=== Markdown生成 ===${NC}"
    echo ""

    local output_dir="$REPO_ROOT/_generated"
    mkdir -p "$output_dir"

    shopt -s globstar nullglob
    local count=0

    for md in "$REPO_ROOT"/**/*.md; do
        # _generated, .git, docs は除外
        [[ "$md" == *"/_generated/"* ]] && continue
        [[ "$md" == *"/.git/"* ]] && continue
        [[ "$md" == *"/docs/"* ]] && continue

        # op:// プレースホルダーを含むファイルのみ対象
        if grep -q 'op://' "$md" 2>/dev/null; then
            local rel_path="${md#$REPO_ROOT/}"
            local output_path="$output_dir/$rel_path"
            mkdir -p "$(dirname "$output_path")"

            echo "  $rel_path"
            op inject -i "$md" -o "$output_path"
            ((count++))
        fi
    done

    echo ""
    if [[ $count -eq 0 ]]; then
        echo -e "${YELLOW}対象ファイルがありません${NC}"
    else
        echo -e "${GREEN}完了: ${count}件 → $output_dir/${NC}"
    fi
}

# ヘルプ
cmd_help() {
    cat << 'EOF'
Home Inventory - 1Password連携ハードウェアインベントリ管理

使用方法:
  ./inventory.sh <コマンド> [オプション]

コマンド:
  total     総額を計算
            --from DATE   開始日 (YYYY-MM-DD)
            --to DATE     終了日 (YYYY-MM-DD)
            --type TYPE   機器タイプで絞り込み

  list      アイテム一覧を表示
            --type TYPE       機器タイプで絞り込み
            --location LOC    設置場所で絞り込み

  by-shop   店舗別集計
  by-type   機器タイプ別集計
  by-year   年別購入額
  generate  テンプレート(.md.tpl)からMarkdownを生成
  help      このヘルプを表示

環境変数:
  OP_VAULT  使用するVault名 (デフォルト: Home Inventory)

タイプ例: pc, network, peripheral, storage, audio, display
設置場所例: 書斎, リビング, サーバールーム

EOF
}

# メイン
case "${1:-help}" in
    total)    shift; cmd_total "$@" ;;
    list)     shift; cmd_list "$@" ;;
    by-shop)  cmd_by_shop ;;
    by-type)  cmd_by_type ;;
    by-year)  cmd_by_year ;;
    generate) cmd_generate ;;
    help|*)   cmd_help ;;
esac
