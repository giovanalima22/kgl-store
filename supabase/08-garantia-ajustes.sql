-- =====================================================================
-- KGL STORE · CAIXA DA GARANTIA + AJUSTES DE CAIXA E LUCRO
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Rode depois dos scripts 1 a 7. Pode rodar mais de uma vez.
--
--   kgl_garantia  movimentos do caixa da garantia:
--     entrada    = dinheiro que já estava separado (saldo inicial)
--     reserva    = passou do caixa da loja para a garantia
--     uso        = gasto coberto pela garantia (peça, conserto, troca)
--     liberacao  = voltou da garantia para o caixa da loja
--   kgl_ajustes   correções manuais do lucro acumulado, com motivo
--   (ajustes do dinheiro em caixa ficam em cash_movements,
--    categoria "Ajuste de caixa")
-- =====================================================================

create table if not exists public.kgl_garantia (
  id               uuid primary key default gen_random_uuid(),
  store_id         uuid not null,
  tipo             text not null check (tipo in ('entrada', 'reserva', 'uso', 'liberacao')),
  valor            numeric(12,2) not null check (valor > 0),
  data             date not null default current_date,
  descricao        text,
  sale_id          uuid references public.sales(id) on delete set null,
  cash_movement_id uuid,
  created_at       timestamptz not null default now(),
  created_by       uuid
);
create index if not exists kgl_garantia_loja on public.kgl_garantia (store_id, data);

alter table public.kgl_garantia enable row level security;
drop policy if exists "equipe da loja" on public.kgl_garantia;
create policy "equipe da loja" on public.kgl_garantia for all to authenticated
  using (public.kgl_membro(store_id)) with check (public.kgl_membro(store_id));
revoke all on public.kgl_garantia from anon;
grant select, insert, update, delete on public.kgl_garantia to authenticated;

create table if not exists public.kgl_ajustes (
  id         uuid primary key default gen_random_uuid(),
  store_id   uuid not null,
  tipo       text not null default 'lucro' check (tipo in ('lucro')),
  valor      numeric(12,2) not null,          -- positivo soma, negativo diminui
  motivo     text not null,
  data       date not null default current_date,
  created_at timestamptz not null default now(),
  created_by uuid
);
create index if not exists kgl_ajustes_loja on public.kgl_ajustes (store_id, data);

alter table public.kgl_ajustes enable row level security;
drop policy if exists "equipe da loja" on public.kgl_ajustes;
create policy "equipe da loja" on public.kgl_ajustes for all to authenticated
  using (public.kgl_membro(store_id)) with check (public.kgl_membro(store_id));
revoke all on public.kgl_ajustes from anon;
grant select, insert, update, delete on public.kgl_ajustes to authenticated;
