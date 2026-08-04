-- NexFam: autenticação e isolamento total dos dados por usuário
-- Execute este arquivo no SQL Editor do seu projeto Supabase.

create table if not exists public.user_finance_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_finance_data enable row level security;

drop policy if exists "NexFam ler dados próprios" on public.user_finance_data;
drop policy if exists "NexFam criar dados próprios" on public.user_finance_data;
drop policy if exists "NexFam atualizar dados próprios" on public.user_finance_data;
drop policy if exists "NexFam excluir dados próprios" on public.user_finance_data;

create policy "NexFam ler dados próprios"
on public.user_finance_data for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "NexFam criar dados próprios"
on public.user_finance_data for insert
to authenticated
with check ((select auth.uid()) = user_id);

create policy "NexFam atualizar dados próprios"
on public.user_finance_data for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "NexFam excluir dados próprios"
on public.user_finance_data for delete
to authenticated
using ((select auth.uid()) = user_id);

create index if not exists user_finance_data_user_id_idx
on public.user_finance_data using btree (user_id);

revoke all on table public.user_finance_data from anon;
grant select, insert, update, delete on table public.user_finance_data to authenticated;
