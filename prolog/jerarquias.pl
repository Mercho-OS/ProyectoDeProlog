:- encoding(utf8).
/*  jerarquias.pl
    ----------------------------------------------------------------------
    BASE DE CONOCIMIENTO: dimensiones, niveles y jerarquías (esquema).

    Una jerarquía dice cómo se juntan los valores de un nivel fino en un
    nivel más grueso:  los días se juntan en meses, los meses en años;
    los cantones se juntan en provincias, las provincias en el país.

    El nivel "trimestre" NO está aquí a propósito: se usa para demostrar
    el aprendizaje (el usuario lo enseña desde la interfaz).

    Los miembros reales (qué cantón está en qué provincia) están en
    datos_dpa.pl, generado a partir de la DPA del INEC.
*/

%  dimension(Nombre)
dimension(tiempo).
dimension(geografia).
dimension(producto).          % existe en el modelo, pero no en los datos del SRI

%  nivel_base(Dimension, Nivel)
nivel_base(tiempo,    dia).
nivel_base(tiempo,    mes).
nivel_base(tiempo,    anio).
nivel_base(geografia, canton).
nivel_base(geografia, provincia).
nivel_base(geografia, pais).
nivel_base(producto,  producto).
nivel_base(producto,  categoria).

%  sube_base(NivelFino, NivelGrueso): un paso de la jerarquía
sube_base(dia,       mes).
sube_base(mes,       anio).
sube_base(canton,    provincia).
sube_base(provincia, pais).
sube_base(producto,  categoria).
