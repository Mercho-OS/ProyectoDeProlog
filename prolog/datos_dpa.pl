:- encoding(utf8).
/*  datos_dpa.pl  (GENERADO por scripts/preparar_datos.py; no editar a mano)
    Miembros reales de los niveles, a partir de:
      - DPA 2026 del INEC (cdpa2026.xlsx): provincias Azuay, Cañar y Loja
      - Meses del año 2023 cubiertos por las ventas del SRI
    miembro(Nivel, Miembro).  ubicado_en(Miembro, Grupo).  etiqueta(Miembro, Nombre).
*/

:- discontiguous miembro/2, ubicado_en/2, etiqueta/2.

miembro(pais, ecuador).
etiqueta(ecuador, 'Ecuador').

% Provincias
miembro(provincia, 'azuay').
ubicado_en('azuay', ecuador).
etiqueta('azuay', 'Azuay').
miembro(provincia, 'canar').
ubicado_en('canar', ecuador).
etiqueta('canar', 'Cañar').
miembro(provincia, 'loja').
ubicado_en('loja', ecuador).
etiqueta('loja', 'Loja').

% Cantones (código DPA en el comentario)
miembro(canton, 'cuenca').  ubicado_en('cuenca', 'azuay').  etiqueta('cuenca', 'Cuenca').  % 0101
miembro(canton, 'giron').  ubicado_en('giron', 'azuay').  etiqueta('giron', 'Girón').  % 0102
miembro(canton, 'gualaceo').  ubicado_en('gualaceo', 'azuay').  etiqueta('gualaceo', 'Gualaceo').  % 0103
miembro(canton, 'nabon').  ubicado_en('nabon', 'azuay').  etiqueta('nabon', 'Nabón').  % 0104
miembro(canton, 'paute').  ubicado_en('paute', 'azuay').  etiqueta('paute', 'Paute').  % 0105
miembro(canton, 'pucara').  ubicado_en('pucara', 'azuay').  etiqueta('pucara', 'Pucará').  % 0106
miembro(canton, 'san_fernando').  ubicado_en('san_fernando', 'azuay').  etiqueta('san_fernando', 'San Fernando').  % 0107
miembro(canton, 'santa_isabel').  ubicado_en('santa_isabel', 'azuay').  etiqueta('santa_isabel', 'Santa Isabel').  % 0108
miembro(canton, 'sigsig').  ubicado_en('sigsig', 'azuay').  etiqueta('sigsig', 'Sígsig').  % 0109
miembro(canton, 'ona').  ubicado_en('ona', 'azuay').  etiqueta('ona', 'Oña').  % 0110
miembro(canton, 'chordeleg').  ubicado_en('chordeleg', 'azuay').  etiqueta('chordeleg', 'Chordeleg').  % 0111
miembro(canton, 'el_pan').  ubicado_en('el_pan', 'azuay').  etiqueta('el_pan', 'El Pan').  % 0112
miembro(canton, 'sevilla_de_oro').  ubicado_en('sevilla_de_oro', 'azuay').  etiqueta('sevilla_de_oro', 'Sevilla De Oro').  % 0113
miembro(canton, 'guachapala').  ubicado_en('guachapala', 'azuay').  etiqueta('guachapala', 'Guachapala').  % 0114
miembro(canton, 'camilo_ponce_enriquez').  ubicado_en('camilo_ponce_enriquez', 'azuay').  etiqueta('camilo_ponce_enriquez', 'Camilo Ponce Enríquez').  % 0115
miembro(canton, 'azogues').  ubicado_en('azogues', 'canar').  etiqueta('azogues', 'Azogues').  % 0301
miembro(canton, 'biblian').  ubicado_en('biblian', 'canar').  etiqueta('biblian', 'Biblián').  % 0302
miembro(canton, 'canar_canton').  ubicado_en('canar_canton', 'canar').  etiqueta('canar_canton', 'Cañar').  % 0303
miembro(canton, 'la_troncal').  ubicado_en('la_troncal', 'canar').  etiqueta('la_troncal', 'La Troncal').  % 0304
miembro(canton, 'el_tambo').  ubicado_en('el_tambo', 'canar').  etiqueta('el_tambo', 'El Tambo').  % 0305
miembro(canton, 'deleg').  ubicado_en('deleg', 'canar').  etiqueta('deleg', 'Déleg').  % 0306
miembro(canton, 'suscal').  ubicado_en('suscal', 'canar').  etiqueta('suscal', 'Suscal').  % 0307
miembro(canton, 'loja_canton').  ubicado_en('loja_canton', 'loja').  etiqueta('loja_canton', 'Loja').  % 1101
miembro(canton, 'calvas').  ubicado_en('calvas', 'loja').  etiqueta('calvas', 'Calvas').  % 1102
miembro(canton, 'catamayo').  ubicado_en('catamayo', 'loja').  etiqueta('catamayo', 'Catamayo').  % 1103
miembro(canton, 'celica').  ubicado_en('celica', 'loja').  etiqueta('celica', 'Celica').  % 1104
miembro(canton, 'chaguarpamba').  ubicado_en('chaguarpamba', 'loja').  etiqueta('chaguarpamba', 'Chaguarpamba').  % 1105
miembro(canton, 'espindola').  ubicado_en('espindola', 'loja').  etiqueta('espindola', 'Espíndola').  % 1106
miembro(canton, 'gonzanama').  ubicado_en('gonzanama', 'loja').  etiqueta('gonzanama', 'Gonzanamá').  % 1107
miembro(canton, 'macara').  ubicado_en('macara', 'loja').  etiqueta('macara', 'Macará').  % 1108
miembro(canton, 'paltas').  ubicado_en('paltas', 'loja').  etiqueta('paltas', 'Paltas').  % 1109
miembro(canton, 'puyango').  ubicado_en('puyango', 'loja').  etiqueta('puyango', 'Puyango').  % 1110
miembro(canton, 'saraguro').  ubicado_en('saraguro', 'loja').  etiqueta('saraguro', 'Saraguro').  % 1111
miembro(canton, 'sozoranga').  ubicado_en('sozoranga', 'loja').  etiqueta('sozoranga', 'Sozoranga').  % 1112
miembro(canton, 'zapotillo').  ubicado_en('zapotillo', 'loja').  etiqueta('zapotillo', 'Zapotillo').  % 1113
miembro(canton, 'pindal').  ubicado_en('pindal', 'loja').  etiqueta('pindal', 'Pindal').  % 1114
miembro(canton, 'quilanga').  ubicado_en('quilanga', 'loja').  etiqueta('quilanga', 'Quilanga').  % 1115
miembro(canton, 'olmedo').  ubicado_en('olmedo', 'loja').  etiqueta('olmedo', 'Olmedo').  % 1116

