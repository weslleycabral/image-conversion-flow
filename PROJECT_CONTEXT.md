# Project Context

Data de registro: 2026-04-20

## Objetivo atual

Avaliar e evoluir o pipeline de compressao de imagens do workspace para ficar mais alinhado com boas praticas de SEO tecnico, velocidade do site e Core Web Vitals.

## Estado atual do trabalho

Foi concluida uma analise inicial dos scripts de conversao de imagem:

- `./convert.sh`
- `./watch.sh`
- `./svg_convert.sh`

Tambem foi gerado um relatorio tecnico com evidencias e recomendacoes:

- `./SEO-image-compression-report.md`

Implementacao em andamento:

- `convert.sh` foi atualizado para ignorar EXIF, XMP e ICC na geracao de AVIF.
- `watch.sh` foi atualizado para observar tambem arquivos `.svg`.
- `svg_convert.sh` foi criado para gerar duas saidas:
  `./svg-raw` com compressao agressiva.
  `./svg` com compressao conservadora.
- `process_all.sh` foi criado para processar toda a pasta `raw` de forma deterministica, sem depender do watcher.
- A execucao de SVG depende de `svgo` estar disponivel via `npx` ou instalado localmente.
- O processamento em lote com arquivos reais de `raw` foi validado nesta sessao.
- A validacao automatizada por evento com `fswatch` nao foi conclusiva dentro deste ambiente de execucao, entao o fluxo recomendado para verificacao reproduzivel e `process_all.sh`.
- Saidas geradas em `avif`, `webp`, `svg` e `svg-raw` nao devem ser versionadas em Git.
- `cleanup_generated_assets.sh` foi criado para mover arquivos gerados antigos para a lixeira apos 24 horas.
- Foi criada uma automacao recorrente para executar a limpeza automaticamente uma vez por dia.
- O repositorio publico nao deve versionar assets proprietarios ou internos em `raw` e `benchmark`.

## Principais conclusoes da analise

- O uso de AVIF esta na direcao correta para web performance.
- O pipeline atual funciona bem para imagens grandes e fotograficas.
- O pipeline atual falha em varios PNGs pequenos, logos e assets graficos simples, porque em diversos casos o AVIF final fica maior do que o original.
- O pipeline atual nao garante que o menor arquivo final seja mantido.
- O pipeline atual nao possui estrategia responsiva completa para servir variantes por tamanho.
- Existem arquivos AVIF com metadados EXIF/XMP preservados, e a decisao atual do projeto e nao manter metadados em nenhum tipo de arquivo final.

## Decisoes registradas

1. O projeto deve manter controle de versao em Git para criar pontos claros de retorno.
2. Mudancas de estrategia e contexto devem ficar registradas em arquivos Markdown para facilitar continuidade por outras IAs e pessoas.
3. O pipeline futuro nao deve manter metadados em nenhum tipo de arquivo de imagem final.
4. A evolucao do pipeline deve priorizar performance web real, nao apenas conversao para formatos modernos.
5. Para imagens pequenas, logos e SVGs, o processo deve preferir a menor saida util e visualmente aceitavel.
6. SVGs passam a ter dois perfis de saida:
   `svg-raw` para compressao maxima e agressiva, incluindo limpeza forte de IDs quando permitido pela configuracao.
   `svg` para compressao conservadora, preservando melhor compatibilidade para uso em front-end.
7. Arquivos gerados devem ser tratados como temporarios e limpos automaticamente apos 24 horas.

## Proximos passos planejados

1. Criar um ponto de retorno em Git antes de alterar o pipeline.
2. Evoluir `convert.sh` para comparar resultados e evitar regressao de peso.
3. Remover metadados dos outputs de forma padrao.
4. Avaliar suporte a compressao e limpeza de SVG com ferramenta dedicada.
5. Refinar a estrategia por categoria de asset: foto, banner, logo, open graph e SVG.

## Observacao sobre SVG

Existe interesse explicito em otimizar SVGs porque exportacoes podem sair muito grandes. A direcao mais promissora e usar uma ferramenta dedicada de minificacao e limpeza estrutural, com remocao de metadados, comentarios, grupos desnecessarios e precisao excessiva.
