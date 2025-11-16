#!/bin/bash

# 定義版本清單
VERSIONS=("15.0" "16.0" "17.0" "18.0" "19.0")

# 設定 rename detection
git config diff.renameLimit 20000

# 每組版本做一次 diff
for ((i=0; i<${#VERSIONS[@]}-1; i++)); do
    OLD=${VERSIONS[$i]}
    NEW=${VERSIONS[$i+1]}

    echo "==== Generating diff from $OLD to $NEW ===="

    # 資料夾，例如 diff_15.0_16.0/
    OUTDIR="diff_${OLD}_${NEW}"
    mkdir -p "$OUTDIR"

    # 產生 changed files list
    git diff --name-only $OLD $NEW > "$OUTDIR/changed_files.txt"

    # 按檔案輸出個別 diff
    cat "$OUTDIR/changed_files.txt" | while read file; do
        # 排除空行
        [[ -z "$file" ]] && continue

        # 建立相同目錄結構
        mkdir -p "$OUTDIR/$(dirname $file)"

        # 寫入 diff
        git diff $OLD $NEW -- "$file" > "$OUTDIR/$file.diff"
    done
done

echo "All diffs generated!"
