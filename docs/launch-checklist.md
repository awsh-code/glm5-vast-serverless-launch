# Launch Checklist

## Preflight
- Vast API key with serverless permissions
- Hugging Face token available for model pull
- Vast template selected (vLLM-capable image)
- Budget ceiling decided (`max_workers`, test duration)

## Required values
- `TEMPLATE_HASH`
- `ENDPOINT_NAME` (example: `glm5-lab`)
- `SEARCH_PARAMS` (GPU constraints, reliability, networking)

## Safe initial settings
- `cold_workers=0`
- `max_workers=1`
- `target_util=0.80`
- `test_workers=1`

## Validation
1. Endpoint created successfully.
2. Workergroup created successfully.
3. Endpoint logs show model load complete.
4. `/v1/chat/completions` request returns 200.
5. Idle period scales compute to zero.

## Stop / cleanup
- Delete workergroup
- Delete endpoint

