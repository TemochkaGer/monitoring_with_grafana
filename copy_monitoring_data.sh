#!/bin/bash

#Скрипт для комарования подключенных дисков docker мониторинга

set -euo pipefail

USER=$(whoami)
LOG_FILE="/mnt/adata_ssd/ger/monitoring/copy_monitoring_data.log"
VOLUMES_DIR="/var/lib/docker/volumes"
TAR_FILE="/mnt/adata_ssd/ger/monitoring/monitoring_data.tar"

sudo tar -cf "$TAR_FILE" "$VOLUMES_DIR/monitoring_alertmanager_data" "$VOLUMES_DIR/monitoring_grafana_data" "$VOLUMES_DIR/monitoring_prometheus_data"

if [ $? -ne 0 ]; then
	echo "Резервное копирование завершилось ошибкой!" | tee "$LOG_FILE"
	exit 1
fi

sudo chown "$USER:$USER" "$TAR_FILE"
echo "Резервное копирование выполнено успешно!" | tee "$LOG_FILE"

exit 0

