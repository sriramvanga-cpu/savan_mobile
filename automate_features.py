#!/usr/bin/env python3
"""
Savaan Mobile — Automated Feature Creation Pipeline (agy CLI backend)
======================================================================

Uses `agy -p --dangerously-skip-permissions` to run each feature prompt
non-interactively through your authenticated Google account — no API key needed,
no free-tier quota issues.

Prompts are written to a temp file and fed to agy via stdin to avoid shell
argument parsing issues with long/multiline prompts.

Usage:
    python automate_features.py                              # Run all features
    python automate_features.py --dry-run                    # Preview features
    python automate_features.py --start-from <feature-id>   # Resume from a feature
    python automate_features.py --stop-after  <feature-id>  # Stop after a feature
    python automate_features.py --features-file my.yaml     # Custom config file
    python automate_features.py --timeout 30m               # Per-feature timeout
"""

import argparse
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path

import yaml

# ---------------------------------------------------------------------------
# Optional: rich for pretty output
# ---------------------------------------------------------------------------

try:
    from rich.console import Console
    from rich.table import Table
    from rich.panel import Panel
    from rich.text import Text
    from rich.live import Live
    from rich.spinner import Spinner

    RICH = True
    console = Console()
except ImportError:
    RICH = False
    console = None

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

PROJECT_DIR       = Path(__file__).parent.resolve()
LOG_DIR           = PROJECT_DIR / ".feature_logs"
DEFAULT_FEATURES  = PROJECT_DIR / "features.yaml"
DEFAULT_TIMEOUT   = "20m"    # agy --print-timeout value per feature

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


def format_duration(seconds: float) -> str:
    td = timedelta(seconds=int(seconds))
    h, rem = divmod(td.seconds, 3600)
    m, s   = divmod(rem, 60)
    parts  = []
    if h: parts.append(f"{h}h")
    if m: parts.append(f"{m}m")
    parts.append(f"{s}s")
    return " ".join(parts)


def banner(text: str, width: int = 72) -> str:
    return f"\n{'='*width}\n  {text}\n{'='*width}\n"


# ---------------------------------------------------------------------------
# Config loading
# ---------------------------------------------------------------------------


def load_features(path: Path) -> tuple[dict, list[dict]]:
    if not path.exists():
        print(f"ERROR: Features file not found: {path}")
        sys.exit(1)

    with open(path) as f:
        config = yaml.safe_load(f)

    if not config:
        print(f"ERROR: {path} is empty.")
        sys.exit(1)

    defaults = config.get("defaults", {})
    features = config.get("features") or []

    if not features:
        print(
            "\n✨ No pending features defined in features.yaml.\n"
            "All previously defined features have been completed and verified!\n"
        )
        return defaults, []

    for i, feat in enumerate(features):
        if "id" not in feat:
            print(f"ERROR: Feature at index {i} missing 'id'.")
            sys.exit(1)
        if "prompt" not in feat:
            print(f"ERROR: Feature '{feat.get('id', i)}' missing 'prompt'.")
            sys.exit(1)
        feat.setdefault("name", feat["id"].replace("-", " ").replace("_", " ").title())

    return defaults, features


# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------


def git_commit(feature_id: str, feature_name: str) -> bool:
    try:
        subprocess.run(["git", "add", "-A"], cwd=PROJECT_DIR, check=True, capture_output=True)
        diff = subprocess.run(
            ["git", "diff", "--cached", "--quiet"], cwd=PROJECT_DIR, capture_output=True
        )
        if diff.returncode == 0:
            print("    (no git changes to commit)")
            return True
        subprocess.run(
            [
                "git", "commit", "-m",
                f"feat({feature_id}): {feature_name}\n\nAutomated by automate_features.py",
            ],
            cwd=PROJECT_DIR, check=True, capture_output=True,
        )
        print(f"    ✅ Committed: feat({feature_id}): {feature_name}")
        return True
    except subprocess.CalledProcessError as e:
        print(f"    ⚠ Git commit failed: {e.stderr.decode().strip()}")
        return False


# ---------------------------------------------------------------------------
# Verification
# ---------------------------------------------------------------------------


def run_verify(cmd: str) -> tuple[bool, str]:
    try:
        r = subprocess.run(
            cmd, shell=True, cwd=PROJECT_DIR,
            capture_output=True, text=True, timeout=300,
        )
        return r.returncode == 0, (r.stdout + r.stderr)
    except subprocess.TimeoutExpired:
        return False, "Verification timed out after 5 minutes."
    except Exception as e:
        return False, str(e)


# ---------------------------------------------------------------------------
# Core: run one feature via agy -p
# ---------------------------------------------------------------------------


