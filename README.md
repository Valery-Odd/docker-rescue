# Docker Rescue

Учебный скрипт на Bash. Если контейнер упал, [rescue.sh](rescue.sh) один раз пробует его поднять. Если опять упал — пора смотреть логи.

```console
$ bash rescue.sh nginx --watch
nginx: exited (код 1)
Пробую запустить nginx один раз.
После запуска: running
```

Хочешь получать сообщения на телефон? Есть [версия с Telegram](https://github.com/Valery-Odd/docker-rescue-telegram).

## Как запустить

Нужны Git, Bash и работающий Docker.

```bash
git clone https://github.com/Valery-Odd/docker-rescue.git
cd docker-rescue
```

**1. Найди имя контейнера** в последней колонке.

```bash
docker ps -a
```

**2. Проверь состояние.** Вместо `nginx` подставь имя контейнера. Эта команда ничего не меняет.

```bash
bash rescue.sh nginx
```

**3. Включи наблюдение.**

```bash
bash rescue.sh nginx --watch
```

Скрипт проверяет контейнер каждые 30 секунд. Если видит `exited` с кодом `0`, ничего не трогает. При ненулевом коде один раз вызывает `docker start`. Если команда прошла, через две секунды показывает статус и завершает работу.

Если в Docker уже настроен перезапуск, скрипт пропустит запуск. Чтобы остановить наблюдение, нажми **Ctrl+C**. Сделай это и перед ручной остановкой контейнера, ведь она тоже может дать ненулевой код.

<details>
<summary><b>Как запускать вместе с Ubuntu через systemd</b></summary>

Чтобы не держать терминал открытым, добавь скрипт в службы systemd. При загрузке Ubuntu служба дождётся Docker и начнёт следить за выбранным контейнером.

Пример для Ubuntu с системной службой `docker.service`. Контейнер уже должен существовать. Если запускал `--watch` вручную, останови его через **Ctrl+C**.

**1. Установи скрипт и [шаблон службы](docker-rescue@.service).** Выполни один раз из папки проекта.

```bash
sudo install -m 755 rescue.sh /usr/local/bin/docker-rescue
sudo install -m 644 docker-rescue@.service /etc/systemd/system/
sudo systemctl daemon-reload
```

**2. Включи наблюдение.** Вместо `nginx` после знака `@` укажи имя контейнера из `docker ps -a`. Команда запустит службу сейчас и включит её при следующих загрузках Ubuntu.

```bash
sudo systemctl enable --now docker-rescue@nginx.service
```

**3. Посмотри, что происходит.**

```bash
sudo systemctl status docker-rescue@nginx.service
sudo journalctl -u docker-rescue@nginx.service -n 10 --no-pager
```

После одной попытки запуска скрипт завершится. Если контейнер поднялся, у службы будет статус `inactive (dead)`. Это нормально. Так мы не пытаемся бесконечно запускать сломанный контейнер.

Эта команда снова включит наблюдение.

```bash
sudo systemctl restart docker-rescue@nginx.service
```

Перед ручной остановкой контейнера выключи службу и её автозапуск.

```bash
sudo systemctl disable --now docker-rescue@nginx.service
```

</details>

## А cron нужен?

Нет. У `--watch` уже есть свой таймер. Каждые 30 секунд скрипт проверяет контейнер. Если запускать его ещё и раз в минуту через cron, старые копии продолжат работать вместе с новыми.

Cron пригодится для разового отчёта, например каждое утро. Для такой задачи запускай скрипт без `--watch`.

