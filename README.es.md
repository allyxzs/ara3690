# Cartografía y dibujo de mapas · Planificador de ruta · ARA 3690

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Planifica una ruta en hojas de mapa desde tu distancia y ritmo: tiempo en movimiento, paradas y ritmo general (sin mapa externo ni navegación).** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Planifica una ruta en hojas de mapa desde tu distancia y ritmo: tiempo en movimiento, paradas y ritmo general (sin mapa externo ni navegación). La demo es offline y determinista: misma entrada, misma salida, siempre.

- La distancia y el ritmo son tus números: la herramienta calcula, no busca un mapa.
- Las paradas son parte de la ruta, no un fallo; presupuéstalas con honestidad.
- El ritmo general (con paradas) es el número para decir a quien te espera.
- El terreno áspero multiplica el tiempo en movimiento; elige la variante antes de confiar en el total.

![Captura de la interfaz](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:36900> — EN by default, PT/ES in the selector (preference saved).

## Ejemplo real (demo determinista)

Entradas (see `exemplo/entrada.json`):

- **Distancia (km, tu número)** = `20.0`
- **Velocidad en movimiento (km/h)** = `4.0`
- **Paradas** = `3.0`
- **Minutos por parada** = `10.0`

Salidas:

- **Tiempo total (horas)**: `5.5`
- **Tiempo en movimiento (horas)**: `5.0`
- **Tiempo detenido (horas)**: `0.5`
- **Ritmo general (min/km)**: `16.5`

```console
$ ./bin/ara3690 demo
Cartography & Map Making Route Planner
{"agent": "ara3690", "name": "Cartography & Map Making Route Planner", "inputs": [20.0, 4.0, 3.0, 10.0], "result": [5.5, 5.0, 0.5, 16.5]}
$ ./bin/ara3690 calculate 20.0 4.0 3.0 10.0 3
```

![Cifra principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3690","port":36900}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib solo en `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y las specs fijan los tres a los mismos números.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus números nunca salen de esta máquina.

## Límites honestos

Ayuda de planificación, no navegación: este agente no tiene mapa externo, GPS ni datos en vivo: cada distancia, escala, desplazamiento y declinación es un número que escribes de tu mapa o plan. La matemática de ruta, rumbo y esfuerzo es exacta para el modelo declarado (desplazamientos locales planos, esfuerzo tipo Naismith), pero el terreno real, el clima, los cierres y tu condición deciden el día. Lleva siempre mapa y brújula reales y revisa fuentes oficiales antes de ir.

## Pruebas

`make check` corre `crystal tool format --check`, `crystal spec` (matemática del núcleo, variante, validación, página trilingüe, READMEs enlazados, gráfico determinista), la demo, diff del gráfico y build limpio.

## Licencia

MIT © 2026 allyxzs. Part of the ARA family (36xx · Maps, Territories & Orientation).
