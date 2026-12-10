# PaperCraft teacher access and shared question bank

Students can use the public PYQ and mock-test workspace without an account. Teachers use one email/password configured on the PaperCraft API. Supabase Auth is not used. Supabase remains the shared question-bank database: students can read it publicly, and teacher writes go through the authenticated API.

## Local setup

1. Copy `.env.example` to `.env` and set `PAPERCRAFT_TEACHER_EMAIL`, `PAPERCRAFT_TEACHER_PASSWORD`, and a random `PAPERCRAFT_AUTH_SECRET` of at least 32 characters. `.env` is ignored by Git.
2. To publish imported questions to the shared bank, set `PAPERCRAFT_SUPABASE_URL` and `PAPERCRAFT_SUPABASE_SERVICE_ROLE_KEY` in `.env`. Find these under Supabase **Project Settings → API**. Keep the service-role key out of browser files and Git.
3. In Supabase **SQL Editor**, run [`supabase/migrations/20261210_shared_question_bank.sql`](supabase/migrations/20261210_shared_question_bank.sql). This creates the shared table, allows public reads, and revokes direct browser writes.
4. Run the API from the project folder:

   ```powershell
   python -m uvicorn app:app --app-dir server --host 127.0.0.1 --port 8001
   ```

5. Serve the site at `http://localhost:8000` and open it in a browser.

## Public deployment

Set the teacher email, password, a strong auth secret, Supabase URL, and Supabase service-role key as environment variables on the API host. Set `PAPERCRAFT_WEB_ORIGINS` to the exact HTTPS site origin and set `data/app-config.js` to the deployed API's HTTPS URL. A static Vercel site alone cannot securely verify the teacher password; the API must also be deployed. Do not put secrets in `data/app-config.js`, `data/supabase-config.js`, or any other browser-delivered file.

## How access works

- The browser signs in to the PaperCraft API. The API compares the configured credentials and issues an HTTP-only signed session cookie.
- The browser asks the API to restore the session on page load and clears it when signing out.
- Student question-bank reads use the public Supabase publishable key. Teacher question-bank writes use the API and its server-only service-role key.
- Route hiding in JavaScript is only a user-interface behavior. The API checks the signed teacher session for protected operations.
