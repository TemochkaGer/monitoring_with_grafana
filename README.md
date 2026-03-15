Производственный стек мониторинга на базе:
- Prometheus (сбор метрик)
- Grafana (визуализация)
- Alertmanager (алертинг)
- Node Exporter (метрики хоста)
- cAdvisor (метрики контейнеров)

## 📊 Быстрый старт

```bash
# Клонировать репозиторий
git clone <repository-url>
cd monitoring

# Настроить переменные окружения
cp .env.example .env
# Отредактировать .env файл

# Запустить
docker-compose up -d