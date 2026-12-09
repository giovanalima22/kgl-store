-- =====================================================================
-- KGL STORE · VENDA PARCELADA DIRETO COM O CLIENTE (crediário / Pix parcelado)
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Pode rodar mais de uma vez.
--
-- Guarda a entrada, o aparelho dado na troca e cada parcela da venda, com vencimento e se já foi
-- paga. Cada parcela recebida entra no caixa no dia em que você recebe.
-- =====================================================================

create table if not exists public.sale_installments (
  id         uuid primary key default gen_random_uuid(),
  store_id   uuid not null,
  sale_id    uuid not null references public.sales(id) on delete cascade,
  numero     integer not null check (numero >= 0),      -- 0 = entrada/troca
  tipo       text not null default 'parcela',            -- entrada, troca ou parcela
  valor      numeric(12,2) not null check (valor > 0),
  vencimento date not null,
  pago       boolean not null default false,
  pago_em    date,
  created_at timestamptz not null default now(),
  created_by uuid
);
alter table public.sale_installments add column if not exists tipo text not null default 'parcela';
alter table public.sale_installments add column if not exists descricao text;
alter table public.sale_installments drop constraint if exists sale_installments_sale_id_numero_key;
create unique index if not exists sale_installments_unica on public.sale_installments (sale_id, tipo, numero);
create index if not exists sale_installments_venc on public.sale_installments (store_id, pago, vencimento);

-- liga o lançamento do caixa à parcela (para desfazer junto)
alter table public.cash_movements add column if not exists installment_id uuid;

alter table public.sale_installments enable row level security;
drop policy if exists "equipe da loja" on public.sale_installments;
create policy "equipe da loja" on public.sale_installments for all to authenticated
  using (public.kgl_membro(store_id)) with check (public.kgl_membro(store_id));
revoke all on public.sale_installments from anon;
grant select, insert, update, delete on public.sale_installments to authenticated;
