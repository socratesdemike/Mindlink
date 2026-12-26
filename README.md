# MINDLINK

**Connecting people, knowledge, talents and opportunities across the world.**

Founded by **Michael F. Otieno**.

## What is MINDLINK?
MINDLINK is an early-stage project concept for a platform intended to help people connect, share knowledge and skills, and discover opportunities.

## Current status
MINDLINK is at the concept and planning stage. The features and plans in this repository are proposals, not a finished or launched product.

## Goals
- Make it easier to discover useful connections.
- Support knowledge, skill and experience sharing.
- Improve access to learning, collaboration and opportunities.
- Build responsibly with community feedback.

## Principles
Respect users and their privacy; be transparent; design for accessibility; protect accounts and information; test with users before making promises.

## Contributing
Read [CONTRIBUTING.md](CONTRIBUTING.md) before proposing or submitting work. Agree in writing on ownership, confidentiality and permitted use before substantial work begins.

**Project founder:** Michael F. Otieno.


## Current prototype modules

- Supabase email registration, sign-in and password recovery.
- Member profiles and member discovery.
- Community feed with posts, likes and comments.
- Connection requests with accept/decline actions.
- Private direct messages (database setup required).

## Database setup

Open the Supabase project SQL Editor, review `supabase/setup.sql`, and run it to create the application tables and row-level security policies. This is a prototype setup script, not a substitute for a production security review. Never expose a Supabase service-role key in browser code.

## Before a public launch

Configure and test Supabase email confirmation and redirect URLs; verify database policies with separate test accounts; add reporting, blocking, moderation, spam/rate limiting, data export/deletion, privacy and terms pages, backups, monitoring, automated tests and accessibility checks. The public site should be treated as an early-stage prototype until these checks are complete.