def run_feature_via_agy(
    feature: dict,
    defaults: dict,
    log_path: Path,
    timeout: str,
) -> dict:
    """
    Runs a single feature through `agy -p --dangerously-skip-permissions`.
    Streams output live to console AND writes to log file.
    Retries verification failures by appending error context to the prompt.
    """
    feature_id   = feature["id"]
    feature_name = feature["name"]
    base_prompt  = feature["prompt"].strip()
    verify_cmd   = feature.get("verify", defaults.get("verify"))
    max_retries  = feature.get("max_retries", defaults.get("max_retries", 2))

    result = {
        "id":           feature_id,
        "name":         feature_name,
        "success":      False,
        "duration":     0.0,
        "retries_used": 0,
        "error":        None,
    }

    start = time.time()
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log_file = open(log_path, "w", encoding="utf-8")

    def tee(text: str) -> None:
        sys.stdout.write(text)
        sys.stdout.flush()
        log_file.write(text)
        log_file.flush()

    tee(banner(f"FEATURE: {feature_name}  ({feature_id})"))
    tee(f"  Started : {datetime.now().strftime('%H:%M:%S')}\n")
    tee(f"  Log     : {log_path}\n")
    tee(f"  Timeout : {timeout}\n\n")

    current_prompt = base_prompt

    try:
        # ── agy run loop (initial + retry on verify failure) ──────────────
        for attempt in range(max_retries + 1):
            label = "initial" if attempt == 0 else f"fix attempt {attempt}"
            tee(f"\n▸ Running agy ({label})...\n\n")

            cmd = [
                "agy",
                "--dangerously-skip-permissions",
                "--add-dir", str(PROJECT_DIR),
                "--print-timeout", timeout,
                "--print",
                current_prompt,
            ]

            proc = subprocess.Popen(
                cmd,
                cwd=PROJECT_DIR,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,
            )

            # Stream output line-by-line
            for line in proc.stdout:
                tee(line)

            proc.wait()

            if proc.returncode not in (0, None):
                result["error"] = f"agy exited with code {proc.returncode}"
                tee(f"\n❌ agy exited with code {proc.returncode}\n")
                break

            # ── Verification ──────────────────────────────────────────────
            if not verify_cmd:
                result["success"] = True
                break

            tee(f"\n▸ Verifying: {verify_cmd}\n")
            ok, output = run_verify(verify_cmd)

            if ok:
                tee("  ✅ Verification PASSED\n")
                result["success"] = True
                break
            else:
                result["retries_used"] = attempt + 1
                tee(f"  ❌ Verification FAILED (attempt {attempt + 1}/{max_retries + 1})\n")
                tee(f"  Output tail:\n{output[-2000:]}\n")

                if attempt < max_retries:
                    # Build a follow-up prompt with the error embedded
                    current_prompt = (
                        f"You previously implemented '{feature_name}' in this Flutter project.\n"
                        f"The verification command `{verify_cmd}` failed with:\n\n"
                        f"```\n{output[-3000:]}\n```\n\n"
                        f"Fix ALL the issues above so that `{verify_cmd}` passes with zero errors."
                    )
                else:
                    result["error"] = f"Verification failed after {max_retries} retries"

        # ── Git commit if success (while log_file is still open) ──────
        if result["success"]:
            tee("\n▸ Committing to git...\n")
            git_commit(feature_id, feature_name)

    except KeyboardInterrupt:
        tee("\n⚠ Interrupted.\n")
        result["error"] = "Interrupted"
        raise
    except Exception as e:
        tee(f"\n❌ Unexpected error: {e}\n")
        result["error"] = str(e)
    finally:
        result["duration"] = time.time() - start
        log_file.close()

    return result


# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------


def print_summary(results: list[dict]) -> None:
    passed   = sum(1 for r in results if r["success"])
    failed   = len(results) - passed
    total_t  = sum(r["duration"] for r in results)

    if RICH:
        table = Table(
            title="🚀 Feature Automation Summary",
            title_style="bold cyan",
            border_style="dim",
            show_lines=True,
        )
        table.add_column("Feature",  style="white",  min_width=26)
        table.add_column("Status",   justify="center", min_width=10)
        table.add_column("Duration", justify="right",  min_width=10)
        table.add_column("Retries",  justify="center", min_width=8)

        for r in results:
            status = (
                Text("✅ PASS", style="bold green")
                if r["success"]
                else Text("❌ FAIL", style="bold red")
            )
            table.add_row(
                f"{r['name']}\n[dim]{r['id']}[/dim]",
                status,
                format_duration(r["duration"]),
                str(r["retries_used"]) if r["retries_used"] else "—",
            )

        console.print()
        console.print(table)
        console.print()
        console.print(
            Panel(
                f"[bold green]{passed} passed[/bold green]  "
                f"[bold red]{failed} failed[/bold red]  "
                f"[dim]|[/dim]  Total: {format_duration(total_t)}",
                title="Results",
                border_style="cyan",
            )
        )
    else:
        print(banner("SUMMARY"))
        print(f"  {'Feature':<30} {'Status':<10} {'Duration'}")
        print(f"  {'-'*30} {'-'*10} {'-'*10}")
        for r in results:
            status = "✅ PASS" if r["success"] else "❌ FAIL"
            print(f"  {r['name']:<30} {status:<10} {format_duration(r['duration'])}")
        print(f"\n  {passed} passed, {failed} failed | Total: {format_duration(total_t)}\n")


