#!/usr/bin/env bash
set -euo pipefail

: "${ENDPOINT_NAME:?Set ENDPOINT_NAME}"
: "${SEARCH_PARAMS:?Set SEARCH_PARAMS}"

if [[ -z "${TEMPLATE_HASH:-}" && -z "${TEMPLATE_ID:-}" ]]; then
  echo "Set TEMPLATE_HASH or TEMPLATE_ID" >&2
  exit 1
fi

run_vastai() {
  if [[ -n "${VAST_API_KEY:-}" ]]; then
    vastai "$@" --api-key "$VAST_API_KEY"
  else
    vastai "$@"
  fi
}

echo "Creating endpoint: $ENDPOINT_NAME"
run_vastai create endpoint \
  --endpoint_name "$ENDPOINT_NAME" \
  --target_util 0.80 \
  --cold_mult 1.5 \
  --cold_workers 0 \
  --max_workers 1

echo "Creating workergroup for endpoint: $ENDPOINT_NAME"
TEMPLATE_ARGS=()
if [[ -n "${TEMPLATE_HASH:-}" ]]; then
  TEMPLATE_ARGS+=(--template_hash "$TEMPLATE_HASH")
else
  TEMPLATE_ARGS+=(--template_id "$TEMPLATE_ID")
fi

run_vastai create workergroup \
  --endpoint_name "$ENDPOINT_NAME" \
  "${TEMPLATE_ARGS[@]}" \
  --search_params "$SEARCH_PARAMS" \
  --gpu_ram 80 \
  --test_workers 1 \
  --cold_workers 0

echo "Done. Current resources:"
run_vastai show endpoints
run_vastai show workergroups
