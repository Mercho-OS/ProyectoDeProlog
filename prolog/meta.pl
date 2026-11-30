:- encoding(utf8).
/*  meta.pl
    ----------------------------------------------------------------------
    META-INTÉRPRETE: ejecuta una consulta igual que Prolog, pero además
    construye el ÁRBOL DE PRUEBA, es decir, qué hechos y reglas se usaron
    para llegar a la respuesta. Así se puede mostrar POR QUÉ, por ejemplo,
    el cantón se agrega en el país.

      ?- demostrar(se_agrega_en(canton, pais), Arbol), mostrar_arbol(Arbol).
*/

%!  demostrar(+Meta, -Arbol)
demostrar(true, verdadero) :- !.
demostrar((A, B), y(PA, PB)) :- !,
    demostrar(A, PA),
    demostrar(B, PB).
demostrar((A ; B), Prueba) :- !,
    (   demostrar(A, Prueba)
    ;   demostrar(B, Prueba)
    ).
demostrar(\+ A, no_se_cumple(A)) :- !,
    \+ demostrar(A, _).
demostrar(Meta, sistema(Meta)) :-                % predicados del sistema o de
    \+ clausula_propia(Meta), !,                 % librerías: se ejecutan
    call(Meta).                                  % sin abrirlos
demostrar(Meta, regla(Meta, Prueba)) :-
    clause(Meta, Cuerpo),                        % UNIFICACIÓN con la cabeza
    demostrar(Cuerpo, Prueba).                   % BACKTRACKING entre cláusulas

%  clausula_propia(+Meta): el predicado está definido en nuestros archivos.
clausula_propia(Meta) :-
    predicate_property(Meta, file(Archivo)),
    \+ predicate_property(Meta, imported_from(_)),
    sub_atom(Archivo, _, _, _, '/prolog/').

%!  arbol_lineas(+Arbol, -Lineas)
%   Convierte el árbol en líneas de texto con sangría.
arbol_lineas(Arbol, Lineas) :-
    phrase(lineas(Arbol, 0), Lineas).

lineas(verdadero, _) --> [].
lineas(y(A, B), S) --> lineas(A, S), lineas(B, S).
lineas(no_se_cumple(M), S) --> { linea(S, 'no se cumple: ~q', [M], L) }, [L].
lineas(sistema(M), S) --> { linea(S, '~q  (hecho)', [M], L) }, [L].
lineas(regla(M, verdadero), S) --> !, { linea(S, '~q  (hecho)', [M], L) }, [L].
lineas(regla(M, P), S) -->
    { linea(S, '~q  porque:', [M], L), S1 is S + 1 },
    [L], lineas(P, S1).

linea(Sangria, Formato, Args, Linea) :-
    N is Sangria * 4,
    format(atom(Prefijo), '~*c', [N, 0' ]),
    format(atom(Cuerpo), Formato, Args),
    atom_concat(Prefijo, Cuerpo, Linea).

%!  mostrar_arbol(+Arbol)   para usar desde la consola de SWI-Prolog
mostrar_arbol(Arbol) :-
    arbol_lineas(Arbol, Lineas),
    forall(member(L, Lineas), writeln(L)).

%!  por_que(+Meta, -Lineas)   primera prueba de Meta como texto
por_que(Meta, Lineas) :-
    demostrar(Meta, Arbol), !,
    arbol_lineas(Arbol, Lineas).
