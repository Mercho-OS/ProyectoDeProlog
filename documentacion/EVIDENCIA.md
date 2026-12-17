# Evidencia declarativa (insumo para el artículo, sección 5.4)

Es la misma tabla que la Tabla 2 del artículo, con más detalle. Las líneas corresponden a la versión
actual del código; **si se edita un `.pl`, verificar de nuevo la línea**.
Los minutos corresponden al video de la versión 2: https://youtu.be/wKaSKCNua-U

| Característica | Predicado (archivo:línea) | Cómo se usó en la solución | Minuto en el video |
|---|---|---|---|
| Base de conocimiento | `resumen_base/4` (catalogo.pl:14), `sube_base/2` (jerarquias.pl:31), `miembro/2`, `ubicado_en/2`, `alias_base/2` (datos_dpa.pl:17), `reagregable/1` (medidas.pl:30), `derivada/3` (medidas.pl:41) | Hechos del catálogo de 6 resúmenes, de las jerarquías día→mes→año y cantón→provincia→país, de las 24 provincias y 222 cantones reales (DPA INEC) con sus nombres, de las funciones reagregables y de la fórmula del promedio derivado | 0:19 |
| Recursividad (dominio) | `se_agrega_en/2` (reglas.pl:45–49), `camino/3` (reglas.pl:54–57), `pertenece_a/2` (reglas.pl:62–66) | Recorre la jerarquía para decidir si un nivel del resumen se junta en el nivel que pide la pregunta o en el del filtro; `camino/3` devuelve los niveles recorridos para la explicación; `pertenece_a/2` recorre los datos reales (Cuenca → Azuay → Ecuador) y cuenta los cantones que entran en un filtro | 0:58 (árbol de r1), 3:26 |
| Recursividad (listas) | `revisar_dimensiones/3` (reglas.pl:97), `revisar_filtros/3` (reglas.pl:122), `revisar_medidas/4` (reglas.pl:159), `componentes_disponibles/4` (reglas.pl:191), `piezas//1` y `desconocidas//1` DCG (parser.pl:68, 109) | Revisa una por una las dimensiones, los filtros, las medidas y los componentes de una medida derivada; cada paso produce un motivo. La gramática lee la pregunta pieza por pieza | 4:08 |
| Aprendizaje | `:- persistent` (aprendizaje.pl:20), `aprender_nivel/3` (aprendizaje.pl:50), `aprender_jerarquia/3` (aprendizaje.pl:67), `aprender_resumen/5` (aprendizaje.pl:84), `aprender_alias/3` (aprendizaje.pl:99), `olvidar_todo/0` (aprendizaje.pl:108) | El usuario enseña el nivel *trimestre* y sus relaciones, un resumen nuevo o un nombre nuevo para un valor («Sto. Domingo»); se guardan con `assert_*`/`retractall_*` en `prolog/aprendido.db` y se usan después de reiniciar | 1:58 (reinicio del servidor en 2:33) |
| Unificación | `revisar_dimension/4` (reglas.pl:107), cabeza de `motivo_nivel/4` (reglas.pl:111), `revisar_filtro/3` (reglas.pl:134), `member(Patron, Motivos)` (pruebas/evaluar.pl:79) | `member(D-NivelR, DimsR)` unifica la dimensión pedida con el par del resumen; `motivo_nivel(D, Nivel, Nivel, …)` y `member(D-NF, DimsR)` usan la misma variable para detectar "mismo nivel"; en la evaluación, el motivo esperado es un patrón que se unifica con los motivos obtenidos | 3:50 |
| Backtracking | `motivo_nivel/4` → `camino/3` (reglas.pl:113), `pieza//1` y `palabras//1` DCG (parser.pl:72–84, 104), `obtenible/4` (reglas.pl:197–198), `findall/3` en `resumenes_que_sirven/4` (reglas.pl:225) | Prolog prueba las cláusulas de `sube_a/2` hasta encontrar un camino; la gramática prueba cada tipo de pieza en orden y lee el nombre más largo primero («zamora chinchipe» antes que «zamora»); `obtenible/4` prueba primero la medida guardada y luego derivarla; `findall` recorre todos los resúmenes | 3:38 |
| Negación por fallo | `revisar_dimension/4` (reglas.pl:104–105), `revisar_filtro/3` (reglas.pl:132–133), `aprender_alias/3` (aprendizaje.pl:95), `desconocida/1` (parser.pl:119) | `\+ member(D-_, DimsR)`: si no se puede demostrar que el resumen tiene la dimensión, falta (para la pregunta o para el filtro); también valida lo que se aprende y marca como desconocida una palabra que no es nada conocido, en lugar de ignorarla | 4:13 |
| Segundo orden / orden superior | `findall/3` + `keysort` (reglas.pl:225), `aggregate_all/3` (reglas.pl:139), `foldl/4` (reglas.pl:235), `exclude/3` (reglas.pl:150), `maplist/3` (explicacion.pl:95, 111) | Ordena los resúmenes que sirven por costo, cuenta los cantones que entran en un filtro, suma el costo de los motivos, obtiene las dimensiones que hay que colapsar y traduce los motivos a texto | 4:21 |
| Consultas multidireccionales | `se_agrega_en/2` (reglas.pl:45), `pertenece_a/2` (reglas.pl:62), `alias/2` (parser.pl:150) | `se_agrega_en(dia, X)` da los niveles superiores; `se_agrega_en(X, pais)` da los inferiores; `pertenece_a(C, canar)` lista los cantones de Cañar; `alias(T, loja_canton)` da el nombre y `alias(loja, M)` da los dos miembros homónimos | 3:26 |
| Gramática DCG | `consulta//3` (parser.pl:60), `piezas//1` y `pieza//1` (parser.pl:68–84), `nombre//2` (parser.pl:99) | Convierte "¿Cuánto se vendió por mes en Azuay?" o "dame las ventas por mes de guayaquil" en `[tiempo-mes]`, `[ventas-suma]` y el filtro; acepta sinónimos (facturación, media, mensual) y marca los niveles, valores y palabras desconocidas para aprenderlos | 3:57 (también 1:16) |
| Explicación del razonamiento | `demostrar/2` meta-intérprete (meta.pl:11–26), `texto_motivo/2` (explicacion.pl) | Construye el árbol de prueba de `se_agrega_en/2` (subidas de nivel y filtros) y de `derivable/5` (promedio = suma / conteo) y lo muestra en la interfaz; cada motivo se traduce a una frase en español | 0:53 (también 1:41) |
| Corte justificado | `motivo_nivel/4` (reglas.pl:111) | **Corte rojo**: sin él, `camino(N, N, [N])` también daría "sube" para el mismo nivel y saldría una segunda respuesta. Cambia el significado puramente declarativo: la cláusula 2 se lee "si no es el mismo nivel y hay camino…" | 4:17 |

