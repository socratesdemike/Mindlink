# MINDLINK

**Your people. Your potential.**

An independent community platform project founded by **Michael F. Otieno** and **Okechole Kehai**.

## Product vision

MINDLINK aims to help people discover useful connections, share knowledge and skills, showcase their talents, collaborate and find opportunities. The ambition is global; the engineering approach is human-first, privacy-conscious and evidence-led.

## Current prototype

The repository contains a static HTML/CSS/JavaScript web app with Supabase authentication and prototype modules for:
- Email registration, sign-in and password recovery.
- Member profiles and member discovery.
- A community feed with posts, likes and comments.
- Connection requests.
- Private direct messages with paginated inbox and read receipts.
- In-app notifications for connections, messages and post activity.
- An opportunities board for jobs, scholarships, projects, learning and collaboration with keyset pagination.
- A searchable knowledge library with member bookmarks.
- Public and private communities with membership approval and group discussions.
- Member skills and portfolio showcases in the discovery directory.

## Important status note

This is an early-stage prototype, not a finished production social network. The application database setup script is present in `supabase/setup.sql`; execution against the production Supabase project and live integration tests still require confirmation. Features must be tested with separate accounts, and security, moderation, privacy and operational controls must be reviewed before a public launch.

## Database setup

Review `supabase/setup.sql` in the Supabase SQL Editor before running it. Confirm the project and existing schema first. Never expose a Supabase service-role key in browser code. The browser may use the project's public publishable key only when Row Level Security and policies are correctly configured.

## Moderator setup

Moderator roles are stored in `public.moderator_roles` and cannot be assigned from the browser. After the database setup has been applied, a trusted project administrator must assign the initial moderator using the Supabase SQL Editor and the exact Auth user UUID:

```sql
insert into public.moderator_roles (user_id, role)
values ('<AUTH_USER_UUID>', 'admin')
on conflict (user_id) do update set role = excluded.role;
```

Replace the placeholder with the intended account UUID. Keep moderator access limited to trusted people and review it periodically. The restricted desk is `moderation.html`.

## Before production

- Confirm database schema and migrations against the live project.
- Test signup, email confirmation, sign-in, recovery and sign-out.
- Test profile updates, discovery, requests, posts, likes, comments and messaging using separate accounts.
- Review every Row Level Security policy and database grant, including the opportunities module.
- Run the static checks in GitHub Actions and complete two-account live integration tests.
- Verify reporting, blocking, moderator review, public-content removal and appeals after the database migration is applied.
- Test member data export and administrator-reviewed account deletion requests.
- Tune database-side starter rate limits and add edge-level bot/abuse controls, account restriction workflows and moderator operational coverage.
- Complete privacy, terms, data export/deletion and retention policies.
- Add automated tests, monitoring, backups, accessibility checks and incident response.
- Review performance, mobile behaviour and deployment configuration.

## Project ownership and contributions

The founding partners are **Michael F. Otieno** and **Okechole Kehai**. Contributions should be agreed in writing, including ownership, confidentiality, access and permitted use, before substantial work begins.

## Long-term architecture

The product principles, security baseline, launch quality gates and staged 20-year evolution plan are documented in [docs/architecture/long-term-architecture.md](docs/architecture/long-term-architecture.md). This is a direction-setting document, not a claim that future stages have already been built.

## Development branch

The latest reviewed foundation release has been merged into the default `main` branch. GitHub Actions static site checks passed for that release. This confirms repository checks only; it does not by itself prove that GitHub Pages has finished publishing or that Supabase-backed features work end to end.
