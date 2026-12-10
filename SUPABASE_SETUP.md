# PaperCraft public workspace and shared question bank

The current website has no student or teacher login. Anyone who can open the site can enter the teacher workspace and use its paper-building tools. Papers and imported questions are saved in that browser's local storage.

Supabase remains connected for public shared question-bank reads. Since the teacher login was removed from the UI, this version does not publish imported questions to the shared bank; use a signed-in backend session before re-enabling shared writes.

## Supabase setup

1. `data/supabase-config.js` contains the public project URL and publishable key used for reading the shared bank.
2. In Supabase **SQL Editor**, run [`supabase/migrations/20261210_shared_question_bank.sql`](supabase/migrations/20261210_shared_question_bank.sql). It creates the shared question table, permits public reads, and revokes direct browser writes.
3. Never place a Supabase service-role key or teacher password in browser code.

## Local OCR service

PDF/image extraction still uses the separate FastAPI service described in [`README_PDF_IMPORT.md`](README_PDF_IMPORT.md). Start that API only when using OCR/Ollama features; browsing the site and building papers locally do not require teacher login.
