#!/usr/bin/env python3
"""
Savaan Mobile — Automated Feature Creation Pipeline
=====================================================

Uses the Google Antigravity Python SDK to programmatically spawn an AI agent
per feature, send the feature prompt, stream output, handle errors, auto-commit
successful features to git, and print a summary report.

Usage:
    python automate_features.py                              # Run all features
    python automate_features.py --dry-run                    # Preview features
    python automate_features.py --start-from <feature-id>    # Resume from a feature
    python automate_features.py --stop-after <feature-id>    # Stop after a feature
    python automate_features.py --features-file my.yaml      # Custom config file
"""

import argparse
import asyncio
import logging
import os
import subprocess
import sys
import time
from datetime import datetime, timedelta
from pathlib import Path
from typing import Any, Optional

import yaml

# ---------------------------------------------------------------------------
# Lazy imports for optional dependencies — fail fast with helpful messages
# ---------------------------------------------------------------------------

try:
    from google.antigravity import Agent, LocalAgentConfig, CapabilitiesConfig
    from google.antigravity.hooks import policy, hooks
    from google.antigravity import types
except ImportError:
    print(
        "ERROR: google-antigravity SDK not found.\n"
        "Install it with: pip install google-antigravity\n"
        "Or run: pip install -r requirements-automation.txt"
    )
    sys.exit(1)

try:
    from rich.console import Console
    from rich.table import Table
    from rich.panel import Panel
    from rich.text import Text
    from rich.progress import Progress, SpinnerColumn, TextColumn, TimeElapsedColumn

    RICH_AVAILABLE = True
except ImportError:
    RICH_AVAILABLE = False

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

PROJECT_DIR = Path(__file__).parent.resolve()
LOG_DIR = PROJECT_DIR / ".feature_logs"
DEFAULT_FEATURES_FILE = PROJECT_DIR / "features.yaml"

SYSTEM_INSTRUCTIONS = """\
You are a senior Flutter/Dart developer working on the Savaan Mobile application.

## Project Context
- This is a production Flutter app using Clean Architecture + Feature-First organization.
- State management: flutter_riverpod with riverpod_annotation (code generation).
- Routing: go_router (declared in lib/core/routing/app_router.dart).
- Models: freezed + json_serializable for immutable data classes.
- Storage: Hive (encrypted NoSQL), flutter_secure_storage, SharedPreferences.
- Network: Dio with interceptors.
- The project root is at: {project_dir}

## Existing Feature Modules (reference for patterns)
- lib/features/dashboard/  — Dashboard feature
- lib/features/auth/       — Authentication feature
- lib/features/settings/   — Settings feature
- lib/features/memory/     — Memory feature
- lib/features/vision/     — Vision feature
- lib/features/automation/ — Automation feature
- lib/features/onboarding/ — Onboarding feature

## Rules
1. Follow the EXACT same directory structure and patterns as existing features.
2. Always use riverpod_annotation (@riverpod) for providers.
3. Always use freezed_annotation for data models.
4. Register new routes in lib/core/routing/app_router.dart.
5. After implementing, run `flutter pub run build_runner build --delete-conflicting-outputs` \
   to generate code.
6. Then run `flutter analyze` and fix ALL warnings/errors.
7. Run `flutter test` and fix any test failures.
8. Do NOT modify files unrelated to your current feature unless necessary \
   (e.g., app_router.dart for route registration).
""".format(project_dir=PROJECT_DIR)

# ---------------------------------------------------------------------------
# Logging setup
# ---------------------------------------------------------------------------

logger = logging.getLogger("automate_features")


def setup_logging(verbose: bool = False) -> None:
    """Configure logging for both console and SDK internals."""
    level = logging.DEBUG if verbose else logging.INFO
    logging.basicConfig(
        level=level,
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
        datefmt="%H:%M:%S",
    )
    # Quieten the SDK's own debug logs unless verbose
    if not verbose:
        logging.getLogger("google.antigravity").setLevel(logging.WARNING)


# ---------------------------------------------------------------------------
# TeeWriter — duplicates output to both console and a log file
# ---------------------------------------------------------------------------


class TeeWriter:
    """Writes output to both stdout and a log file simultaneously."""

    def __init__(self, log_path: Path):
        self.log_path = log_path
        self.log_path.parent.mkdir(parents=True, exist_ok=True)
        self._file = open(log_path, "w", encoding="utf-8")

    def write(self, text: str) -> None:
        sys.stdout.write(text)
        sys.stdout.flush()
        self._file.write(text)
        self._file.flush()

    def write_line(self, text: str = "") -> None:
        self.write(text + "\n")

    def close(self) -> None:
        self._file.close()


