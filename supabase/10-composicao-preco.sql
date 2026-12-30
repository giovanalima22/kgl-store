-- =====================================================================
-- KGL Gestão · script 10 · composição do preço de venda
-- Guarda no aparelho os brindes (nome, quantidade, custo unitário),
-- outros custos, lucro desejado, reserva de garantia e prazo da garantia.
-- São dados internos: a vitrine do site não mostra essas colunas.
-- Pode rodar mais de uma vez.
-- =====================================================================
alter table public.devices
  add column if not exists precif_brindes jsonb not null default '[]'::jsonb,
  add column if not exists precif_outros numeric(12,2),
  add column if not exists precif_lucro numeric(12,2),
  add column if not exists precif_reserva numeric(12,2),
  add column if not exists precif_garantia_dias integer;

comment on column public.devices.precif_brindes is 'Brindes: [{nome, qtd, custo}] (custo unitário)';
comment on column public.devices.precif_lucro is 'Lucro desejado usado no cálculo do preço';
comment on column public.devices.precif_reserva is 'Reserva de garantia usada no cálculo do preço';
comment on column public.devices.precif_garantia_dias is 'Prazo da garantia oferecida pela loja (dias)';

notify pgrst, 'reload schema';
