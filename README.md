# Invoiceflow

A Next.js + Supabase invoice SaaS app with auth, client management, invoices, and payment tracking.

## Setup

### 1. Install dependencies
```bash
npm install
```

### 2. Create a Supabase project
Go to https://supabase.com, create a new project, and note your **Project URL** and **anon key** from Settings → API.

### 3. Run the database schema
In your Supabase dashboard, open the **SQL Editor** and paste the contents of `supabase-schema.sql`, then run it.

### 4. Configure environment variables
```bash
cp .env.example .env.local
```
Edit `.env.local` and fill in your Supabase URL and anon key.

### 5. Enable Email Auth in Supabase
Go to Authentication → Providers → Email and make sure it's enabled.
For development, disable "Confirm email" so you can sign up instantly.

### 6. Run the app
```bash
npm run dev
```
Open http://localhost:3000 — you'll be redirected to `/auth` to sign up.

---

## Project structure

```
invoiceflow/
├── app/
│   ├── auth/page.tsx          # Login / signup
│   ├── dashboard/
│   │   ├── layout.tsx         # Sidebar layout (auth-protected)
│   │   ├── page.tsx           # Dashboard overview
│   │   ├── invoices/
│   │   │   ├── page.tsx       # Invoice list
│   │   │   └── new/page.tsx   # Create invoice
│   │   ├── clients/page.tsx   # Client management
│   │   └── payments/page.tsx  # Payment tracking
├── components/
│   ├── Sidebar.tsx            # Nav sidebar with sign out
│   └── NewClientForm.tsx      # Modal form to add clients
├── lib/supabase/
│   ├── client.ts              # Browser Supabase client
│   └── server.ts              # Server Supabase client
├── middleware.ts              # Auth session refresh + route protection
├── types/database.ts          # TypeScript types
└── supabase-schema.sql        # Full DB schema with RLS policies
```

## Features
- **Auth** — Email/password signup and login via Supabase Auth
- **Route protection** — Middleware redirects unauthenticated users to `/auth`
- **Row-level security** — Each user only ever sees their own data
- **Invoices** — Create with line items, tax rate, auto-numbered; draft or send
- **Clients** — Add and manage clients, used when creating invoices
- **Payments** — Track collected, pending, and overdue amounts
- **Dashboard** — Revenue overview and recent invoice table
