:- encoding(utf8).
% linea_base.pl
% LINEA BASE: la regla simple contra la que se compara la solucion.
%
% Un resumen "sirve" solo si tiene EXACTAMENTE las mismas dimensiones,
% a los mismos niveles, que la pregunta, y contiene las medidas pedidas.
% No conoce las jerarquias ni la reagregacion, y no da explicaciones.
% Es el criterio de busqueda exacta que usaria un catalogo sin modelo
% semantico.

%  linea_base(+DimsR, +MedsR, +DimsP, +MedsP, -Veredicto)
linea_base(DimsR, MedsR, DimsP, MedsP, Veredicto) :-
    (   msort(DimsR, Iguales),
        msort(DimsP, Iguales),
        subset(MedsP, MedsR)
    ->  Veredicto = si
    ;   Veredicto = no
    ).

%  linea_base_resumen(?Id, +DimsP, +MedsP, -Veredicto)
linea_base_resumen(Id, DimsP, MedsP, Veredicto) :-
    resumen(Id, _, DimsR, MedsR),
    linea_base(DimsR, MedsR, DimsP, MedsP, Veredicto).
