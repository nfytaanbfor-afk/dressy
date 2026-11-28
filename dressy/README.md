# DRESSY – Digital Recommendation and Smart Style for You

Next.js (App Router) + Supabase (Auth, Postgres, Storage) + Vercel.

## Setup
1. Jalankan `supabase/schema.sql` di Supabase (SQL Editor).
2. Salin `.env.example` menjadi `.env.local`, isi URL dan anon/publishable key Supabase.
3. `npm install` lalu `npm run dev`.

## Deploy
Import repo ke Vercel, isi environment variable `NEXT_PUBLIC_SUPABASE_URL` dan `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
Lalu set Site URL dan Redirect URLs di Supabase (Authentication > URL Configuration).

Jangan pernah commit `.env.local` atau service_role key.
