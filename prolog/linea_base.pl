:- encoding(utf8).
% linea_base.pl
% LINEA BASE: la regla simple contra la que se compara la solucion.
%
% Un resumen "sirve" solo si tiene EXACTAMENTE las mismas dimensiones,
% a los mismos niveles, que la pregunta, y contiene las medidas pedidas.
% No conoce las jerarquias ni la reagregacion, y no da explicaciones.
% Es el criterio de busqueda exacta que usaria un catalogo sin modelo
% semantico.
%
% Version 2, filtros: la busqueda exacta pide ademas una columna al nivel
% exacto de cada filtro ("en Azuay" -> geografia-provincia), porque no
% sabe que los cantones se pueden filtrar por su provincia. Un valor
% desconocido no se puede buscar.

%  linea_base(+DimsR, +MedsR, +DimsP, +MedsP, -Veredicto)
linea_base(DimsR, MedsR, DimsP, MedsP, Veredicto) :-
    linea_base(DimsR, MedsR, DimsP, MedsP, [], Veredicto).

%  linea_base(+DimsR, +MedsR, +DimsP, +MedsP, +Filtros, -Veredicto)
linea_base(DimsR, MedsR, DimsP, MedsP, Filtros, Veredicto) :-
    (   \+ memberchk(desconocido(_), Filtros),
        findall(D-N, ( member(filtro(D, N, _), Filtros), \+ memberchk(D-_, DimsP) ), Extra),
        append(DimsP, Extra, Pedidas),
        msort(DimsR, Iguales),
        msort(Pedidas, Iguales),
        subset(MedsP, MedsR)
    ->  Veredicto = si
    ;   Veredicto = no
    ).

%  linea_base_resumen(?Id, +DimsP, +MedsP, +Filtros, -Veredicto)
linea_base_resumen(Id, DimsP, MedsP, Filtros, Veredicto) :-
    resumen(Id, _, DimsR, MedsR),
    linea_base(DimsR, MedsR, DimsP, MedsP, Filtros, Veredicto).
