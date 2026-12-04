:- encoding(utf8).
% jerarquias.pl
% BASE DE CONOCIMIENTO: dimensiones, niveles y jerarquias (esquema).
%
% Una jerarquia dice como se juntan los valores de un nivel fino en un
% nivel mas grueso:  los dias se juntan en meses, los meses en anios;
% los cantones se juntan en provincias, las provincias en el pais.
%
% El nivel "trimestre" NO esta aqui a proposito: se usa para demostrar
% el aprendizaje (el usuario lo ensena desde la interfaz).
%
% Los miembros reales (que canton esta en que provincia) estan en
% datos_dpa.pl, generado a partir de la DPA del INEC.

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

%  sube_base(NivelFino, NivelGrueso): un paso de la jerarquia
sube_base(dia,       mes).
sube_base(mes,       anio).
sube_base(canton,    provincia).
sube_base(provincia, pais).
sube_base(producto,  categoria).
