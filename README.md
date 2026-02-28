# Experiment: GLM-5 Vast Serverless Launch

Date: 2026-02-28

Goal: launch a real Vast.ai Serverless endpoint for GLM-5, validate end-to-end OpenAI-compatible responses, then tune for cost/reliability.

## Important cost note
GLM-5 at the referenced profile (8x A100 80GB) is expensive when active.
Start with strict guardrails:
- `cold_workers=0`
- `max_workers=1`
- test with low request volume first

## Folder contents
- `docs/getting-started.md`: step-by-step launch flow
- `docs/launch-checklist.md`: preflight + validation checklist
- `scripts/worker_glm5.py`: PyWorker config for OpenAI-compatible routing and autoscaler signals
- `scripts/onstart_glm5.sh`: startup script for vLLM process
- `scripts/create_serverless_resources.sh`: helper for endpoint/workergroup creation

## First command
Follow:
- `docs/getting-started.md`

