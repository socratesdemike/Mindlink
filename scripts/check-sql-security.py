#!/usr/bin/env python3
"""Static guardrails for SECURITY DEFINER functions in Supabase SQL files."""

from pathlib import Path
import re
import sys

FUNCTION_RE = re.compile(
    r"\\bcreate\\s+(?:or\\s+replace\\s+)?function\\s+"
    r"([a-zA-Z_][\\w$]*(?:\\.[a-zA-Z_][\\w$]*)?)\\s*\\([\\s\\S]*?\\bas\\s+(\\x24(?:[a-zA-Z_][\\w]*)?\\x24)",
    re.IGNORECASE,
)


def check_file(path: Path) -> list[str]:
    sql = path.read_text(encoding="utf-8")
    errors: list[str] = []
    for match in FUNCTION_RE.finditer(sql):
        header = match.group(0)
        if not re.search(r"\\bsecurity\\s+definer\\b", header, re.IGNORECASE):
            continue

        function_name = match.group(1)
        delimiter = match.group(2)
        if not re.search(r"\\bset\\s+search_path\\s*=\\s*''", header, re.IGNORECASE):
            errors.append(
                f"{path}: SECURITY DEFINER function {function_name} must set an empty search_path"
            )

        body_end = sql.find(delimiter, match.end())
        if body_end < 0:
            errors.append(
                f"{path}: could not find the end of SECURITY DEFINER function {function_name}"
            )
            continue

        following_sql = sql[body_end + len(delimiter) : body_end + len(delimiter) + 2000]
        revoke_pattern = (
            r"\\brevoke\\s+all\\s+on\\s+function\\s+"
            + re.escape(function_name)
            + r"\\s*\\("
        )
        if not re.search(revoke_pattern, following_sql, re.IGNORECASE):
            errors.append(
                f"{path}: SECURITY DEFINER function {function_name} must explicitly revoke default API/public execution"
            )

    return errors


def main() -> int:
    root = Path("supabase")
    paths = sorted(root.rglob("*.sql"))
    if not paths:
        print("No Supabase SQL files found.", file=sys.stderr)
        return 1

    errors = [error for path in paths for error in check_file(path)]
    if errors:
        print("\\n".join(errors), file=sys.stderr)
        return 1

    print(f"SECURITY DEFINER guardrails passed for {len(paths)} Supabase SQL files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
