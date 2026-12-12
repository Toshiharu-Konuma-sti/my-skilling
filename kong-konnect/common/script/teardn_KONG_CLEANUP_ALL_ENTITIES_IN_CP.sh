#!/bin/bash
set -e

S_TIME=$(date +%s)
CUR_DIR=$(cd $(dirname $0); pwd)
. $CUR_DIR/common.sh
. $CUR_DIR/custom.sh

ENV_AUTH="$CUR_DIR/../container/.env-konnect-auth"
create_konnect_auth_file "$ENV_AUTH" "$1"
load_env_file "$ENV_AUTH"

KONNECT_ADDR="https://${REGION}.api.konghq.com"
CP_NM=${CP_NAME}
KONNECT_TOKEN=${KONNECT_PAT}

# {{{ main()
main()
{
	# 必須コマンドの存在確認
	check_required_commands "docker"

	echo "### 🚀 接続確認: deck gateway ping ..."
	run_kong_deck "${CUR_DIR}" "${KONNECT_ADDR}" "${CP_NM}" "${KONNECT_TOKEN}" gateway ping

	echo "---[ Cleaning up Control Plane: ${CP_NM} ]---"

	echo "### 🧹 deck gateway reset (Delete ALL entities) ..."
	run_kong_deck "${CUR_DIR}" "${KONNECT_ADDR}" "${CP_NM}" "${KONNECT_TOKEN}" gateway reset -f

	echo "✅ コントロールプレーン '${CP_NM}' の清掃が完了しました。"
	echo ""

	echo "🎉 全てのクリーンアッププロセスが正常に終了しました！"
}
# }}}

start_banner
main
finish_banner $S_TIME