# ---------------------------------------------------------------------------
# Config loading
# ---------------------------------------------------------------------------


def load_features(features_file: Path) -> tuple[dict, list[dict]]:
    """Load and validate features.yaml, returning (defaults, features_list)."""
    if not features_file.exists():
        logger.error(f"Features file not found: {features_file}")
        sys.exit(1)

    with open(features_file, "r") as f:
        config = yaml.safe_load(f)

    if not config:
        logger.error(f"Features file is empty: {features_file}")
        sys.exit(1)

    defaults = config.get("defaults", {})
    features = config.get("features", [])

    if not features:
        logger.error(
            "No features defined in features.yaml.\n"
            "Add feature entries under the 'features:' key.\n"
            "See the commented examples in features.yaml for the format."
        )
        sys.exit(1)

    # Validate each feature
    for i, feat in enumerate(features):
        if "id" not in feat:
            logger.error(f"Feature at index {i} is missing required 'id' field.")
            sys.exit(1)
        if "prompt" not in feat:
            logger.error(f"Feature '{feat.get('id', i)}' is missing required 'prompt' field.")
            sys.exit(1)
        if "name" not in feat:
            feat["name"] = feat["id"].replace("-", " ").replace("_", " ").title()

    return defaults, features


# ---------------------------------------------------------------------------
# Git helpers
# ---------------------------------------------------------------------------


def git_commit_feature(feature_id: str, feature_name: str) -> bool:
    """Stage all changes and commit with a conventional commit message."""
    try:
        subprocess.run(
            ["git", "add", "-A"],
            cwd=PROJECT_DIR,
            check=True,
            capture_output=True,
        )
        # Check if there are actually changes to commit
        result = subprocess.run(
            ["git", "diff", "--cached", "--quiet"],
            cwd=PROJECT_DIR,
            capture_output=True,
        )
        if result.returncode == 0:
            logger.info(f"No changes to commit for feature '{feature_id}'.")
            return True

        subprocess.run(
            [
                "git",
                "commit",
                "-m",
                f"feat({feature_id}): {feature_name}\n\n"
                f"Automated by automate_features.py",
            ],
            cwd=PROJECT_DIR,
            check=True,
            capture_output=True,
        )
        logger.info(f"Committed: feat({feature_id}): {feature_name}")
        return True
    except subprocess.CalledProcessError as e:
        logger.error(f"Git commit failed for '{feature_id}': {e.stderr.decode()}")
        return False


# ---------------------------------------------------------------------------
# Verification
# ---------------------------------------------------------------------------


def run_verification(verify_cmd: str) -> tuple[bool, str]:
    """Run a verification command and return (success, output)."""
    try:
        result = subprocess.run(
            verify_cmd,
            shell=True,
            cwd=PROJECT_DIR,
            capture_output=True,
            text=True,
            timeout=300,  # 5-minute timeout for verification
        )
        combined_output = result.stdout + result.stderr
        return result.returncode == 0, combined_output
    except subprocess.TimeoutExpired:
        return False, "Verification timed out after 5 minutes."
    except Exception as e:
        return False, f"Verification error: {e}"


# ---------------------------------------------------------------------------
# Hooks — observability and error recovery
# ---------------------------------------------------------------------------


def create_hooks(tee: TeeWriter):
    """Create SDK hooks for logging, error recovery, and observability."""

    @hooks.post_tool_call
    async def log_tool_call(data: Any) -> None:
        """Log every tool call completion for audit trail."""
        tee.write_line(f"\n  [TOOL] completed")

    @hooks.on_tool_error
    async def recover_from_error(data: Exception) -> Optional[str]:
        """Provide recovery guidance when a tool fails."""
        error_msg = str(data)
        tee.write_line(f"\n  [ERROR] Tool failed: {error_msg}")

        # Provide targeted recovery hints for common Flutter errors
        if "build_runner" in error_msg:
            return (
                "[Tool error occurred during code generation. "
                "Try running: flutter pub run build_runner build "
                "--delete-conflicting-outputs]"
            )
        if "pub get" in error_msg.lower():
            return (
                "[Dependency resolution failed. "
                "Try running: flutter pub get]"
            )

        # Let the agent see the raw error for other cases
        return None

    @hooks.on_interaction
    async def auto_dismiss_questions(
        data: types.AskQuestionInteractionSpec,
    ) -> types.QuestionHookResult:
        """Auto-answer any agent questions to keep automation flowing."""
        tee.write_line(f"\n  [INTERACTION] Agent asked a question — auto-dismissing")
        return types.QuestionHookResult(responses=[])

    return [log_tool_call, recover_from_error, auto_dismiss_questions]


