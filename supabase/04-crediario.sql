-- =====================================================================
-- KGL STORE · VENDA PARCELADA DIRETO COM O CLIENTE + APARELHO NA TROCA
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Pode rodar mais de uma vez.
--
-- Cria a tabela kgl_parcelas: troca, entrada e cada parcela da venda,
-- com vencimento e se já foi paga. Cada parcela recebida entra no
-- caixa no dia em que você recebe.
-- (Não mexe em nenhuma tabela que já exista no seu banco.)
-- =====================================================================

create table if not exists public.kgl_parcelas (
  id         uuid primary key default gen_random_uuid(),
  store_id   uuid not null,
  sale_id    uuid not null references public.sales(id) on delete cascade,
  tipo       text not null default 'parcela' check (tipo in ('troca','entrada','parcela')),
  numero     integer not null default 0 check (numero >= 0),
  descricao  text,
  valor      numeric(12,2) not null check (valor > 0),
  vencimento date not null,
  pago       boolean not null default false,
  pago_em    date,
  created_at timestamptz not null default now(),
  created_by uuid,
  unique (sale_id, tipo, numero)
);
create index if not exists kgl_parcelas_venc on public.kgl_parcelas (store_id, pago, vencimento);

-- liga o lançamento do caixa à parcela (para desfazer junto)
alter table public.cash_movements add column if not exists parcela_id uuid;

alter table public.kgl_parcelas enable row level security;
drop policy if exists "equipe da loja" on public.kgl_parcelas;
create policy "equipe da loja" on public.kgl_parcelas for all to authenticated
  using (public.kgl_membro(store_id)) with check (public.kgl_membro(store_id));
revoke all on public.kgl_parcelas from anon;
grant select, insert, update, delete on public.kgl_parcelas to authenticated;
