# Evidencia declarativa (insumo para el artículo, sección 5.4)

Es la misma tabla que la Tabla 2 del artículo, con más detalle. Las líneas corresponden a la versión
actual del código; **si se edita un `.pl`, verificar de nuevo la línea**.
La columna "Minuto en el video" la completa el equipo de video.

| Característica | Predicado (archivo:línea) | Cómo se usó en la solución | Minuto en el video |
|---|---|---|---|
| Base de conocimiento | `resumen_base/4` (catalogo.pl:14), `sube_base/2` (jerarquias.pl:31), `miembro/2`, `ubicado_en/2` (datos_dpa.pl:25), `reagregable/1` (medidas.pl:30) | Hechos del catálogo de resúmenes, de las jerarquías día→mes→año y cantón→provincia→país, de los 38 cantones reales (DPA INEC) y de las funciones que se pueden reagregar | |
| Recursividad (dominio) | `se_agrega_en/2` (reglas.pl:42–46), `camino/3` (reglas.pl:51–54), `pertenece_a/2` (reglas.pl:59–63) | Recorre la jerarquía para decidir si un nivel del resumen se junta en el nivel que pide la pregunta; `camino/3` devuelve los niveles recorridos para la explicación; `pertenece_a/2` recorre los datos reales (Cuenca → Azuay → Ecuador) | |
| Recursividad (listas) | `revisar_dimensiones/3` (reglas.pl:87–90), `revisar_medidas/4` (reglas.pl:119–122), `dimensiones//1` DCG (parser.pl:79–80) | Revisa una por una las dimensiones y medidas de la pregunta y produce un motivo por cada una | |
| Aprendizaje | `:- persistent` (aprendizaje.pl:18), `aprender_nivel/3` (aprendizaje.pl:47), `aprender_jerarquia/3` (aprendizaje.pl:64), `aprender_resumen/5` (aprendizaje.pl:81), `olvidar_todo/0` (aprendizaje.pl:89) | El usuario enseña el nivel *trimestre* y sus relaciones (mes → trimestre → año) o un resumen nuevo; se guardan con `assert_*`/`retractall_*` en `prolog/aprendido.db` y se usan después de reiniciar | |
| Unificación | `revisar_dimension/4` (reglas.pl:97), cabeza de `motivo_nivel/4` (reglas.pl:101), `member(Patron, Motivos)` (pruebas/evaluar.pl:77) | `member(D-NivelR, DimsR)` unifica la dimensión pedida con el par del resumen y obtiene su nivel; `motivo_nivel(D, Nivel, Nivel, …)` usa la misma variable para detectar "mismo nivel"; en la evaluación, el motivo esperado es un patrón que se unifica con los motivos obtenidos | |
| Backtracking | `motivo_nivel/4` → `camino/3` (reglas.pl:103), `relleno//0` DCG (parser.pl:47–48), `findall/3` en `resumenes_que_sirven/3` (reglas.pl:147) | Prolog prueba las cláusulas de `sube_a/2` hasta encontrar un camino; la gramática prueba saltar 0, 1, 2… palabras de relleno; `findall` recorre por backtracking todos los resúmenes | |
| Negación por fallo | `revisar_dimension/4` (reglas.pl:94–95), `aprender_jerarquia/3` (aprendizaje.pl:58), `dimension//1` (parser.pl:91) | `\+ member(D-_, DimsR)`: si no se puede demostrar que el resumen tiene la dimensión, falta; también valida lo que se aprende y reconoce niveles desconocidos | |
| Segundo orden / orden superior | `findall/3` + `keysort` (reglas.pl:147), `foldl/4` (reglas.pl:157), `exclude/3` (reglas.pl:112), `maplist/3` (explicacion.pl:71, 87) | Ordena los resúmenes que sirven por costo, suma el costo de los motivos, obtiene las dimensiones que hay que colapsar y traduce los motivos a texto | |
| Consultas multidireccionales | `se_agrega_en/2` (reglas.pl:42), `pertenece_a/2` (reglas.pl:59) | `se_agrega_en(dia, X)` da los niveles superiores; `se_agrega_en(X, pais)` da los inferiores; `pertenece_a(C, canar)` lista los cantones de Cañar | |
| Gramática DCG | `consulta//2` (parser.pl:40), `dimensiones//1` (parser.pl:79), `dimension//1` (parser.pl:86) | Convierte "¿Cuánto se vendió por mes y provincia?" en `[tiempo-mes, geografia-provincia]` y `[ventas-suma]`; marca los niveles desconocidos para aprenderlos | |
| Explicación del razonamiento | `demostrar/2` meta-intérprete (meta.pl:11–26), `texto_motivo/2` (explicacion.pl) | Construye el árbol de prueba de `se_agrega_en/2` y lo muestra en la interfaz; cada motivo se traduce a una frase en español | |
| Corte justificado | `motivo_nivel/4` (reglas.pl:101) | **Corte rojo**: sin él, `camino(N, N, [N])` también daría "sube" para el mismo nivel y saldría una segunda respuesta. Cambia el significado puramente declarativo: la cláusula 2 se lee "si no es el mismo nivel y hay camino…" | |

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
?- puede_responder(R, p1).                  % unificación + backtracking: R = r1
?- findall(R, puede_responder(R, p9), L).   % todos los que sirven para p9
?- demostrar(se_agrega_en(canton, pais), A), mostrar_arbol(A).
?- interpretar('¿Cuánto se vendió por mes y provincia?', D, M).
```