## Contraste declarativo / operacional: `se_agrega_en/2`

```prolog
se_agrega_en(Fino, Grueso) :- sube_a(Fino, Grueso).
se_agrega_en(Fino, Grueso) :- sube_a(Fino, Intermedio), se_agrega_en(Intermedio, Grueso).
```

- **Lectura declarativa:** "Fino se agrega en Grueso si sube directamente a
  Grueso, o si sube a un nivel intermedio que se agrega en Grueso". Es la
  clausura transitiva de `sube_a/2`. No dice nada del orden de búsqueda y vale
  igual en cualquier dirección (`se_agrega_en(dia, X)` o `se_agrega_en(X, anio)`).
- **Lectura operacional (resolución SLD):** para `?- se_agrega_en(dia, anio).`
  Prolog intenta la primera cláusula, unifica `Fino = dia` y `Grueso = anio`, y
  busca el hecho `sube_a(dia, anio)`, que no existe, así que falla. Hace
  backtracking a la segunda cláusula: `sube_a(dia, Intermedio)` unifica
  `Intermedio = mes` y llama recursivamente a `se_agrega_en(mes, anio)`, cuya
  primera cláusula encuentra `sube_base(mes, anio)`. Éxito.
- **Diferencia práctica:** el orden importa operacionalmente. Si la llamada
  recursiva fuera primero (`se_agrega_en(Intermedio, Grueso), sube_a(Fino, Intermedio)`),
  el significado declarativo sería el mismo, pero la recursión por la izquierda
  haría que una consulta cuya respuesta es "no" (o pedir más soluciones con `;`)
  entrara en recursión infinita. Además, si la
  jerarquía tuviera un ciclo, el predicado no terminaría; por eso
  `aprender_jerarquia/3` rechaza las relaciones que crearían un ciclo.

## Consultas para mostrar en la consola (`swipl prolog/cargar.pl`)

```prolog
?- se_agrega_en(dia, X).                    % multidireccional (hacia arriba)
?- se_agrega_en(X, pais).                   % multidireccional (hacia abajo)
?- pertenece_a(C, canar).                   % cantones reales de Cañar
?- trace, se_agrega_en(dia, anio).          % backtracking paso a paso (luego: notrace.)
?- puede_responder(R, p1).                  % unificación + backtracking: R = r1 ; R = r6
?- findall(R, puede_responder(R, p9), L).   % todos los que sirven para p9
?- demostrar(se_agrega_en(canton, pais), A), mostrar_arbol(A).
?- interpretar('cuanto se vendio por mes y provincia', D, M).
?- interpretar('ventas por mes en el canton Loja', D, M, F).   % filtro (v2)
?- interpretar('dame las ventas por mes de guayaquil', D, M, F).  % filtro sin "en" (prueba ciega)
?- interpretar('ventas del sector comercio por provincia', D, M, F). % palabra desconocida
?- alias(loja, M).                          % multidireccional: provincia y canton
?- aggregate_all(count, (miembro(canton, C), pertenece_a(C, azuay)), N).
?- evaluar([tiempo-mes, geografia-canton], [ventas-suma, ventas-conteo],
           [geografia-provincia], [ventas-promedio], V, M).   % medida derivada (v2)
?- demostrar(derivable(ventas, promedio, [ventas-suma, ventas-conteo], true, F), A), mostrar_arbol(A).
```
