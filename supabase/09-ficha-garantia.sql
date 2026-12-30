-- KGL Gestão · script 9 completo: cria o caixa da garantia e os ajustes (script 8)
-- e já adiciona a ficha da garantia. Pode rodar mais de uma vez.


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


alter table public.kgl_garantia
  add column if not exists problema text,
  add column if not exists causa text,
  add column if not exists solucao text,
  add column if not exists local text,
  add column if not exists responsabilidade text,
  add column if not exists aprendizado text;

do $$
begin
  alter table public.kgl_garantia
    add constraint kgl_garantia_responsabilidade_chk
    check (responsabilidade is null or responsabilidade in ('loja', 'aparelho', 'cliente', 'fornecedor'));
exception when duplicate_object then null;
end $$;

comment on column public.kgl_garantia.problema is 'Problema relatado pelo cliente';
comment on column public.kgl_garantia.causa is 'O que causou o problema';
comment on column public.kgl_garantia.solucao is 'O que foi feito (reparo, troca, devolução)';
comment on column public.kgl_garantia.local is 'Onde foi feito (assistência, loja, fornecedor)';
comment on column public.kgl_garantia.responsabilidade is 'loja, aparelho, cliente ou fornecedor';
comment on column public.kgl_garantia.aprendizado is 'O que fazer para não repetir';

notify pgrst, 'reload schema';
