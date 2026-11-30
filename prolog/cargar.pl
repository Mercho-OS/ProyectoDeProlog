/*  cargar.pl
    ----------------------------------------------------------------------
    Carga todo el sistema PD5:  ?- [cargar].   o   swipl prolog/cargar.pl

    Base de conocimiento (hechos):
      jerarquias.pl   dimensiones, niveles y jerarquías
      datos_dpa.pl    cantones y provincias reales (INEC), generado
      medidas.pl      medidas y funciones de agregación
      catalogo.pl     resúmenes disponibles
      preguntas.pl    preguntas de ejemplo
    Reglas:
      reglas.pl       decisión, recursividad y consultas
      linea_base.pl   regla simple para comparar
      explicacion.pl  motivos -> texto en español
      parser.pl       gramática DCG para preguntas en español
      meta.pl         meta-intérprete (árbol de prueba)
    Aprendizaje:
      aprendizaje.pl  conocimiento nuevo persistente (aprendido.db)
*/

:- encoding(utf8).

:- ensure_loaded([ jerarquias,
                   datos_dpa,
                   medidas,
                   catalogo,
                   preguntas,
                   reglas,
                   linea_base,
                   explicacion,
                   parser,
                   meta,
                   aprendizaje ]).
