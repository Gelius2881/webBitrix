#!/bin/bash

# status.sh - Проверка статуса проекта Bitrix

echo "📊 Статус проекта Bitrix"

if [ -f .env ]; then
    source .env
    echo "📁 Проект: $PROJECT_NAME"
    echo "🐘 PHP версия: $PHP_VERSION"
fi

echo ""
echo "🐳 Docker контейнеры:"
docker-compose ps

echo ""
echo "🌐 Сетевые порты:"
echo "Сайт: http://localhost:${NGINX_PORT:-8080}"
echo "Adminer: http://localhost:${ADMINER_PORT:-8081}"

echo ""
echo "📈 Использование ресурсов:"
docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" ${PROJECT_NAME}_* 2>/dev/null || echo "Контейнеры не запущены"
