:- encoding(utf8).
/*  linea_base.pl
    ----------------------------------------------------------------------
    LÍNEA BASE: la regla simple contra la que se compara la solución.

    Un resumen "sirve" solo si tiene EXACTAMENTE las mismas dimensiones,
    a los mismos niveles, que la pregunta, y contiene las medidas pedidas.
    No conoce las jerarquías ni la reagregación, y no da explicaciones.
    Es el criterio de búsqueda exacta que usaría un catálogo sin modelo
    semántico.
*/

%!  linea_base(+DimsR, +MedsR, +DimsP, +MedsP, -Veredicto)
linea_base(DimsR, MedsR, DimsP, MedsP, Veredicto) :-
    (   msort(DimsR, Iguales),
        msort(DimsP, Iguales),
        subset(MedsP, MedsR)
    ->  Veredicto = si
    ;   Veredicto = no
    ).

%!  linea_base_resumen(?Id, +DimsP, +MedsP, -Veredicto)
linea_base_resumen(Id, DimsP, MedsP, Veredicto) :-
    resumen(Id, _, DimsR, MedsR),
    linea_base(DimsR, MedsR, DimsP, MedsP, Veredicto).
