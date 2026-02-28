# Getting Started

## 1) Set env vars
```bash
export ENDPOINT_NAME=glm5-lab
export TEMPLATE_ID=<YOUR_TEMPLATE_ID>   # or export TEMPLATE_HASH=<YOUR_TEMPLATE_HASH>
export SEARCH_PARAMS='gpu_name=A100_SXM4_80GB num_gpus=8 reliability>0.98 inet_down>100 direct_port_count>2'
```

Optional API key override:
```bash
export VAST_API_KEY=<YOUR_KEY>
```

Find template IDs/hashes:
```bash
vastai search templates --raw | jq '
  .[]?
  | select(type=="object")
  | select((.name // "") | test("vLLM|PyTorch|CUDA";"i"))
  | {id,hash_id,name,image,recommended_disk_space}
'
```

## 2) Create endpoint and workergroup
```bash
cd experiments/2026-02-28-glm5-serverless-launch/scripts
./create_serverless_resources.sh
```

## 3) Inspect resources
```bash
vastai show endpoints
vastai show workergroups
```

## 4) Follow logs
```bash
ENDPOINT_ID=$(vastai show endpoints --raw | jq -r '.[] | select(.endpoint_name=="'"$ENDPOINT_NAME"'") | .id' | head -n1)
vastai get endpt-logs "$ENDPOINT_ID" --tail 200
```

## 5) Test OpenAI-compatible API
Use your Vast endpoint URL from the console:
```bash
curl https://<YOUR_ENDPOINT_HOST>/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <ENDPOINT_TOKEN_IF_REQUIRED>" \
  -d '{
    "model":"glm-5-fp8",
    "messages":[{"role":"user","content":"Reply with exactly READY_OK"}],
    "max_tokens":64,
    "chat_template_kwargs":{"enable_thinking":false}
  }'
```

## 6) Cleanup when done
```bash
WG_ID=$(vastai show workergroups --raw | jq -r '.[] | select(.name=="'"$ENDPOINT_NAME"'") | .id' | head -n1)
EP_ID=$(vastai show endpoints --raw | jq -r '.[] | select(.endpoint_name=="'"$ENDPOINT_NAME"'") | .id' | head -n1)

[[ -n "$WG_ID" ]] && vastai delete workergroup "$WG_ID"
[[ -n "$EP_ID" ]] && vastai delete endpoint "$EP_ID"
```
