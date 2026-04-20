# Assets Pipeline

Pipeline local para conversao e otimizacao de imagens raster e SVG com foco em performance web.

## O que este projeto faz

- converte `png`, `jpg` e `jpeg` para AVIF
- otimiza SVG com dois perfis:
  `svg/` para perfil conservador
  `svg-raw/` para compressao maxima
- processa toda a pasta `raw/` em lote
- limpa automaticamente arquivos gerados antigos

## Estrutura

- `raw/`: entrada local de arquivos de imagem. Nao e versionada.
- `avif/`: saida gerada para AVIF. Nao e versionada.
- `svg/`: saida gerada de SVG conservador. Nao e versionada.
- `svg-raw/`: saida gerada de SVG agressivo. Nao e versionada.
- `benchmark/`: area local de testes e comparacoes. Nao e versionada.

## Dependencias

- `avifenc`
- `fswatch` para o watcher opcional
- `node` e `npm`

Instalacao do ambiente Node:

```bash
npm install
```

## Uso

Processar toda a pasta `raw/`:

```bash
npm run process:all
```

Converter um raster individual:

```bash
./convert.sh ./raw/exemplo.png
```

Otimizar um SVG individual:

```bash
./svg_convert.sh ./raw/exemplo.svg
```

Limpar arquivos gerados com 24 horas ou mais:

```bash
npm run cleanup:generated
```

Verificacao sem mover arquivos:

```bash
DRY_RUN=1 npm run cleanup:generated
```

## Publicacao

Este repositorio foi ajustado para nao versionar saidas geradas nem assets de entrada locais.
Se voce for abrir o projeto publicamente, publique apenas exemplos com licenca clara ou fixtures anonimizadas.
