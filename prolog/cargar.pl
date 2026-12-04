% cargar.pl
% Carga todo el sistema PD5:  ?- [cargar].   o   swipl prolog/cargar.pl
%
% Base de conocimiento (hechos):
%  jerarquias.pl   dimensiones, niveles y jerarquias
%  datos_dpa.pl    cantones y provincias reales (INEC), generado
%  medidas.pl      medidas y funciones de agregacion
%  catalogo.pl     resumenes disponibles
%  preguntas.pl    preguntas de ejemplo
% Reglas:
%  reglas.pl       decision, recursividad y consultas
%  linea_base.pl   regla simple para comparar
%  explicacion.pl  motivos -> texto en espanol
%  parser.pl       gramatica DCG para preguntas en espanol
%  meta.pl         meta-interprete (arbol de prueba)
% Aprendizaje:
%  aprendizaje.pl  conocimiento nuevo persistente (aprendido.db)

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
