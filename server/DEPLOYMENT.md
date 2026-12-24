# Fandoqi parent accounts, staging and release gates

- Dedicated DB, signing secret, Auth and PostgREST, separate from NichMarket.
- Existing SMTP transport only is reused. No existing user row, credential, app JWT or data is copied.
- Stage privately via `./stage-local.sh`. Public signup is disabled and services listen on loopback. The stage script checks Auth and PostgREST with two synthetic parents using real local JWTs and cleans them up. Do not expose before testing real email and disk reserve. Before opening public signup, use adequate dedicated storage (backup payloads can grow); a nearly full root disk is not sufficient for unlimited new families.
- Public account origin: `https://parsa-apps.ir/fandoqi-account/`; API prefix `https://parsa-apps.ir/fandoqi-api`. Install static web assets including **only** the generated public anon config. Never publish .env or service key.
- Review Nginx snippet with current HTTPS config and use an atomic backup + nginx -t + rollback. Update only the Fandoqi .env to public API_EXTERNAL_URL, SITE_URL, and verify path after testing a real email link; keep signup disabled until release checks.
- Build with `--dart-define=FANDOQI_PARENT_ANON_KEY=<public anon JWT>`. The card is absent if no valid anon role is configured. Test Android cold/warm return from email confirmation without transmitting auth tokens. Actual sign-up, confirmation, login, reset, logout, and account deletion need real testing. Test backup/restore and deny cross-user/anonymous backup access.
- Backups are explicit, not automatic: encrypted with AES-256-GCM and a separate parent passphrase, PBKDF2-SHA256 600k iterations. PIN, purchases and parent restrictions never restore from cloud. Protect local server disk, rotate and retain verified private database backups before public signup.
- Do not use shared production credentials, temporary login codes, or incomplete APKs in public listings.
