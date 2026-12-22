#!/usr/bin/env bash
set -eu

if [[ $# -lt 1 || $# -gt 2 || ( $# -eq 2 && $2 != --watch ) ]]; then
    echo "Пример: bash rescue.sh nginx [--watch]" >&2
    exit 2
fi

name=$1
format='{{.Id}} {{.State.Status}} {{.State.ExitCode}} {{.HostConfig.RestartPolicy.Name}}'

while true; do
    info=$(docker container inspect --format "$format" -- "$name")
    read -r id status code policy <<< "$info"
    echo "$name: $status (код $code)"

    # Без --watch только показываем состояние.
    [[ ${2:-} == --watch ]] || exit 0

    if [[ $status == exited && $code != 0 ]]; then
        if [[ -n $policy && $policy != no ]]; then
            echo "Уже настроен перезапуск Docker ($policy). Пропускаю."
            exit 1
        fi

        echo "Пробую запустить $name один раз."
        docker start -- "$id" >/dev/null
        sleep 2
        status=$(docker container inspect --format '{{.State.Status}}' -- "$id")
        echo "После запуска: $status"
        [[ $status == running ]] || exit 1
        exit 0
    fi

    sleep 30
done
