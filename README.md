# KGL Store · E-commerce + Sistema de Gestão

> Loja online de iPhones seminovos **integrada em tempo real** a um sistema de gestão próprio.
> Cadastrou a compra no sistema → o aparelho aparece no site com as fotos reais. Vendeu → sai do site sozinho.

🔗 **No ar:** [kglstore.com.br](https://kglstore.com.br)

![Abertura do site](docs/telas/site-abertura.jpg)

---

## 💡 A história

O projeto nasceu de uma necessidade real: meu marido começou a comprar e vender iPhones e não encontrou um sistema de gestão que funcionasse do jeito que ele precisava.

Comecei com um painel em HTML que só existia no meu computador. A cada pedido dele, o projeto foi evoluindo até virar dois produtos que conversam entre si:

- **KGL Gestão**: controle de estoque, compras, vendas, caixa, relatórios e indicadores;
- **KGL Store**: o site público da loja, alimentado automaticamente pelo sistema.

Sou engenheira de dados, e desenvolvimento web foi o curso técnico que fiz na ETEC. Este projeto junta as duas coisas: regras de negócio modeladas direto no banco de dados e um front-end feito à mão, sem frameworks.

---

## ✨ Funcionalidades

### Site (KGL Store)
| | |
|---|---|
| 🎬 **Animação de rolagem** no estilo Apple, com inércia suave e respeito a `prefers-reduced-motion` | 📸 **Fotos reais de cada unidade**, separadas das fotos internas de avaliação |
| 💳 **Pix e parcelamento** calculados a partir das taxas da maquininha | ✅ **Laudo técnico**: o que foi testado aparece no anúncio |
| 🧩 **Monte seu combo**: acessórios compatíveis com o modelo, com desconto | 🎧 **Catálogo de acessórios** por marca (Originais Apple, Baseus…) e categoria |
| 🔎 **Filtros**: armazenamento, cor, preço, bateria e ordenação | 🔔 **Avise-me quando chegar**: o cliente deixa o WhatsApp e o pedido cai no sistema |
| ⭐ **Depoimentos** e **destaques** (Oferta / Novidade) gerenciados pelo sistema | 📤 **Compartilhar** (Web Share API com alternativa de copiar o link) |
| 📱 **Android e Eletrônicos**: páginas próprias agrupadas por marca (Samsung, Motorola…) e por tipo (TV, videogame…) | 🔐 **Área da loja**: login da equipe mostra o atalho para o sistema |
| 🌐 **SEO**: Schema.org (Store/Product), sitemap, Open Graph, canonical | |

### Sistema (KGL Gestão)
- **Página inicial simplificada**: dinheiro em caixa e lucro acumulado (editáveis, com motivo), caixa da garantia, meta do mês e acessos rápidos
- **Caixa da garantia** separado do caixa da loja (reservar, usar, devolver)
- **Fotos**: categoria por foto, ordem, excluir e foto principal
- **Meta mensal de lucro** na tela inicial com barra de progresso, ritmo do mês e histórico por mês
- **Parcelas com caixa de seleção**: marcar como paga lança no caixa; resumo de pagas, recebido e saldo pendente
- **IMEI 1 e IMEI 2** por aparelho
- **Editar parcelas** em aberto (valor, vencimento, quantidade, dividir o saldo) com atualização opcional do valor da venda
- **App no celular (PWA)**: instalável na tela inicial, barra inferior com botão ＋ (comprei / vendi / quanto pagar), estoque em cartões e atalhos de Compra e Venda no ícone
- Painel com **faturamento, lucro, margem, ticket médio, tempo médio em estoque** e desempenho por canal
- Estoque de **iPhones, Android e eletrônicos** (abas no cadastro, filtro por categoria) com fotos de **estado** (internas) × fotos de **anúncio** (públicas)
- Venda com **desconto calculado sozinho** (preço anunciado − valor vendido)
- Compras, vendas, caixa, despesas, metas e relatórios exportáveis
- **Calculadora "Quanto pagar?"**: preço máximo e oferta inicial a partir do histórico de vendas, estado, bateria, peças e margem desejada
- **Descrição do anúncio gerada automaticamente** a partir dos dados do aparelho (peças trocadas, procedência, laudo, acessórios)
- **Aparelho na troca** (entra no estoque com custo = valor da troca) e **venda parcelada direto com o cliente** (troca + entrada + parcelas com vencimento): cada parcela entra no caixa quando é recebida, com alerta de atraso
- **Acessórios**: estoque e **custo médio ponderado** calculados por triggers; estorno corrige estoque e caixa
- **Loja online**: visitantes únicos por dia (IP anonimizado com hash + sal, o IP nunca é salvo), visitas e cliques no WhatsApp por anúncio, lista do "Avise-me" e depoimentos

| | |
|---|---|
| ![Anúncio](docs/telas/site-anuncio.jpg) | ![Laudo e combo](docs/telas/site-laudo-combo.jpg) |
| ![Acessórios](docs/telas/site-acessorios.jpg) | ![Lista de iPhones](docs/telas/site-iphones.jpg) |
| ![Painel](docs/telas/gestao-painel.jpg) | ![Acessórios no Gestão](docs/telas/gestao-acessorios.jpg) |
| ![Estoque](docs/telas/gestao-estoque.jpg) | ![Loja online](docs/telas/gestao-loja-online.jpg) |

![Versão celular](docs/telas/site-celular.jpg)

> As telas usam **dados fictícios**.

---

## 🏗️ Arquitetura

```mermaid
flowchart LR
  subgraph Público
    S[Site KGL Store<br/>HTML · CSS · JS]
  end
  subgraph Equipe
    G[KGL Gestão<br/>HTML · JS]
  end
  subgraph Supabase
    V[(Views públicas<br/>vitrine_publica<br/>vitrine_acessorios<br/>depoimentos_publicos)]
    T[(Tabelas com RLS<br/>devices · sales · cash_movements<br/>accessories · stock_alerts · ...)]
    F[[Funções e triggers<br/>PL/pgSQL]]
    ST[(Storage privado<br/>links temporários)]
    A[Auth]
  end
  S -- leitura anônima --> V
  S -- RPC: avise-me, visitas --> F
  S -- URLs assinadas --> ST
  G -- login --> A
  G -- CRUD autenticado --> T
  V --- T
  F --- T
```

### Decisões que valem destacar
- **Segurança por desenho:** o site usa só a chave pública e enxerga apenas *views* com colunas seguras. Custo, IMEI, fornecedor e financeiro ficam fora do alcance. Escrita pública só por funções `SECURITY DEFINER` com validação (`kgl_avise_me`, `kgl_registrar_evento`).
- **Fotos privadas:** o bucket continua privado. Uma política de Storage libera links temporários **apenas** para fotos de anúncios publicados e disponíveis.
- **Regras no banco:** estoque, custo médio e bloqueio de venda sem estoque ficam em triggers, então nenhuma tela consegue deixar os dados inconsistentes.
- **Degradação elegante:** se o banco estiver indisponível, o site usa a lista manual de `js/aparelhos.js`.
- **Performance:** animação só com `transform` e `opacity` (camada de composição), sem `filter` por quadro e com interpolação independente da taxa de quadros (60/120 Hz).

---

## 🛠️ Tecnologias

| Camada | Tecnologia |
|---|---|
| Front-end | HTML5, CSS3 (custom properties, `position: sticky`, grid), **JavaScript puro** |
| Banco de dados | **Supabase / PostgreSQL**: Row Level Security, views, triggers, funções PL/pgSQL |
| Autenticação | Supabase Auth (sessão compartilhada entre site e sistema) |
| Arquivos | Supabase Storage (bucket privado + URLs assinadas) |
| SEO e medição | Schema.org JSON-LD, sitemap.xml, Open Graph, Google Analytics 4, Meta Pixel |
| Testes | **Playwright + pytest** (Supabase simulado, sem internet) |
| Ferramentas | Python (gerador das páginas, Pillow para tratamento de imagens) |
| Servidor | PHP (prévia de link com Open Graph por anúncio e foto otimizada com GD) |
| Hospedagem | HostGator (cPanel) + SSL automático |

---

## 📁 Estrutura

```
site/                 site público (é o conteúdo do public_html)
  js/aparelhos.js     dados da loja e lista manual (alternativa sem banco)
  js/ajustes.js       Pix, taxas por parcela, combo, Analytics/Pixel
  js/conexao.js       URL e chave pública do Supabase
  js/site.js          renderização, filtros, combos, medição, animação
gestao/index.html     KGL Gestão (vai em public_html/gestao/)
supabase/             scripts SQL (rodar na ordem)
ferramentas/          gerador das páginas HTML
testes/               testes de ponta a ponta com Playwright
```

## 🚀 Como rodar

1. Crie um projeto no [Supabase](https://supabase.com).
2. Rode no **SQL Editor**, nesta ordem, `supabase/01-vitrine.sql`, `supabase/02-acessorios-e-melhorias.sql` `supabase/03-visitantes.sql`, `supabase/04-crediario.sql`, `supabase/05-pecas-procedencia.sql` e `supabase/06-android-eletronicos.sql` e `supabase/07-imei2-metas.sql` e `supabase/08-garantia-ajustes.sql`.
- `supabase/09-ficha-garantia.sql`: ficha de cada uso da garantia (problema, causa, o que foi feito, onde, responsabilidade).
- `supabase/10-composicao-preco.sql`: composição do preço (brindes, lucro desejado, reserva e prazo da garantia) gravada no aparelho.
   > Os scripts complementam o esquema base do sistema (lojas, aparelhos, compras, vendas, caixa), que não está incluído neste repositório.
3. Preencha a URL e a chave **publishable** em `site/js/conexao.js` e em `gestao/index.html`.
4. Sirva a pasta `site/` (ex.: `python -m http.server`) ou envie para a hospedagem.

### Testes
```bash
pip install playwright pytest
playwright install chromium
pytest testes/
```

---

## 📄 Licença
Código sob licença MIT. A marca KGL Store e o logotipo pertencem aos seus donos. iPhone é marca registrada da Apple Inc.; a KGL Store é uma loja independente.
