# Cartografia e desenho de mapas · Planejador de rota · ARA 3690

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Planeja uma rota em folhas de mapa a partir da sua distância e ritmo: tempo em movimento, paradas e ritmo geral (sem mapa externo nem navegação).** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Planeja uma rota em folhas de mapa a partir da sua distância e ritmo: tempo em movimento, paradas e ritmo geral (sem mapa externo nem navegação). A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Distância e ritmo são seus números: a ferramenta faz a conta, não busca mapa.
- Paradas fazem parte da rota, não são falha dela; orce-as com honestidade.
- O ritmo geral (com paradas) é o número para dizer a quem espera você.
- Terreno áspero multiplica o tempo em movimento; escolha a variante antes de confiar no total.

![Print da interface](assets/print.png)

## Como rodar

Você precisa do [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:36900> — EN by default, PT/ES in the selector (preference saved).

## Exemplo real (demo determinística)

Entradas (see `exemplo/entrada.json`):

- **Distância (km, seu número)** = `20.0`
- **Velocidade em movimento (km/h)** = `4.0`
- **Paradas** = `3.0`
- **Minutos por parada** = `10.0`

Saídas:

- **Tempo total (horas)**: `5.5`
- **Tempo em movimento (horas)**: `5.0`
- **Tempo parado (horas)**: `0.5`
- **Ritmo geral (min/km)**: `16.5`

```console
$ ./bin/ara3690 demo
Cartography & Map Making Route Planner
{"agent": "ara3690", "name": "Cartography & Map Making Route Planner", "inputs": [20.0, 4.0, 3.0, 10.0], "result": [5.5, 5.0, 0.5, 16.5]}
$ ./bin/ara3690 calculate 20.0 4.0 3.0 10.0 3
```

![Figura principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3690","port":36900}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e no `POST /api/calculate`, e os specs prendem os três aos mesmos números.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus números nunca saem desta máquina.

## Limites honestos

Auxílio de planejamento, não navegação: este agente não tem mapa externo, GPS nem dados ao vivo - cada distância, escala, deslocamento e declinação é um número que você digita do seu mapa ou plano. A matemática de rota, rumo e esforço é exata para o modelo declarado (deslocamentos locais planos, esforço tipo Naismith), mas terreno real, clima, interdições e sua condição decidem o dia. Leve sempre mapa e bússola reais e confira fontes oficiais antes de ir.

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo, variante, validação, página trilíngue, READMEs linkados, gráfico determinístico), a demo, diff do gráfico e build limpo.

## Licença

MIT © 2026 allyxzs. Part of the ARA family (36xx · Maps, Territories & Orientation).
