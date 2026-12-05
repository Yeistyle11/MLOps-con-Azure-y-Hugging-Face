# Matriz de comparación

Conjunto de evaluación: `data/eval/eval.csv` (7 comentarios, uno por subgrupo y dos en `estandar`).
Cómputo: `cpu-taller` (`Standard_DS2_v2`, solo CPU). Entorno: `sentiment-eval:3`.
Modelo registrado en Azure ML: `sentimiento-grupo-1`.

| Versión | Modelo | Revisión | F1 macro | Recall negative | Recall neutral | Recall positive | Peor subgrupo (caída) | Latencia p95 (ms) | Puerta | Razón si falla |
|---|---|---|---:|---:|---:|---:|---|---:|---|---|
| 1 | `lxyuan/distilbert-base-multilingual-cased-sentiments-student` | `cf991100d706c13c0a080c097134c05b7f436c45` | 0.357 | 0.00 | 0.50 | 0.67 | `estandar` y `jerga` (−0.333 frente a v2) | 182 | ❌ No aprueba | F1 macro < 0.70; recall `negative` < 0.50; regresión en `estandar` y `jerga` |
| 2 | `cardiffnlp/twitter-xlm-roberta-base-sentiment` | `f2f1202b1bdeb07342385c3f807f9c07cd8f5cf8` | 0.694 | 0.50 | 0.50 | 1.00 | Ninguno cae frente a v1 (0.000) | 424 | ❌ No aprueba | F1 macro < 0.70; latencia p95 > 300 ms |

## Ejecuciones

| Candidato | Base | Job de Azure ML |
|---|---|---|
| v2 | v1 | `keen_drain_0yznx89xc5` |
| v1 | v2 | `musing_celery_v9jkg3b1xy` |

`eval.py` solo guarda las métricas del candidato. Por eso la fila de la versión 1 sale de evaluarla como candidata contra la versión 2. Evaluar `1` contra `1` no es posible: Azure ML rechaza el job (`UserError: The request is invalid`) cuando las dos entradas apuntan al mismo modelo.

## F1 por subgrupo

| Subgrupo | v1 | v2 |
|---|---:|---:|
| estandar (2 ejemplos) | 0.333 | 0.667 |
| corto | 0.000 | 0.000 |
| mayusculas | 0.333 | 0.333 |
| ironia | 0.000 | 0.000 |
| jerga | 0.000 | 0.333 |
| mixto | 0.333 | 0.333 |

Con un solo ejemplo por subgrupo, el F1 macro de ese subgrupo vale 0.333 si el modelo acierta y 0.000 si falla. Las dos clases ausentes cuentan como 0 por `zero_division=0`.

## Observación sobre el error más frecuente

El error que comparten los dos modelos es la **ironía**: *"Claro, porque perder dos horas fue fantástico."* (etiqueta `negative`).
Las métricas de la versión 2 solo son compatibles con que la clasificó como `positive`. El modelo se queda con la palabra "fantástico" y no capta que el tono es sarcástico.
La versión 2 también clasifica *"La clase estuvo bien."* (`corto`, etiqueta `neutral`) como `positive`. Según `LABELING.md`, "bien" sin más contexto es neutro, pero el modelo lo interpreta como aprobación.
La versión 1 además falla en los dos negativos y en la jerga (*"La actividad estuvo chévere."*). Su `recall negative` de 0.00 indica que no detecta ninguna queja.
