#!/usr/bin/env python3
"""Dependency-free checks for MINDLINK's static website."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit
import sys

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    "index.html", "about.html", "auth.html", "dashboard.html",
    "feed.html", "members.html", "messages.html", "opportunities.html",
    "privacy.html", "terms.html", "community-guidelines.html", "safety.html", "moderation.html", "privacy-center.html", "styles.css",
    "auth.js", "script.js",
]

class References(HTMLParser):
    def __init__(self):
        super().__init__()
        self.targets = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        for key in ("href", "src"):
            value = attrs.get(key, "")
            if value:
                self.targets.append(value)

def main():
    errors = []
    for name in REQUIRED:
        if not (ROOT / name).is_file():
            errors.append(f"Missing required project file: {name}")

    for page in sorted(ROOT.glob("*.html")):
        parser = References()
        try:
            parser.feed(page.read_text(encoding="utf-8"))
        except (OSError, UnicodeError) as exc:
            errors.append(f"Cannot read {page.name}: {exc}")
            continue

        for raw in parser.targets:
            value = raw.strip()
            if not value or value.startswith(("#", "data:", "mailto:", "tel:", "javascript:")):
                continue
            parsed = urlsplit(value)
            if parsed.scheme or parsed.netloc:
                continue
            target = (page.parent / parsed.path).resolve()
            try:
                target.relative_to(ROOT.resolve())
            except ValueError:
                errors.append(f"{page.name}: local reference escapes project: {value}")
                continue
            if not target.exists():
                errors.append(f"{page.name}: missing local reference: {value}")

    # A browser-facing project must never contain privileged Supabase credentials.
    browser_sources = [*ROOT.rglob("*.js"), *ROOT.rglob("*.html")]
    for source in browser_sources:
        if any(part in {".git", "node_modules", ".venv"} for part in source.parts):
            continue
        content = source.read_text(encoding="utf-8", errors="replace").lower()
        if any(marker in content for marker in ("service_role", "secret_key", "sb_secret_")):
            errors.append(f"{source.relative_to(ROOT)}: possible privileged secret reference; inspect before release")

    # Authentication page/script contract.
    auth_html = (ROOT / "auth.html").read_text(encoding="utf-8") if (ROOT / "auth.html").is_file() else ""
    auth_js = (ROOT / "auth.js").read_text(encoding="utf-8") if (ROOT / "auth.js").is_file() else ""
    for form_id in ("signup-form", "login-form", "reset-form", "new-password-form"):
        if f'id="{form_id}"' not in auth_html:
            errors.append(f"Authentication page is missing form: {form_id}")
    for field_id in ("name", "email", "password", "login-email", "login-password", "reset-email", "new-password"):
        if f'id="{field_id}"' not in auth_html:
            errors.append(f"Authentication page is missing field: {field_id}")
    if "window.supabase?.createClient" not in auth_js:
        errors.append("Authentication script must handle an unavailable Supabase SDK")
    if "data?.session" not in auth_js:
        errors.append("Signup must handle projects where email confirmation is disabled")

    # Dashboard must fail safely if its browser SDK or network is unavailable.
    dashboard = (ROOT / "dashboard.html").read_text(encoding="utf-8") if (ROOT / "dashboard.html").is_file() else ""
    for marker in ("window.supabase?.createClient", "if (!db)", "Could not load your account", "Could not save your profile"):
        if marker not in dashboard:
            errors.append(f"Dashboard resilience check missing: {marker}")

    # Static database guardrails; live migration and two-account tests are separate.
    sql_path = ROOT / "supabase" / "setup.sql"
    if not sql_path.is_file():
        errors.append("Missing Supabase setup script: supabase/setup.sql")
    else:
        sql = sql_path.read_text(encoding="utf-8").lower()
        for table in ("profiles", "posts", "post_likes", "post_comments", "connection_requests", "messages", "opportunities", "member_blocks", "content_reports", "moderator_roles", "report_appeals", "moderation_actions", "moderation_notices", "account_deletion_requests"):
            if f"create table if not exists public.{table}" not in sql:
                errors.append(f"Supabase setup is missing table definition: {table}")
            if f"alter table public.{table} enable row level security" not in sql:
                errors.append(f"Row Level Security is not explicitly enabled for: {table}")
        for required_policy in (
            "signed-in members can view profiles", "users can create their own profile",
            "users can update their own profile", "signed-in members can read posts",
            "members can publish their own posts", "members can delete their own posts",
            "signed-in members can read likes", "members can like posts",
            "members can remove own likes", "signed-in members can read comments",
            "members can comment as themselves", "members can delete own comments",
            "members can send connection requests", "participants can read their messages",
            "members can send messages as themselves", "recipients can mark messages as read",
            "members can view their own connection requests", "recipients can respond to requests",
            "requesters can retry declined requests", "members can view open opportunities and their own",
            "members can publish opportunities as themselves", "owners can update their opportunities",
            "owners can delete their opportunities", "members can view their own blocks",
            "members can block other members", "members can unblock members",
            "members can submit reports as themselves", "members can view their own reports",
            "moderators can update reports", "members can appeal reports against themselves",
            "members and moderators can view appeals", "moderators can review appeals",
            "moderators can record moderation actions", "moderators can send moderation notices",
            "members can submit deletion requests", "members and admins can view deletion requests",
            "admins can review deletion requests",
        ):
            if required_policy not in sql:
                errors.append(f"Missing expected database policy: {required_policy}")
        if "revoke all on public.profiles, public.posts, public.post_likes," not in sql or "public.post_comments, public.connection_requests from anon" not in sql:
            errors.append("Anonymous access is not explicitly revoked from core community tables")
        if "revoke all on public.opportunities from anon" not in sql:
            errors.append("Anonymous access is not explicitly revoked from opportunities")
        if "revoke all on public.messages from anon" not in sql:
            errors.append("Anonymous access is not explicitly revoked from private messages")
        if "revoke all on public.member_blocks from anon" not in sql or "revoke all on public.content_reports from anon" not in sql:
            errors.append("Anonymous access is not explicitly revoked from member safety tables")
        if "public.is_blocked_pair(auth.uid(), id)" not in sql or "public.is_blocked_pair(sender_id, recipient_id)" not in sql:
            errors.append("Block-aware database access rules are missing")
        if "profiles_username_format" not in sql or "profiles_avatar_https" not in sql:
            errors.append("Profile username and HTTPS avatar constraints are missing")
        if "grant update (read_at) on public.messages to authenticated" not in sql:
            errors.append("Message updates are not restricted to the read_at column")
        if "create or replace function public.is_mindlink_admin" not in sql:
            errors.append("Administrator authorization helper is missing")
        if "account_deletion_one_pending_idx" not in sql:
            errors.append("Duplicate pending deletion requests are not prevented")
        if "create or replace function public.is_mindlink_moderator" not in sql:
            errors.append("Moderator authorization helper is missing")
        if "revoke all on public.moderator_roles from public, anon, authenticated" not in sql:
            errors.append("Moderator role table is not protected from client-side role changes")
        if "revoke insert on public.content_reports from authenticated" not in sql or "grant insert (reporter_id, target_type, target_id, reason, details)" not in sql:
            errors.append("Report submission grants must restrict member-controlled columns")
        if "revoke insert on public.report_appeals from authenticated" not in sql:
            errors.append("Appeal submission grants must restrict member-controlled columns")
        if "create or replace function public.can_appeal_report" not in sql or "public.can_appeal_report(report_id)" not in sql:
            errors.append("Appeal eligibility must be checked without bypassing member report privacy")
        if "create or replace function public.can_review_appeal" not in sql or "public.can_review_appeal(id)" not in sql:
            errors.append("Appeals must require an independent moderator review")
        if "create or replace function public.set_reported_member_from_target" not in sql or "content_reports_set_target_member" not in sql:
            errors.append("Reported member identity must be derived from the referenced record")
        if "revoke insert on public.moderation_notices from authenticated" not in sql:
            errors.append("Moderation notice writes must be restricted to approved fields")
        if "create or replace function public.is_blocked_pair" not in sql:
            errors.append("Block-pair security helper is missing")
        if "on public.messages for select to authenticated using (true)" in sql:
            errors.append("Private messages must not have a broad authenticated SELECT policy")


    moderation_page = (ROOT / "moderation.html").read_text(encoding="utf-8") if (ROOT / "moderation.html").is_file() else ""
    for marker in ("is_mindlink_moderator", "is_mindlink_admin", "content_reports", "report_appeals", "moderation_actions", "moderation_notices", "account_deletion_requests"):
        if marker not in moderation_page:
            errors.append(f"Moderation desk is missing required workflow: {marker}")

    privacy_center = (ROOT / "privacy-center.html").read_text(encoding="utf-8") if (ROOT / "privacy-center.html").is_file() else ""
    for marker in ("Prepare my data export", "account_deletion_requests", "Submit deletion request"):
        if marker not in privacy_center:
            errors.append(f"Privacy centre is missing required feature: {marker}")

    safety_page = (ROOT / "safety.html").read_text(encoding="utf-8") if (ROOT / "safety.html").is_file() else ""
    if "appeal-form" not in safety_page or "moderation-notices" not in safety_page:
        errors.append("Safety centre is missing appeal submission or moderation notice display")

    if errors:
        print("MINDLINK quality checks FAILED:")
        for error in errors:
            print(f" - {error}")
        return 1
    print("MINDLINK quality checks passed: required files and local references are present.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
