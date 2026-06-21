-- =============================================
-- INVOICEFLOW — SUPABASE SCHEMA
-- Run this in your Supabase SQL editor
-- =============================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- =============================================
-- CLIENTS
-- =============================================
create table clients (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  email text not null,
  company text,
  phone text,
  address text,
  created_at timestamptz default now()
);

alter table clients enable row level security;
create policy "Users manage own clients"
  on clients for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- =============================================
-- INVOICES
-- =============================================
create table invoices (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references auth.users(id) on delete cascade not null,
  client_id uuid references clients(id) on delete set null,
  invoice_number text not null,
  status text not null default 'draft' check (status in ('draft','pending','paid','overdue')),
  issue_date date not null default current_date,
  due_date date not null,
  notes text,
  subtotal numeric(12,2) not null default 0,
  tax_rate numeric(5,2) not null default 0,
  total numeric(12,2) not null default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table invoices enable row level security;
create policy "Users manage own invoices"
  on invoices for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- =============================================
-- LINE ITEMS
-- =============================================
create table line_items (
  id uuid primary key default uuid_generate_v4(),
  invoice_id uuid references invoices(id) on delete cascade not null,
  description text not null,
  quantity numeric(10,2) not null default 1,
  rate numeric(12,2) not null default 0,
  amount numeric(12,2) generated always as (quantity * rate) stored
);

alter table line_items enable row level security;
create policy "Users manage own line items"
  on line_items for all
  using (
    exists (
      select 1 from invoices
      where invoices.id = line_items.invoice_id
        and invoices.user_id = auth.uid()
    )
  );

-- =============================================
-- PAYMENTS
-- =============================================
create table payments (
  id uuid primary key default uuid_generate_v4(),
  invoice_id uuid references invoices(id) on delete cascade not null,
  user_id uuid references auth.users(id) on delete cascade not null,
  amount numeric(12,2) not null,
  paid_on date not null default current_date,
  method text check (method in ('bank_transfer','card','cash','other')),
  notes text,
  created_at timestamptz default now()
);

alter table payments enable row level security;
create policy "Users manage own payments"
  on payments for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- =============================================
-- AUTO-UPDATE updated_at ON INVOICES
-- =============================================
create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger invoices_updated_at
  before update on invoices
  for each row execute function update_updated_at();

-- =============================================
-- HELPFUL VIEW: invoices with client name
-- =============================================
create view invoices_with_client as
  select
    i.*,
    c.name as client_name,
    c.email as client_email
  from invoices i
  left join clients c on c.id = i.client_id;
