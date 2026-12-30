"""Isolated low-privilege subprocess sandbox for AI-generated Python formulas."""

from __future__ import annotations

import ast
import json
import os
import resource
import subprocess
import sys
import tempfile
from typing import Any

ALLOWED_IMPORTS: frozenset[str] = frozenset(
    {"math", "decimal", "statistics", "fractions", "collections", "itertools", "functools", "typing"}
)
FORBIDDEN_CALLS: frozenset[str] = frozenset(
    {"eval", "exec", "compile", "open", "__import__", "input", "breakpoint", "globals", "locals", "vars", "getattr", "setattr", "delattr"}
)


class SandboxViolationError(ValueError):
    """Raised when candidate Python code violates static or runtime sandbox controls."""


def validate_code_ast(code: str) -> None:
    """Reject forbidden imports, dunder attribute access, and dangerous builtins."""
    try:
        tree = ast.parse(code)
    except SyntaxError as exc:
        raise SandboxViolationError(f"syntax error in candidate code: {exc}") from exc

    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            for alias in node.names:
                root = alias.name.split(".", 1)[0]
                if root not in ALLOWED_IMPORTS:
                    raise SandboxViolationError(f"disallowed import: {alias.name!r}")
        elif isinstance(node, ast.ImportFrom):
            mod = (node.module or "").split(".", 1)[0]
            if mod not in ALLOWED_IMPORTS:
                raise SandboxViolationError(f"disallowed import from: {node.module!r}")
        elif isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
            if node.func.id in FORBIDDEN_CALLS:
                raise SandboxViolationError(f"disallowed builtin call: {node.func.id!r}")
        elif isinstance(node, ast.Attribute) and node.attr.startswith("__") and node.attr.endswith("__"):
            raise SandboxViolationError(f"disallowed dunder attribute access: {node.attr!r}")
        elif isinstance(node, ast.Name) and node.id.startswith("__") and node.id.endswith("__"):
            raise SandboxViolationError(f"disallowed dunder identifier: {node.id!r}")


_HARNESS = r"""
import json, sys

payload = json.loads(sys.stdin.read())
code = payload["code"]
func_name = payload["function_name"]
inputs = payload["inputs"]
params = payload.get("params", {})

safe_builtins = {
    "abs": abs, "all": all, "any": any, "bool": bool, "dict": dict,
    "enumerate": enumerate, "float": float, "int": int, "len": len,
    "list": list, "max": max, "min": min, "pow": pow, "range": range,
    "reversed": reversed, "round": round, "set": set, "sorted": sorted,
    "str": str, "sum": sum, "tuple": tuple, "zip": zip,
    "ValueError": ValueError, "ZeroDivisionError": ZeroDivisionError,
    "TypeError": TypeError,
}
import math, decimal, statistics, fractions, collections, itertools, functools, typing
allowed = {
    "math": math, "decimal": decimal, "statistics": statistics,
    "fractions": fractions, "collections": collections,
    "itertools": itertools, "functools": functools, "typing": typing,
}
def _safe_import(name, *args, **kwargs):
    root = name.split(".", 1)[0]
    if root not in allowed:
        raise ImportError(f"import not permitted in sandbox: {name}")
    return allowed[root]
safe_builtins["__import__"] = _safe_import

env = {"__builtins__": safe_builtins}
exec(compile(code, "<formula>", "exec"), env, env)
fn = env.get(func_name)
if not callable(fn):
    raise ValueError(f"callable '{func_name}' not found in candidate code")

result = fn(inputs, params)
sys.stdout.write(json.dumps({"ok": True, "result": result}, default=str))
"""


def run_in_sandbox(
    code: str,
    *,
    function_name: str = "calculate",
    inputs: Any,
    params: dict[str, Any] | None = None,
    timeout_seconds: float = 5.0,
    memory_mb: int = 256,
) -> Any:
    """Validate and run candidate Python formula code in an isolated subprocess."""
    validate_code_ast(code)

    def _apply_limits() -> None:
        cpu_limit = max(1, int(timeout_seconds) + 1)
        resource.setrlimit(resource.RLIMIT_CPU, (cpu_limit, cpu_limit))
        mem_bytes = max(64, int(memory_mb)) * 1024 * 1024
        try:
            resource.setrlimit(resource.RLIMIT_AS, (mem_bytes, mem_bytes))
        except (ValueError, OSError):
            # macOS kernels sometimes reject RLIMIT_AS; CPU + timeout remain enforced.
            pass

    payload = json.dumps(
        {
            "code": code,
            "function_name": function_name,
            "inputs": inputs,
            "params": params or {},
        },
        default=str,
    )
    with tempfile.TemporaryDirectory(prefix="pos_ai_sandbox_") as tmpdir:
        proc = subprocess.run(
            [sys.executable, "-I", "-S", "-c", _HARNESS],
            input=payload,
            capture_output=True,
            text=True,
            cwd=tmpdir,
            env={"PYTHONNOUSERSITE": "1", "PYTHONDONTWRITEBYTECODE": "1"},
            timeout=timeout_seconds,
            preexec_fn=_apply_limits if os.name == "posix" else None,
        )
    if proc.returncode != 0:
        err = (proc.stderr or proc.stdout or f"exit {proc.returncode}").strip()
        raise SandboxViolationError(f"sandbox execution failed: {err[:400]}")
    try:
        parsed = json.loads(proc.stdout)
    except json.JSONDecodeError as exc:
        raise SandboxViolationError(f"sandbox returned invalid JSON: {proc.stdout[:200]!r}") from exc
    if not parsed.get("ok"):
        raise SandboxViolationError(str(parsed.get("error", "unknown sandbox error")))
    return parsed["result"]
