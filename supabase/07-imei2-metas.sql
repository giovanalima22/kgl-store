-- =====================================================================
-- KGL STORE · IMEI 2 + METAS MENSAIS
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Pode rodar mais de uma vez.
--
--   devices.imei2  segundo IMEI (aparelhos com dois chips / eSIM)
--   monthly_goals  garante que cada mês tem uma meta só por loja
--                  (a meta de lucro da tela inicial grava aqui)
-- =====================================================================

alter table public.devices add column if not exists imei2 text;

-- uma meta por loja e mês: a tela inicial usa isso para criar ou alterar
do $$
begin
  if not exists (
    select 1 from pg_indexes
    where schemaname = 'public' and tablename = 'monthly_goals'
      and indexdef ilike '%(store_id, month)%' and indexdef ilike '%unique%'
  ) and not exists (
    select 1 from pg_constraint c join pg_class t on t.oid = c.conrelid
    where t.relname = 'monthly_goals' and c.contype in ('u', 'p')
      and pg_get_constraintdef(c.oid) ilike '%(store_id, month)%'
  ) then
    create unique index monthly_goals_loja_mes on public.monthly_goals (store_id, month);
  end if;
end $$;
