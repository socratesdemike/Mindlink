# Member directory keyset pagination

The member directory loads 30 profiles per request and uses the profile UUID as
an opaque keyset cursor. Queries sort by `id` ascending and request the next
page with `id > last_seen_id`; they fetch one extra row to determine whether
another page exists.

## Why UUID keyset pagination

Offset pagination becomes increasingly expensive at deep page numbers and can
shift results when rows are inserted or deleted between requests. Keyset
pagination avoids scanning and discarding all earlier rows and gives each
continuation request a deterministic boundary. The UUID is already the
profiles table primary key, so no schema migration is required.

The directory is ordered by UUID rather than alphabetically. This is
intentional: it avoids fragile compound cursor parsing for user-controlled
text fields and makes the continuation predicate unambiguous. Search still
matches full name, username, and biography.

## Concurrency safeguards

A monotonically increasing request version invalidates responses from older
searches. Connection-request refreshes use the same version guard so a delayed
response cannot overwrite the current search's connection state.

## Limits and verification

This change removes deep offset pagination from the member directory; it does
not prove a specific member capacity or global-scale latency. Validate with
multiple pages, rapid search changes, inserts/deletes during browsing, empty
results, and connection-request actions. Load testing against representative
data and infrastructure remains necessary.
