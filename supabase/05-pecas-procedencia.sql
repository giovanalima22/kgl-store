-- =====================================================================
-- KGL STORE · PEÇAS TROCADAS E PROCEDÊNCIA DO APARELHO
-- Onde rodar: Supabase > SQL Editor > New query > cole tudo > Run.
-- Rode depois dos scripts 1 a 4. Pode rodar mais de uma vez.
-- =====================================================================

alter table public.devices add column if not exists site_pecas_status text;  -- Nenhuma troca / Autorizada Apple / Assistência independente
alter table public.devices add column if not exists site_pecas_quais  text;  -- ex.: Bateria
alter table public.devices add column if not exists site_procedencia  text;  -- ex.: Nota fiscal de loja

-- Vitrine pública passa a mostrar peças e procedência no anúncio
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
  d.site_procedencia  as procedencia
from public.devices d
where d.status = 'in_stock'
  and d.site_publicar = true;

revoke all on public.vitrine_publica from anon, authenticated;
grant select on public.vitrine_publica to anon, authenticated;
