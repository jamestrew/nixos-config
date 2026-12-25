#!/usr/bin/env bash

if usage=$(LC_ALL=C df -h --output=pcent,avail /); then
    {
        read -r _
        read -r percent available
    } <<< "$usage"

    if [[ $percent =~ ^[0-9]+%$ && -n $available ]]; then
        printf '{"percent":%s,"available":"%s"}\n' "${percent%\%}" "$available"
        exit 0
    fi
fi

printf '{"percent":-1,"available":""}\n'
