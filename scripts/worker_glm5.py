"""
GLM-5 PyWorker config for Vast Serverless.
OpenAI-compatible routes:
- /v1/chat/completions
- /v1/completions
"""

import os

from vastai import (
    BenchmarkConfig,
    HandlerConfig,
    LogActionConfig,
    Worker,
    WorkerConfig,
)

MODEL_SERVER_URL = "http://127.0.0.1"
MODEL_SERVER_PORT = int(os.environ.get("MODEL_SERVER_PORT", 18000))
MODEL_LOG_FILE = os.environ.get("MODEL_LOG_FILE", "/var/log/portal/vllm.log")
MODEL_NAME = os.environ.get("MODEL_NAME", "glm-5-fp8")


def chat_workload(payload: dict) -> float:
    max_tokens = float(payload.get("max_tokens", 1024))
    messages = payload.get("messages", [])
    prompt_chars = sum(len(m.get("content", "")) for m in messages if isinstance(m, dict))
    return (prompt_chars / 4.0) + max_tokens


def completion_workload(payload: dict) -> float:
    max_tokens = float(payload.get("max_tokens", 1024))
    prompt = payload.get("prompt", "")
    if isinstance(prompt, list):
        prompt_chars = sum(len(x) for x in prompt if isinstance(x, str))
    else:
        prompt_chars = len(prompt)
    return (prompt_chars / 4.0) + max_tokens


def benchmark_payload() -> dict:
    return {
        "model": MODEL_NAME,
        "messages": [
            {"role": "system", "content": "You are a coding assistant."},
            {"role": "user", "content": "Write a Python function to validate email."},
        ],
        "max_tokens": 400,
        "temperature": 0.2,
        "chat_template_kwargs": {"enable_thinking": False},
    }


log_cfg = LogActionConfig(
    on_load=["Application startup complete.", "Uvicorn running on"],
    on_error=[
        "INFO exited: vllm",
        "torch.cuda.OutOfMemoryError",
        "CUDA error",
        "Traceback (most recent call last):",
    ],
    on_info=["Loading model weights", "Loading safetensors"],
)

cfg = WorkerConfig(
    model_server_url=MODEL_SERVER_URL,
    model_server_port=MODEL_SERVER_PORT,
    model_log_file=MODEL_LOG_FILE,
    handlers=[
        HandlerConfig(
            route="/v1/chat/completions",
            allow_parallel_requests=True,
            max_queue_time=90.0,
            workload_calculator=chat_workload,
            benchmark_config=BenchmarkConfig(
                generator=benchmark_payload,
                runs=4,
                concurrency=4,
            ),
        ),
        HandlerConfig(
            route="/v1/completions",
            allow_parallel_requests=True,
            max_queue_time=90.0,
            workload_calculator=completion_workload,
        ),
    ],
    log_action_config=log_cfg,
)

Worker(cfg).run()

