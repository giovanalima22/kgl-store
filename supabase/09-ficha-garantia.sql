-- =====================================================================
-- KGL Gestão · script 9 · ficha da garantia
-- Cada uso da garantia passa a guardar: problema relatado, causa,
-- o que foi feito, onde foi feito, de quem foi a responsabilidade
-- e o que fazer para não repetir.
-- Pode rodar mais de uma vez sem problema. Precisa do script 8 antes.
-- =====================================================================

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
