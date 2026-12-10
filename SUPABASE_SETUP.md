# Teacher access for PaperCraft

The student workspace is public and does not ask students to sign in. The teacher workspace uses Supabase Auth email/password and accepts only a user whose server-managed `app_metadata` contains `papercraft_role: "teacher"` (or `role: "teacher"`). The browser client is loaded from the Supabase JS v2 CDN in `index.html`.

## Configure the project

1. In Supabase, open **Project Settings → API** and copy the **Project URL** and **publishable key** (the older `anon` key is also accepted by Supabase).
2. Paste them into `data/supabase-config.js` as `url` and `publishableKey`.
3. In **Authentication → URL Configuration**, set the Site URL to the deployed PaperCraft URL. Add the local development URL to Redirect URLs, for example `http://localhost:8000/**`.
4. Enable email/password sign-in in **Authentication → Sign In / Providers** and disable public sign-ups. Create the single teacher account from the Supabase Dashboard or a trusted server-side Admin API. Set its password in Supabase Auth, then set the account's server-managed app metadata to `{"papercraft_role":"teacher"}`. Never put the password, service-role key, or Admin API in browser code or Git.
5. In **SQL Editor**, run [`supabase/migrations/20261210_shared_question_bank.sql`](supabase/migrations/20261210_shared_question_bank.sql). It creates the shared question table: students can read it without signing in, while RLS only permits teacher-role accounts to insert, edit, or delete questions.
6. Serve the app from an HTTP origin such as `http://localhost:8000` or your hosted domain. Avoid opening `index.html` as a `file://` URL because Supabase Auth redirects and browser storage require a normal site origin.

For a quick local static server with Python installed, run `python -m http.server 8000` from this project folder and open `http://localhost:8000`.

The publishable/anon key is intended for browser use; never place a Supabase secret or service-role key in `data/supabase-config.js`. The shared bank is public to read by design. Teacher writes are protected by database RLS using the signed `app_metadata` claim; hidden buttons or client-side route checks are not the security boundary.

## What the app does

- Students use the public PYQ and mock-test workspace without an account.
- Teachers sign in with `auth.signInWithPassword({ email, password })`.
- Only a user tagged by the Supabase administrator can open teacher routes; app metadata is signed by Supabase and cannot be set through the public client.
- Restore the Supabase session on page load and show the account email in the studio profile.
- Sign out with `auth.signOut()`.
- Keep student practice separate from teacher account access.

The browser check is a user-interface gate. Do not treat it as authorization for future private server data or paid features: protect those APIs and database rows with Supabase RLS and server-side role checks before adding them.
