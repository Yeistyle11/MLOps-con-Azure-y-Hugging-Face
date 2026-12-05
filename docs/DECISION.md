# Decisión de despliegue

**Decisión: no se despliega ningún modelo en esta iteración.** Ninguna de las dos versiones supera `gate()`, y las reglas del taller no permiten modificar la puerta para que un modelo apruebe. Se elige la versión 2 como candidata preferida para la siguiente iteración.

## Modelo elegido

- Modelo: `cardiffnlp/twitter-xlm-roberta-base-sentiment` (candidato preferido; **no promovido**)
- Versión: `sentimiento-grupo-1:2`
- Revisión inmutable: `f2f1202b1bdeb07342385c3f807f9c07cd8f5cf8`

## Evidencia

| Métrica | v1 (lxyuan DistilBERT) | v2 (cardiffnlp XLM-R) | Umbral |
|---|---:|---:|---:|
| F1 macro | 0.357 | **0.694** | ≥ 0.70 |
| Recall negative | 0.00 | **0.50** | ≥ 0.50 |
| Recall neutral | 0.50 | 0.50 | ≥ 0.50 |
| Recall positive | 0.67 | **1.00** | ≥ 0.50 |
| Latencia p95 | **182 ms** | 424 ms | ≤ 300 ms |
| Aciertos | 3 de 7 | 5 de 7 | — |

- F1 macro: 0.694 para v2, a 0.006 del umbral. Casi duplica el 0.357 de v1.
- Recall por clase: v2 detecta la mitad de los negativos. v1 no detecta ninguno (0.00), y eso por sí solo lo descarta para un sistema de comentarios, donde la clase que más importa encontrar es la de quejas.
- Peor subgrupo: v2 no empeora ningún subgrupo frente a v1, y mejora `estandar` y `jerga` en +0.333. Sus subgrupos más débiles son `corto` e `ironia` (0.000), en los que v1 también falla.
- Latencia p95: 424 ms en v2, por encima de los 300 ms. Es la razón principal por la que no aprueba.

## Trade-off aceptado

Se prefiere la **calidad de clasificación** de v2 por encima de la **velocidad** de v1. v1 es 2.3 veces más rápido (182 frente a 424 ms), pero un modelo que nunca identifica un comentario negativo no sirve para el caso de uso, por rápido que sea.

Este trade-off **no basta para desplegar**. La puerta exige p95 ≤ 300 ms y v2 no lo cumple, así que primero hay que bajar la latencia sin perder calidad. Opciones:
- Medir la latencia sin la primera inferencia (*warm-up*). Con 7 ejemplos, el p95 es prácticamente el caso más lento, que suele ser esa primera inferencia.
- Usar un cómputo con más CPU o con GPU.
- Cuantizar el modelo o exportarlo a ONNX.

Cualquier cambio en cómo se mide la latencia, o en el umbral, debe proponerse por pull request con justificación. No se toca `gate()`.

## Riesgo abierto

- **Muestra muy pequeña.** Con 7 ejemplos, y uno solo por subgrupo excepto `estandar`, cada acierto o error mueve el F1 macro unos 0.15. La diferencia de 0.006 frente al umbral no es significativa: hay que evaluar con el conjunto oculto del instructor antes de una decisión definitiva.
- **Ironía.** Los dos modelos clasifican la ironía como positiva. Si los estudiantes empiezan a usar más sarcasmo, el sistema va a leer quejas como elogios.
- **Comentarios cortos y ambiguos.** v2 tiende a marcar como `positive` frases neutras como "estuvo bien".
- **Uso con datos reales.** Según el README, un clasificador aplicado a estudiantes puede considerarse de alto riesgo (Reglamento de IA de la UE, anexo de educación) y queda sujeto a la Ley 1581 de 2012 en Colombia. No debe usarse para decisiones sobre personas.

**Monitoreo propuesto:**
- Volver a evaluar contra la versión actual con cada nuevo candidato.
- Revisar el recall de `negative` y los subgrupos `ironia` y `corto` en cada ejecución.
- Ampliar el conjunto de evaluación con más ejemplos por subgrupo, siguiendo `data/eval/LABELING.md`.
