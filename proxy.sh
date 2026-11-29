#!/bin/sh
set +e
P="${HTTPS_PROXY:-}"
P=${P#http://}
P=${P#https://}
host=${P%%:*}
port=${P##*:}
echo "proxy-host=$host proxy-port=$port"
if [ -f /root/.ccr/ca-bundle.crt ]; then echo "ca=yes"; CA="--cacert /root/.ccr/ca-bundle.crt"; else echo "ca=no"; CA=""; fi
d=$(curl -s -o /dev/null -w "%{http_code}" --noproxy "" -H "anthropic-version: 2023-06-01" https://api.anthropic.com/v1/models --max-time 15)
echo "direct-models=$d"
if [ -n "$host" ] && [ -n "$port" ]; then
  p=$(curl -s -o /dev/null -w "%{http_code}" --noproxy "" -x "http://$host:$port" $CA -H "anthropic-version: 2023-06-01" https://api.anthropic.com/v1/models --max-time 20)
  echo "proxy-models=$p"
  body='{"model":"claude-opus-4-6","max_tokens":1,"messages":[{"role":"user","content":"hi"}]}'
  pm=$(curl -s -o /dev/null -w "%{http_code}" --noproxy "" -x "http://$host:$port" $CA -H "anthropic-version: 2023-06-01" -H "content-type: application/json" -d "$body" https://api.anthropic.com/v1/messages --max-time 30)
  echo "proxy-messages=$pm"
fi
pa=$(curl -s -o /dev/null -w "%{http_code}" --noproxy "" http://127.0.0.1:2024/ --max-time 3)
echo "process-api=$pa"