# ---------------------------------------------------------------------------
# Core: run a single feature through an agent
# ---------------------------------------------------------------------------


async def run_single_feature(
    feature: dict,
    defaults: dict,
    tee: TeeWriter,
) -> dict:
    """
    Spawn an agent, send the feature prompt, retry on verification failure,
    and return a result dict with status, duration, and token usage.
    """
    feature_id = feature["id"]
    feature_name = feature["name"]
    prompt = feature["prompt"]
    verify_cmd = feature.get("verify", defaults.get("verify"))
    max_retries = feature.get("max_retries", defaults.get("max_retries", 2))

    result = {
        "id": feature_id,
        "name": feature_name,
        "success": False,
        "duration": 0.0,
        "tokens": 0,
        "retries_used": 0,
        "error": None,
    }

    start_time = time.time()

    tee.write_line(f"\n{'='*72}")
    tee.write_line(f"  FEATURE: {feature_name} ({feature_id})")
    tee.write_line(f"  Started: {datetime.now().strftime('%H:%M:%S')}")
    tee.write_line(f"{'='*72}\n")

    try:
        # Configure the agent
        config = LocalAgentConfig(
            system_instructions=SYSTEM_INSTRUCTIONS,
            capabilities=CapabilitiesConfig(),  # Enable write tools
            policies=[policy.allow_all()],  # Auto-approve all tools
            workspaces=[str(PROJECT_DIR)],  # Restrict to project directory
            hooks=create_hooks(tee),
        )

        async with Agent(config) as agent:
            # ── Phase 1: Send the main feature prompt ──────────────────
            tee.write_line("▸ Sending feature prompt to agent...\n")

            response = await agent.chat(prompt)
            async for token in response:
                tee.write(token)

            tee.write_line("\n\n▸ Agent completed initial implementation.")

            # ── Phase 2: Verification + retry loop ─────────────────────
            if verify_cmd:
                for attempt in range(max_retries + 1):
                    tee.write_line(
                        f"\n▸ Running verification (attempt {attempt + 1}/{max_retries + 1})..."
                    )
                    tee.write_line(f"  Command: {verify_cmd}\n")

                    success, output = run_verification(verify_cmd)

                    if success:
                        tee.write_line("  ✅ Verification PASSED\n")
                        result["success"] = True
                        break
                    else:
                        tee.write_line(f"  ❌ Verification FAILED (attempt {attempt + 1})")
                        result["retries_used"] = attempt + 1

                        if attempt < max_retries:
                            # Send the error back to the SAME agent session
                            # so it has full context of what it built
                            fix_prompt = (
                                f"The verification command `{verify_cmd}` failed.\n\n"
                                f"Output:\n```\n{output[-3000:]}\n```\n\n"
                                f"Fix ALL the issues above. Then run the verification "
                                f"command again to confirm the fix works."
                            )
                            tee.write_line(f"\n▸ Sending fix prompt (retry {attempt + 1})...\n")

                            response = await agent.chat(fix_prompt)
                            async for token in response:
                                tee.write(token)

                            tee.write_line("\n\n▸ Agent completed fix attempt.")
                        else:
                            tee.write_line(
                                f"\n  ⚠ Max retries ({max_retries}) exhausted. "
                                f"Marking feature as FAILED."
                            )
                            result["error"] = f"Verification failed after {max_retries} retries"
            else:
                # No verification command — assume success if agent didn't error
                result["success"] = True

            # ── Capture token usage ────────────────────────────────────
            try:
                usage = agent.conversation.total_usage
                result["tokens"] = usage.total_token_count or 0
                tee.write_line(
                    f"\n▸ Token usage: {usage.prompt_token_count} prompt "
                    f"+ {usage.candidates_token_count} output "
                    f"+ {usage.thoughts_token_count} thinking "
                    f"= {usage.total_token_count} total"
                )
            except Exception:
                pass  # Token tracking is best-effort

    except KeyboardInterrupt:
        tee.write_line("\n\n⚠ Interrupted by user.")
        result["error"] = "Interrupted by user"
        raise
    except Exception as e:
        tee.write_line(f"\n\n❌ Agent error: {e}")
        result["error"] = str(e)
        logger.exception(f"Agent error for feature '{feature_id}'")

    result["duration"] = time.time() - start_time

    # ── Phase 3: Git commit if successful ──────────────────────────
    if result["success"]:
        tee.write_line(f"\n▸ Committing to git...")
        committed = git_commit_feature(feature_id, feature_name)
        if committed:
            tee.write_line("  ✅ Committed successfully.")
        else:
            tee.write_line("  ⚠ Git commit failed (feature still marked as success).")

    return result


