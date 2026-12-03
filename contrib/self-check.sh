#!/bin/bash

hostname="${1:-localhost}"

METRICS=$(cat <<- EOV
    /agentd/1.0/metrics
    /amid/1.0/metrics
    /asterisk/metrics
    /auth/0.1/metrics
    /call-logd/1.0/metrics
    /calld/1.0/metrics
    /chatd/1.0/metrics
    /confd/1.1/metrics
    /dird/0.1/metrics
    /nginx/metrics
    /node/metrics
    /phoned/0.1/metrics
    /postgresql/metrics
    /process/metrics
    /rabbitmq/metrics
    /sysconfd/metrics
    /webhookd/1.0/metrics
EOV
)

max_attempts=10

result=0
for metric in $METRICS; do
    url="http://${hostname}:6387${metric}"
    for ((i = 1; i <= max_attempts; i++)); do
        if curl -skf -o /dev/null "$url"; then
            echo "${url} OK"
            break
        else
            echo "${url} FAIL"
            if [ "${i}" -eq "${max_attempts}" ]; then
                result=1
                break
            fi
            sleep 5
        fi
    done
done
exit ${result}