% Tiempo: meses de 2023
miembro(anio, '2023').
etiqueta('2023', '2023').
miembro(mes, '2023-01').  ubicado_en('2023-01', '2023').  etiqueta('2023-01', '2023-01').
miembro(mes, '2023-02').  ubicado_en('2023-02', '2023').  etiqueta('2023-02', '2023-02').
miembro(mes, '2023-03').  ubicado_en('2023-03', '2023').  etiqueta('2023-03', '2023-03').
miembro(mes, '2023-04').  ubicado_en('2023-04', '2023').  etiqueta('2023-04', '2023-04').
miembro(mes, '2023-05').  ubicado_en('2023-05', '2023').  etiqueta('2023-05', '2023-05').
miembro(mes, '2023-06').  ubicado_en('2023-06', '2023').  etiqueta('2023-06', '2023-06').
miembro(mes, '2023-07').  ubicado_en('2023-07', '2023').  etiqueta('2023-07', '2023-07').
miembro(mes, '2023-08').  ubicado_en('2023-08', '2023').  etiqueta('2023-08', '2023-08').
miembro(mes, '2023-09').  ubicado_en('2023-09', '2023').  etiqueta('2023-09', '2023-09').
miembro(mes, '2023-10').  ubicado_en('2023-10', '2023').  etiqueta('2023-10', '2023-10').
miembro(mes, '2023-11').  ubicado_en('2023-11', '2023').  etiqueta('2023-11', '2023-11').
miembro(mes, '2023-12').  ubicado_en('2023-12', '2023').  etiqueta('2023-12', '2023-12').