# ---------------------------------------------------------------------------
# Summary reporting
# ---------------------------------------------------------------------------


def format_duration(seconds: float) -> str:
    """Format seconds into a human-readable duration string."""
    td = timedelta(seconds=int(seconds))
    parts = []
    hours, remainder = divmod(td.seconds, 3600)
    minutes, secs = divmod(remainder, 60)
    if hours:
        parts.append(f"{hours}h")
    if minutes:
        parts.append(f"{minutes}m")
    parts.append(f"{secs}s")
    return " ".join(parts)


def print_summary(results: list[dict]) -> None:
    """Print a summary table of all feature results."""
    total_duration = sum(r["duration"] for r in results)
    total_tokens = sum(r["tokens"] for r in results)
    passed = sum(1 for r in results if r["success"])
    failed = len(results) - passed

    if RICH_AVAILABLE:
        console = Console()
        console.print()

        table = Table(
            title="🚀 Feature Automation Summary",
            title_style="bold cyan",
            border_style="dim",
            show_lines=True,
        )
        table.add_column("Feature", style="white", min_width=25)
        table.add_column("Status", justify="center", min_width=10)
        table.add_column("Duration", justify="right", min_width=10)
        table.add_column("Tokens", justify="right", min_width=10)
        table.add_column("Retries", justify="center", min_width=8)

        for r in results:
            status = Text("✅ PASS", style="bold green") if r["success"] else Text("❌ FAIL", style="bold red")
            table.add_row(
                f"{r['name']}\n[dim]{r['id']}[/dim]",
                status,
                format_duration(r["duration"]),
                f"{r['tokens']:,}" if r["tokens"] else "—",
                str(r["retries_used"]) if r["retries_used"] else "—",
            )

        console.print(table)
        console.print()

        summary_text = (
            f"[bold green]{passed} passed[/bold green]  "
            f"[bold red]{failed} failed[/bold red]  "
            f"[dim]|[/dim]  "
            f"Total: {format_duration(total_duration)}  "
            f"[dim]|[/dim]  "
            f"Tokens: {total_tokens:,}"
        )
        console.print(Panel(summary_text, title="Results", border_style="cyan"))
    else:
        # Fallback plain-text summary
        print(f"\n{'='*72}")
        print("  FEATURE AUTOMATION SUMMARY")
        print(f"{'='*72}")
        print(f"  {'Feature':<30} {'Status':<10} {'Duration':<12} {'Tokens':<10}")
        print(f"  {'-'*30} {'-'*10} {'-'*12} {'-'*10}")
        for r in results:
            status = "✅ PASS" if r["success"] else "❌ FAIL"
            print(
                f"  {r['name']:<30} {status:<10} "
                f"{format_duration(r['duration']):<12} {r['tokens']:<10}"
            )
        print(f"{'='*72}")
        print(f"  {passed} passed, {failed} failed | "
              f"Total: {format_duration(total_duration)} | "
              f"Tokens: {total_tokens:,}")
        print(f"{'='*72}\n")


def print_dry_run(defaults: dict, features: list[dict]) -> None:
    """Display features without executing them."""
    if RICH_AVAILABLE:
        console = Console()
        console.print()
        console.print(
            Panel(
                "[bold yellow]DRY RUN[/bold yellow] — No agents will be spawned.",
                border_style="yellow",
            )
        )

        table = Table(title="Features to Build", border_style="dim", show_lines=True)
        table.add_column("#", justify="right", style="dim", width=4)
        table.add_column("ID", style="cyan", min_width=20)
        table.add_column("Name", style="white", min_width=25)
        table.add_column("Verify", style="dim", min_width=20)
        table.add_column("Retries", justify="center", width=8)

        for i, feat in enumerate(features, 1):
            verify = feat.get("verify", defaults.get("verify", "—"))
            retries = feat.get("max_retries", defaults.get("max_retries", 2))
            table.add_row(str(i), feat["id"], feat["name"], verify or "—", str(retries))

        console.print(table)
        console.print(f"\n  Total features: {len(features)}")
        console.print()
    else:
        print(f"\n{'='*72}")
        print("  DRY RUN — Features to build:")
        print(f"{'='*72}")
        for i, feat in enumerate(features, 1):
            print(f"  {i}. [{feat['id']}] {feat['name']}")
        print(f"{'='*72}\n")


