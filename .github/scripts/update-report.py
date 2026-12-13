#!/usr/bin/env python3
"""Render dependency-update PR descriptions and full runtime closure diffs."""

import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def run(*args):
    return subprocess.run(
        args, cwd=ROOT, check=True, text=True, stdout=subprocess.PIPE
    ).stdout


def nix(*args):
    return run("nix", *args)


def render():
    base = os.environ["BASE_COMMIT"]
    lock_log = run("git", "log", "--format=%b", f"{base}..HEAD").rstrip()
    caddy_diff = run("git", "diff", "--", "modules/services/caddy.nix").rstrip()
    sections = []
    if lock_log:
        sections.append(f"```text\n{lock_log}\n```")
    if caddy_diff:
        sections.append(f"```diff\n{caddy_diff}\n```")
    sections.append(
        "Full closure diffs (`dix diff --full`) are attached as `closure-diff-*` artifacts on the Actions run below."
    )
    Path(os.environ["OUTPUT"]).write_text("\n\n".join(sections) + "\n", encoding="utf-8")


def diff():
    base = os.environ["DIFF_BASE"]
    configs = os.environ["CONFIGURATIONS"]
    hosts = json.loads(Path(os.environ["HOSTS_JSON"]).read_text(encoding="utf-8"))
    prefix = os.environ["RESULT_PREFIX"]
    dix = Path(nix("build", "--no-link", "--print-out-paths", "--no-update-lock-file",
                   "--inputs-from", ".", "nixpkgs#dix").strip()) / "bin" / "dix"

    blocks = []
    if pr := os.getenv("DIFF_PR"):
        head = run("git", "rev-parse", "--verify", "HEAD").strip()
        blocks.append(f"PR #{pr} | base {base} | head {head}")
    for i, host in enumerate(hosts):
        label = f"{configs}.{host}"
        new = str(Path(f"{prefix}-{i}" if i else prefix).resolve())
        try:
            old_ref = f"git+file://{ROOT}?rev={base}#{label}.config.system.build.toplevel"
            old = nix("eval", "--raw", "--no-update-lock-file", f"{old_ref}.outPath").strip()
            if old != new:
                # Realising a store path directly substitutes from caches (even
                # for allowSubstitutes = false outputs); fall back to building
                # the derivation if `base` was skipped by paths-ignore.
                try:
                    nix("build", "--no-link", old)
                except subprocess.CalledProcessError:
                    nix("build", "--no-link", "--no-update-lock-file", old_ref)
            out = run(str(dix), "diff", "--color=never", "--full", old, new)
        except subprocess.CalledProcessError as exc:
            out = f"closure diff unavailable (exit {exc.returncode})"
        blocks.append(f"# {label}\n{out.rstrip()}")

    output = Path(os.environ["OUTPUT"])
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text("\n\n".join(blocks) + "\n", encoding="utf-8")


if __name__ == "__main__":
    {"render": render, "diff": diff}[sys.argv[1]]()
