# Private-message inbox pagination and read receipts

The private-message inbox loads 30 messages at a time in descending primary-key order. The next page uses the last message ID as a cursor rather than a fixed 100-message limit or offset pagination.

When a recipient loads an inbox page, the client marks unread messages on that page as read using the database's recipient-only `read_at` update permission. Sent messages show whether the recipient has read them.

## Limits and verification

- Messages remain visible only to their sender and recipient under RLS.
- Block-aware messaging rules remain enforced by the block-enforcement migration.
- The interface is a chronological inbox, not yet a conversation-thread UI.
- Test with two accounts: send a message, confirm it appears in both inboxes, open the recipient inbox and verify the sender sees the read receipt. Repeat after blocking to confirm access is denied.