def print_dry_run(defaults: dict, features: list[dict]) -> None:
    if RICH:
        table = Table(title="Features to Build (DRY RUN)", border_style="yellow", show_lines=True)
        table.add_column("#",       justify="right", width=4,  style="dim")
        table.add_column("ID",      style="cyan",    min_width=24)
        table.add_column("Name",    style="white",   min_width=26)
        table.add_column("Verify",  style="dim",     min_width=20)
        table.add_column("Retries", justify="center", width=8)

        for i, f in enumerate(features, 1):
            v = f.get("verify", defaults.get("verify", "—")) or "—"
            r = str(f.get("max_retries", defaults.get("max_retries", 2)))
            table.add_row(str(i), f["id"], f["name"], v, r)

        console.print()
        console.print(table)
        console.print(f"\n  Total: {len(features)} features\n")
    else:
        print(banner("DRY RUN — Features to build"))
        for i, f in enumerate(features, 1):
            print(f"  {i}. [{f['id']}] {f['name']}")
        print()


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------


def parse_args() -> argparse.Namespace:
    p = argparse.ArgumentParser(
        description="Automated Feature Pipeline for Savaan Mobile (agy CLI backend)",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""\
Examples:
  python automate_features.py
  python automate_features.py --dry-run
  python automate_features.py --start-from dashboard-safe-area
  python automate_features.py --timeout 30m
        """,
    )
    p.add_argument("--features-file", type=Path, default=DEFAULT_FEATURES,
                   help="Path to features YAML (default: features.yaml)")
    p.add_argument("--dry-run",       action="store_true",
                   help="Preview features without running")
    p.add_argument("--start-from",   type=str, default=None,
                   help="Skip features before this ID")
    p.add_argument("--stop-after",   type=str, default=None,
                   help="Stop after this feature ID")
    p.add_argument("--timeout",      type=str, default=DEFAULT_TIMEOUT,
                   help=f"Per-feature agy timeout (default: {DEFAULT_TIMEOUT})")
    return p.parse_args()


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------


def main() -> None:
    args = parse_args()

    # Check agy is on PATH
    if subprocess.run(["which", "agy"], capture_output=True).returncode != 0:
        print("ERROR: 'agy' not found on PATH. Make sure the Antigravity CLI is installed.")
        sys.exit(1)

    defaults, features = load_features(args.features_file)
    if not features:
        return

    if args.dry_run:
        print_dry_run(defaults, features)
        return

    # Apply --start-from
    if args.start_from:
        ids = [f["id"] for f in features]
        if args.start_from not in ids:
            print(f"ERROR: Feature '{args.start_from}' not found. Available: {', '.join(ids)}")
            sys.exit(1)
        features = features[ids.index(args.start_from):]
        print(f"Resuming from '{args.start_from}' ({len(features)} features remaining)\n")

    # Apply --stop-after
    if args.stop_after:
        ids = [f["id"] for f in features]
        if args.stop_after not in ids:
            print(f"ERROR: Feature '{args.stop_after}' not found.")
            sys.exit(1)
        features = features[: ids.index(args.stop_after) + 1]

    print(f"\n🚀 Starting pipeline — {len(features)} feature(s) via `agy -p`\n")

    results: list[dict] = []

    for i, feature in enumerate(features, 1):
        ts       = datetime.now().strftime("%Y%m%d_%H%M%S")
        log_path = LOG_DIR / f"{ts}_{feature['id']}.log"

        print(f"[{i}/{len(features)}] {feature['name']}  ({feature['id']})")

        try:
            r = run_feature_via_agy(feature, defaults, log_path, args.timeout)
            results.append(r)

            status = "✅ PASS" if r["success"] else "❌ FAIL"
            print(f"\n    Result: {status}  ({format_duration(r['duration'])})\n")

        except KeyboardInterrupt:
            print("\n⚠ Aborted. Partial summary:\n")
            break

        if args.stop_after and feature["id"] == args.stop_after:
            break

    if results:
        print_summary(results)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nAborted.")
        sys.exit(130)
