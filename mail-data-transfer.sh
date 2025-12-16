#!/bin/bash

# 引数のチェック
if [ $# -ne 1 ]; then
    echo "使用方法: $0 <CSVファイル>"
    echo "CSV形式: host1,user1,password1,host2,user2,password2"
    exit 1
fi

CSV_FILE=$1

# CSVファイルの存在確認
if [ ! -f "$CSV_FILE" ]; then
    echo "エラー: CSVファイルが見つかりません: $CSV_FILE"
    exit 1
fi

# 全体のログファイル名を生成
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
SUMMARY_LOG="imapsync_summary_${TIMESTAMP}.log"

echo "========================================" | tee "$SUMMARY_LOG"
echo "一括実行開始: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$SUMMARY_LOG"
echo "CSVファイル: $CSV_FILE" | tee -a "$SUMMARY_LOG"
echo "========================================" | tee -a "$SUMMARY_LOG"

# CSVファイルの行数をカウント（空行を除く）
TOTAL_LINES=0
while IFS=',' read -r HOST1 USER1 PASSWORD1 HOST2 USER2 PASSWORD2 || [ -n "$HOST1" ]; do
    [ -z "$HOST1" ] && continue
    # ヘッダー行をスキップ
    [ "$HOST1" = "同期元ホスト" ] && continue
    TOTAL_LINES=$((TOTAL_LINES + 1))
done < "$CSV_FILE"

CURRENT_LINE=0
SUCCESS_COUNT=0
FAIL_COUNT=0

# CSVファイルの各行を処理
while IFS=',' read -r HOST1 USER1 PASSWORD1 HOST2 USER2 PASSWORD2 || [ -n "$HOST1" ]; do
    # 空行をスキップ
    [ -z "$HOST1" ] && continue
    # ヘッダー行をスキップ
    [ "$HOST1" = "同期元ホスト" ] && continue
    
    CURRENT_LINE=$((CURRENT_LINE + 1))
    
    # ログファイル名を生成（タイムスタンプ付き）
    LINE_TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    LOG_FILE="imapsync_${USER1//[@.]/_}_${LINE_TIMESTAMP}.log"
    
    echo "" | tee -a "$SUMMARY_LOG"
    echo "[$CURRENT_LINE/$TOTAL_LINES] 処理中: $USER1 -> $USER2" | tee -a "$SUMMARY_LOG"
    echo "ログファイル: $LOG_FILE" | tee -a "$SUMMARY_LOG"
    echo "開始時刻: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE" | tee -a "$SUMMARY_LOG"
    echo "========================================" | tee -a "$LOG_FILE"
    
    # imapsyncを実行し、標準出力と標準エラー出力の両方をログファイルに保存
    imapsync \
       --host1 "$HOST1" --user1 "$USER1" --password1 "$PASSWORD1" \
       --host2 "$HOST2" --user2 "$USER2" --password2 "$PASSWORD2" \
       2>&1 | tee -a "$LOG_FILE"
    
    EXIT_CODE=${PIPESTATUS[0]}
    
    echo "========================================" | tee -a "$LOG_FILE"
    echo "終了時刻: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
    echo "終了コード: $EXIT_CODE" | tee -a "$LOG_FILE"
    
    if [ $EXIT_CODE -eq 0 ]; then
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
        echo "✓ 成功: $USER1" | tee -a "$SUMMARY_LOG"
    else
        FAIL_COUNT=$((FAIL_COUNT + 1))
        echo "✗ 失敗: $USER1 (終了コード: $EXIT_CODE)" | tee -a "$SUMMARY_LOG"
    fi
    
done < "$CSV_FILE"

# サマリーログに結果を記録
echo "" | tee -a "$SUMMARY_LOG"
echo "========================================" | tee -a "$SUMMARY_LOG"
echo "一括実行終了: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$SUMMARY_LOG"
echo "合計: $TOTAL_LINES 件" | tee -a "$SUMMARY_LOG"
echo "成功: $SUCCESS_COUNT 件" | tee -a "$SUMMARY_LOG"
echo "失敗: $FAIL_COUNT 件" | tee -a "$SUMMARY_LOG"
echo "========================================" | tee -a "$SUMMARY_LOG"

# 失敗があった場合は終了コード1を返す
if [ $FAIL_COUNT -gt 0 ]; then
    exit 1
else
    exit 0
fi

