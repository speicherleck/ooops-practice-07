# ooops-practice-07 — Docker basics

Практическая работа №7: сборка Docker-образа с nginx и статической HTML-страницей,
запуск контейнера с публикацией порта `54321`, оформление запуска в виде shell-скрипта.

## Содержимое репозитория

| Путь | Описание |
| --- | --- |
| [`nginx/Dockerfile`](nginx/Dockerfile) | Сборка образа на базе nginx |
| [`nginx/nginx.conf`](nginx/nginx.conf) | Конфигурация веб-сервера, порт 80 внутри контейнера |
| [`nginx/index.html`](nginx/index.html) | Статическая страница с приветствием |
| [`deploy.sh`](deploy.sh) | Сборка образа и перезапуск контейнера |
| [`screenshots/`](screenshots/) | Скриншоты выполнения работы |

## Ход работы

Все команды выполняются на виртуальной машине Ubuntu из корня проекта.

### 1. Установка Docker

```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
```

После добавления в группу нужно завершить SSH-сессию и подключиться заново. Проверка:

```bash
docker version
docker run --rm hello-world
```

> **Скриншот `01-docker-install.png`:** вывод `docker version` и успешный запуск
> `hello-world` с сообщением `Hello from Docker!`.

![Установка и проверка Docker](screenshots/01-docker-install.png)

Если загрузка образов недоступна, в `/etc/docker/daemon.json` добавить зеркало из методички:

```json
{
  "registry-mirrors": ["https://dockerhub.timeweb.cloud"]
}
```

Затем выполнить `sudo systemctl restart docker`.

### 2. Подготовка приложения

В каталоге `nginx/` находятся Dockerfile, конфигурация виртуального хоста и стартовая
страница. Образ наследуется от `nginx:1.27-alpine`; файлы проекта копируются внутрь него.

```bash
cat nginx/Dockerfile
cat nginx/nginx.conf
```

Для просмотра структуры можно использовать `ls -R` или установить `tree`.
На итоговом скриншоте `tree` отсутствует в системе, поэтому показано содержимое
файлов через `cat`.

> **Скриншот `02-project-files.png`:** содержимое Dockerfile и конфигурации nginx
> в одном терминале.

![Файлы проекта](screenshots/02-project-files.png)

### 3. Сборка образа

```bash
chmod +x deploy.sh
docker build -t nginx-server ./nginx
docker image ls nginx-server
```

> **Скриншот `03-docker-build.png`:** успешное завершение `docker build` и образ
> `nginx-server` в выводе `docker image ls`.

![Сборка образа](screenshots/03-docker-build.png)

### 4. Запуск контейнера скриптом

```bash
./deploy.sh
docker ps -a
```

Скрипт собирает образ `nginx-server`, пересоздаёт контейнер `nginx-cont` и публикует
внутренний порт `80` на порту `54321` виртуальной машины. Политика `unless-stopped`
перезапускает контейнер после перезагрузки Docker.

> **Скриншот `04-deploy-script.png`:** запуск `./deploy.sh` и строка контейнера
> `nginx-cont` со статусом `Up` и портами `0.0.0.0:54321->80/tcp`.

![Запуск контейнера](screenshots/04-deploy-script.png)

### 5. Проверка страницы и логов

```bash
curl http://127.0.0.1:54321
docker logs --tail 10 nginx-cont
```

> **Скриншот `05-curl-and-logs.png`:** HTML с `Hello from Docker!` в ответе curl
> и записи HTTP-запроса в логах контейнера.

![Проверка curl и логов](screenshots/05-curl-and-logs.png)

ВМ подключена к виртуальной сети libvirt `default`, поэтому с хост-машины страница
доступна напрямую по адресу `http://192.168.122.95:54321`.

> **Скриншот `06-browser.png`:** браузер хоста с адресом `192.168.122.95:54321`
> и открытой страницей приветствия.

![Страница в браузере](screenshots/06-browser.png)

### 6. Управление жизненным циклом

```bash
docker stop nginx-cont
docker ps -a
docker start nginx-cont
docker exec nginx-cont nginx -t
```

> **Скриншот `07-container-lifecycle.png`:** остановленный и повторно запущенный
> контейнер, успешная проверка конфигурации `nginx -t`.

![Управление контейнером](screenshots/07-lifecycle.png)

## Результат

* собран собственный образ `nginx-server`;
* контейнер `nginx-cont` запускается скриптом `deploy.sh`;
* nginx отдаёт статическую страницу на внешнем порту `54321`;
* доступ проверен через curl и браузер, конфигурация nginx проходит проверку.

Для удаления только ресурсов этой практики:

```bash
docker rm -f nginx-cont
docker image rm nginx-server
```