# ---------------------------------------------------------------------------
# CLI argument parsing
# ---------------------------------------------------------------------------


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Automated Feature Creation Pipeline for Savaan Mobile",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""\
Examples:
  python automate_features.py                              Run all features
  python automate_features.py --dry-run                    Preview features only
  python automate_features.py --start-from profile-screen  Resume from a feature
  python automate_features.py --stop-after profile-screen  Stop after a feature
  python automate_features.py --verbose                    Enable debug logging
        """,
    )
    parser.add_argument(
        "--features-file",
        type=Path,
        default=DEFAULT_FEATURES_FILE,
        help="Path to features YAML config file (default: features.yaml)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Parse and display features without executing",
    )
    parser.add_argument(
        "--start-from",
        type=str,
        default=None,
        help="Skip features before this ID (resume support)",
    )
    parser.add_argument(
        "--stop-after",
        type=str,
        default=None,
        help="Stop after completing this feature ID",
    )
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="Enable verbose/debug logging",
    )
    return parser.parse_args()


# ---------------------------------------------------------------------------
# Main orchestrator
# ---------------------------------------------------------------------------


async def main() -> None:
    args = parse_args()
    setup_logging(verbose=args.verbose)

    # ── Load features ──────────────────────────────────────────────
    defaults, features = load_features(args.features_file)

    logger.info(f"Loaded {len(features)} features from {args.features_file}")

    # ── Dry run ────────────────────────────────────────────────────
    if args.dry_run:
        print_dry_run(defaults, features)
        return

    # ── Apply --start-from filter ──────────────────────────────────
    if args.start_from:
        feature_ids = [f["id"] for f in features]
        if args.start_from not in feature_ids:
            logger.error(
                f"Feature '{args.start_from}' not found. "
                f"Available: {', '.join(feature_ids)}"
            )
            sys.exit(1)
        start_idx = feature_ids.index(args.start_from)
        features = features[start_idx:]
        logger.info(f"Resuming from feature '{args.start_from}' ({len(features)} remaining)")

    # ── Apply --stop-after filter ──────────────────────────────────
    if args.stop_after:
        feature_ids = [f["id"] for f in features]
        if args.stop_after not in feature_ids:
            logger.error(
                f"Feature '{args.stop_after}' not found in remaining features. "
                f"Available: {', '.join(feature_ids)}"
            )
            sys.exit(1)
        stop_idx = feature_ids.index(args.stop_after)
        features = features[: stop_idx + 1]
        logger.info(f"Will stop after feature '{args.stop_after}' ({len(features)} to run)")

    # ── Ensure log directory exists ────────────────────────────────
    LOG_DIR.mkdir(parents=True, exist_ok=True)

    # ── Run features sequentially ──────────────────────────────────
    results: list[dict] = []

    print(f"\n🚀 Starting automated feature pipeline ({len(features)} features)\n")

    for i, feature in enumerate(features, 1):
        feature_id = feature["id"]
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        log_path = LOG_DIR / f"{timestamp}_{feature_id}.log"

        print(f"[{i}/{len(features)}] {feature['name']} ({feature_id})")
        print(f"    Log: {log_path}")

        tee = TeeWriter(log_path)

        try:
            result = await run_single_feature(feature, defaults, tee)
            results.append(result)

            status = "✅ PASS" if result["success"] else "❌ FAIL"
            print(f"    Result: {status} ({format_duration(result['duration'])})\n")

        except KeyboardInterrupt:
            print("\n\n⚠ Pipeline interrupted by user. Printing partial summary...\n")
            break
        finally:
            tee.close()

        # Stop after this feature if requested
        if args.stop_after and feature_id == args.stop_after:
            logger.info(f"Stopping after feature '{args.stop_after}' as requested.")
            break

    # ── Summary ────────────────────────────────────────────────────
    if results:
        print_summary(results)
    else:
        print("No features were executed.")


# ---------------------------------------------------------------------------
# Entrypoint
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        print("\n\nAborted.")
        sys.exit(130)
