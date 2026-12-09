-- =====================================================================
-- KGL STORE · ANDROID E ELETRÔNICOS
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Rode DEPOIS do script 5. Pode rodar mais de uma vez.
--
-- O que muda:
--   devices.categoria       'iphone' (padrão) | 'android' | 'eletronico'
--   devices.tipo_eletronico  ex.: TV, Videogame / console, Notebook
--   A vitrine do site passa a mandar marca, categoria e tipo.
--   Os aparelhos que já existem continuam como iPhone.
-- =====================================================================

alter table public.devices add column if not exists categoria text not null default 'iphone';
alter table public.devices add column if not exists tipo_eletronico text;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'devices_categoria_check') then
    alter table public.devices
      add constraint devices_categoria_check check (categoria in ('iphone', 'android', 'eletronico'));
  end if;
end $$;

create index if not exists devices_categoria_idx on public.devices (store_id, categoria);

-- Vitrine pública: mesma do script 5 + marca, categoria e tipo
drop view if exists public.vitrine_publica;
create view public.vitrine_publica as
select
  d.id,
  d.model            as modelo,
  d.storage          as armazenamento,
  d.color            as cor,
  d.battery_health   as bateria,
  d.condition        as condicao,
  d.site_conservacao as conservacao,
  d.site_acessorios  as acessorios,
  d.site_descricao   as descricao,
  d.has_invoice      as com_nota,
  nullif(d.sale_price, 0) as preco,
  d.created_at       as cadastrado_em,
  coalesce(
    (select json_agg(f.storage_path order by f.sort_order, f.storage_path)
       from public.device_photos f
      where f.device_id = d.id
        and f.para_anuncio = true),
    '[]'::json
  ) as fotos,
  d.site_destaque     as destaque,
  d.site_checklist    as checklist,
  d.site_pecas_status as pecas_status,
  d.site_pecas_quais  as pecas_quais,
  d.site_procedencia  as procedencia,
  coalesce(nullif(d.brand, ''), 'Apple') as marca,
  d.categoria,
  d.tipo_eletronico   as tipo
from public.devices d
where d.status = 'in_stock'
  and d.site_publicar = true;

revoke all on public.vitrine_publica from anon, authenticated;
grant select on public.vitrine_publica to anon, authenticated;
