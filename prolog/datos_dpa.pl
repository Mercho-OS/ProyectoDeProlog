:- encoding(utf8).
% datos_dpa.pl (generado por scripts/preparar_datos.py; no editar a mano)
% Miembros reales de los niveles, a partir de:
%   DPA 2026 del INEC (cdpa2026.xlsx): 24 provincias y 222 cantones
%   meses del anio 2023 cubiertos por las ventas del SRI
% miembro(Nivel, Miembro), ubicado_en(Miembro, Grupo), etiqueta(Miembro, Nombre)
% alias_base(Texto, Miembro): como puede escribirlo el usuario en un filtro
%   (minusculas, sin tildes, palabras separadas por un espacio)

:- discontiguous miembro/2, ubicado_en/2, etiqueta/2, alias_base/2.

miembro(pais, ecuador).
etiqueta(ecuador, 'Ecuador').
alias_base('ecuador', ecuador).

% Provincias
miembro(provincia, 'azuay').  ubicado_en('azuay', ecuador).  etiqueta('azuay', 'Azuay').  alias_base('azuay', 'azuay').
miembro(provincia, 'bolivar').  ubicado_en('bolivar', ecuador).  etiqueta('bolivar', 'Bolívar').  alias_base('bolivar', 'bolivar').
miembro(provincia, 'canar').  ubicado_en('canar', ecuador).  etiqueta('canar', 'Cañar').  alias_base('canar', 'canar').
miembro(provincia, 'carchi').  ubicado_en('carchi', ecuador).  etiqueta('carchi', 'Carchi').  alias_base('carchi', 'carchi').
miembro(provincia, 'chimborazo').  ubicado_en('chimborazo', ecuador).  etiqueta('chimborazo', 'Chimborazo').  alias_base('chimborazo', 'chimborazo').
miembro(provincia, 'cotopaxi').  ubicado_en('cotopaxi', ecuador).  etiqueta('cotopaxi', 'Cotopaxi').  alias_base('cotopaxi', 'cotopaxi').
miembro(provincia, 'el_oro').  ubicado_en('el_oro', ecuador).  etiqueta('el_oro', 'El Oro').  alias_base('el oro', 'el_oro').
miembro(provincia, 'esmeraldas').  ubicado_en('esmeraldas', ecuador).  etiqueta('esmeraldas', 'Esmeraldas').  alias_base('esmeraldas', 'esmeraldas').
miembro(provincia, 'galapagos').  ubicado_en('galapagos', ecuador).  etiqueta('galapagos', 'Galápagos').  alias_base('galapagos', 'galapagos').
miembro(provincia, 'guayas').  ubicado_en('guayas', ecuador).  etiqueta('guayas', 'Guayas').  alias_base('guayas', 'guayas').
miembro(provincia, 'imbabura').  ubicado_en('imbabura', ecuador).  etiqueta('imbabura', 'Imbabura').  alias_base('imbabura', 'imbabura').
miembro(provincia, 'loja').  ubicado_en('loja', ecuador).  etiqueta('loja', 'Loja').  alias_base('loja', 'loja').
miembro(provincia, 'los_rios').  ubicado_en('los_rios', ecuador).  etiqueta('los_rios', 'Los Ríos').  alias_base('los rios', 'los_rios').
miembro(provincia, 'manabi').  ubicado_en('manabi', ecuador).  etiqueta('manabi', 'Manabí').  alias_base('manabi', 'manabi').
miembro(provincia, 'morona_santiago').  ubicado_en('morona_santiago', ecuador).  etiqueta('morona_santiago', 'Morona Santiago').  alias_base('morona santiago', 'morona_santiago').
miembro(provincia, 'napo').  ubicado_en('napo', ecuador).  etiqueta('napo', 'Napo').  alias_base('napo', 'napo').
miembro(provincia, 'orellana').  ubicado_en('orellana', ecuador).  etiqueta('orellana', 'Orellana').  alias_base('orellana', 'orellana').
miembro(provincia, 'pastaza').  ubicado_en('pastaza', ecuador).  etiqueta('pastaza', 'Pastaza').  alias_base('pastaza', 'pastaza').
miembro(provincia, 'pichincha').  ubicado_en('pichincha', ecuador).  etiqueta('pichincha', 'Pichincha').  alias_base('pichincha', 'pichincha').
miembro(provincia, 'santa_elena').  ubicado_en('santa_elena', ecuador).  etiqueta('santa_elena', 'Santa Elena').  alias_base('santa elena', 'santa_elena').
miembro(provincia, 'santo_domingo_de_los_tsachilas').  ubicado_en('santo_domingo_de_los_tsachilas', ecuador).  etiqueta('santo_domingo_de_los_tsachilas', 'Santo Domingo De Los Tsáchilas').  alias_base('santo domingo de los tsachilas', 'santo_domingo_de_los_tsachilas').
miembro(provincia, 'sucumbios').  ubicado_en('sucumbios', ecuador).  etiqueta('sucumbios', 'Sucumbíos').  alias_base('sucumbios', 'sucumbios').
miembro(provincia, 'tungurahua').  ubicado_en('tungurahua', ecuador).  etiqueta('tungurahua', 'Tungurahua').  alias_base('tungurahua', 'tungurahua').
miembro(provincia, 'zamora_chinchipe').  ubicado_en('zamora_chinchipe', ecuador).  etiqueta('zamora_chinchipe', 'Zamora Chinchipe').  alias_base('zamora chinchipe', 'zamora_chinchipe').

% Nombres cortos de uso comun
alias_base('santo domingo', 'santo_domingo_de_los_tsachilas').
alias_base('quito', 'distrito_metropolitano_de_quito').
alias_base('jujan', 'alfredo_baquerizo_moreno_jujan').
alias_base('orellana canton', 'francisco_de_orellana').

% Cantones (codigo DPA en el comentario)
miembro(canton, 'cuenca').  ubicado_en('cuenca', 'azuay').  etiqueta('cuenca', 'Cuenca').  alias_base('cuenca', 'cuenca').  % 0101
miembro(canton, 'giron').  ubicado_en('giron', 'azuay').  etiqueta('giron', 'Girón').  alias_base('giron', 'giron').  % 0102
miembro(canton, 'gualaceo').  ubicado_en('gualaceo', 'azuay').  etiqueta('gualaceo', 'Gualaceo').  alias_base('gualaceo', 'gualaceo').  % 0103
miembro(canton, 'nabon').  ubicado_en('nabon', 'azuay').  etiqueta('nabon', 'Nabón').  alias_base('nabon', 'nabon').  % 0104
miembro(canton, 'paute').  ubicado_en('paute', 'azuay').  etiqueta('paute', 'Paute').  alias_base('paute', 'paute').  % 0105
miembro(canton, 'pucara').  ubicado_en('pucara', 'azuay').  etiqueta('pucara', 'Pucará').  alias_base('pucara', 'pucara').  % 0106
miembro(canton, 'san_fernando').  ubicado_en('san_fernando', 'azuay').  etiqueta('san_fernando', 'San Fernando').  alias_base('san fernando', 'san_fernando').  % 0107
miembro(canton, 'santa_isabel').  ubicado_en('santa_isabel', 'azuay').  etiqueta('santa_isabel', 'Santa Isabel').  alias_base('santa isabel', 'santa_isabel').  % 0108
miembro(canton, 'sigsig').  ubicado_en('sigsig', 'azuay').  etiqueta('sigsig', 'Sígsig').  alias_base('sigsig', 'sigsig').  % 0109
miembro(canton, 'ona').  ubicado_en('ona', 'azuay').  etiqueta('ona', 'Oña').  alias_base('ona', 'ona').  % 0110
miembro(canton, 'chordeleg').  ubicado_en('chordeleg', 'azuay').  etiqueta('chordeleg', 'Chordeleg').  alias_base('chordeleg', 'chordeleg').  % 0111
miembro(canton, 'el_pan').  ubicado_en('el_pan', 'azuay').  etiqueta('el_pan', 'El Pan').  alias_base('el pan', 'el_pan').  % 0112
miembro(canton, 'sevilla_de_oro').  ubicado_en('sevilla_de_oro', 'azuay').  etiqueta('sevilla_de_oro', 'Sevilla De Oro').  alias_base('sevilla de oro', 'sevilla_de_oro').  % 0113
miembro(canton, 'guachapala').  ubicado_en('guachapala', 'azuay').  etiqueta('guachapala', 'Guachapala').  alias_base('guachapala', 'guachapala').  % 0114
miembro(canton, 'camilo_ponce_enriquez').  ubicado_en('camilo_ponce_enriquez', 'azuay').  etiqueta('camilo_ponce_enriquez', 'Camilo Ponce Enríquez').  alias_base('camilo ponce enriquez', 'camilo_ponce_enriquez').  % 0115
miembro(canton, 'guaranda').  ubicado_en('guaranda', 'bolivar').  etiqueta('guaranda', 'Guaranda').  alias_base('guaranda', 'guaranda').  % 0201
miembro(canton, 'chillanes').  ubicado_en('chillanes', 'bolivar').  etiqueta('chillanes', 'Chillanes').  alias_base('chillanes', 'chillanes').  % 0202
miembro(canton, 'chimbo').  ubicado_en('chimbo', 'bolivar').  etiqueta('chimbo', 'Chimbo').  alias_base('chimbo', 'chimbo').  % 0203
miembro(canton, 'echeandia').  ubicado_en('echeandia', 'bolivar').  etiqueta('echeandia', 'Echeandía').  alias_base('echeandia', 'echeandia').  % 0204
miembro(canton, 'san_miguel').  ubicado_en('san_miguel', 'bolivar').  etiqueta('san_miguel', 'San Miguel').  alias_base('san miguel', 'san_miguel').  % 0205
miembro(canton, 'caluma').  ubicado_en('caluma', 'bolivar').  etiqueta('caluma', 'Caluma').  alias_base('caluma', 'caluma').  % 0206
miembro(canton, 'las_naves').  ubicado_en('las_naves', 'bolivar').  etiqueta('las_naves', 'Las Naves').  alias_base('las naves', 'las_naves').  % 0207
miembro(canton, 'azogues').  ubicado_en('azogues', 'canar').  etiqueta('azogues', 'Azogues').  alias_base('azogues', 'azogues').  % 0301
miembro(canton, 'biblian').  ubicado_en('biblian', 'canar').  etiqueta('biblian', 'Biblián').  alias_base('biblian', 'biblian').  % 0302
miembro(canton, 'canar_canton').  ubicado_en('canar_canton', 'canar').  etiqueta('canar_canton', 'Cañar').  alias_base('canar', 'canar_canton').  % 0303
miembro(canton, 'la_troncal').  ubicado_en('la_troncal', 'canar').  etiqueta('la_troncal', 'La Troncal').  alias_base('la troncal', 'la_troncal').  % 0304
miembro(canton, 'el_tambo').  ubicado_en('el_tambo', 'canar').  etiqueta('el_tambo', 'El Tambo').  alias_base('el tambo', 'el_tambo').  % 0305
miembro(canton, 'deleg').  ubicado_en('deleg', 'canar').  etiqueta('deleg', 'Déleg').  alias_base('deleg', 'deleg').  % 0306
miembro(canton, 'suscal').  ubicado_en('suscal', 'canar').  etiqueta('suscal', 'Suscal').  alias_base('suscal', 'suscal').  % 0307
miembro(canton, 'tulcan').  ubicado_en('tulcan', 'carchi').  etiqueta('tulcan', 'Tulcán').  alias_base('tulcan', 'tulcan').  % 0401
miembro(canton, 'bolivar_carchi').  ubicado_en('bolivar_carchi', 'carchi').  etiqueta('bolivar_carchi', 'Bolívar').  alias_base('bolivar', 'bolivar_carchi').  % 0402
miembro(canton, 'espejo').  ubicado_en('espejo', 'carchi').  etiqueta('espejo', 'Espejo').  alias_base('espejo', 'espejo').  % 0403
miembro(canton, 'mira').  ubicado_en('mira', 'carchi').  etiqueta('mira', 'Mira').  alias_base('mira', 'mira').  % 0404
miembro(canton, 'montufar').  ubicado_en('montufar', 'carchi').  etiqueta('montufar', 'Montúfar').  alias_base('montufar', 'montufar').  % 0405
miembro(canton, 'san_pedro_de_huaca').  ubicado_en('san_pedro_de_huaca', 'carchi').  etiqueta('san_pedro_de_huaca', 'San Pedro De Huaca').  alias_base('san pedro de huaca', 'san_pedro_de_huaca').  % 0406
miembro(canton, 'latacunga').  ubicado_en('latacunga', 'cotopaxi').  etiqueta('latacunga', 'Latacunga').  alias_base('latacunga', 'latacunga').  % 0501
miembro(canton, 'la_mana').  ubicado_en('la_mana', 'cotopaxi').  etiqueta('la_mana', 'La Maná').  alias_base('la mana', 'la_mana').  % 0502
miembro(canton, 'pangua').  ubicado_en('pangua', 'cotopaxi').  etiqueta('pangua', 'Pangua').  alias_base('pangua', 'pangua').  % 0503
miembro(canton, 'pujili').  ubicado_en('pujili', 'cotopaxi').  etiqueta('pujili', 'Pujilí').  alias_base('pujili', 'pujili').  % 0504
miembro(canton, 'salcedo').  ubicado_en('salcedo', 'cotopaxi').  etiqueta('salcedo', 'Salcedo').  alias_base('salcedo', 'salcedo').  % 0505
miembro(canton, 'saquisili').  ubicado_en('saquisili', 'cotopaxi').  etiqueta('saquisili', 'Saquisilí').  alias_base('saquisili', 'saquisili').  % 0506
miembro(canton, 'sigchos').  ubicado_en('sigchos', 'cotopaxi').  etiqueta('sigchos', 'Sigchos').  alias_base('sigchos', 'sigchos').  % 0507
miembro(canton, 'riobamba').  ubicado_en('riobamba', 'chimborazo').  etiqueta('riobamba', 'Riobamba').  alias_base('riobamba', 'riobamba').  % 0601
miembro(canton, 'alausi').  ubicado_en('alausi', 'chimborazo').  etiqueta('alausi', 'Alausí').  alias_base('alausi', 'alausi').  % 0602
miembro(canton, 'colta').  ubicado_en('colta', 'chimborazo').  etiqueta('colta', 'Colta').  alias_base('colta', 'colta').  % 0603
miembro(canton, 'chambo').  ubicado_en('chambo', 'chimborazo').  etiqueta('chambo', 'Chambo').  alias_base('chambo', 'chambo').  % 0604
miembro(canton, 'chunchi').  ubicado_en('chunchi', 'chimborazo').  etiqueta('chunchi', 'Chunchi').  alias_base('chunchi', 'chunchi').  % 0605
miembro(canton, 'guamote').  ubicado_en('guamote', 'chimborazo').  etiqueta('guamote', 'Guamote').  alias_base('guamote', 'guamote').  % 0606
miembro(canton, 'guano').  ubicado_en('guano', 'chimborazo').  etiqueta('guano', 'Guano').  alias_base('guano', 'guano').  % 0607
miembro(canton, 'pallatanga').  ubicado_en('pallatanga', 'chimborazo').  etiqueta('pallatanga', 'Pallatanga').  alias_base('pallatanga', 'pallatanga').  % 0608
miembro(canton, 'penipe').  ubicado_en('penipe', 'chimborazo').  etiqueta('penipe', 'Penipe').  alias_base('penipe', 'penipe').  % 0609
miembro(canton, 'cumanda').  ubicado_en('cumanda', 'chimborazo').  etiqueta('cumanda', 'Cumandá').  alias_base('cumanda', 'cumanda').  % 0610
miembro(canton, 'machala').  ubicado_en('machala', 'el_oro').  etiqueta('machala', 'Machala').  alias_base('machala', 'machala').  % 0701
miembro(canton, 'arenillas').  ubicado_en('arenillas', 'el_oro').  etiqueta('arenillas', 'Arenillas').  alias_base('arenillas', 'arenillas').  % 0702
miembro(canton, 'atahualpa').  ubicado_en('atahualpa', 'el_oro').  etiqueta('atahualpa', 'Atahualpa').  alias_base('atahualpa', 'atahualpa').  % 0703
miembro(canton, 'balsas').  ubicado_en('balsas', 'el_oro').  etiqueta('balsas', 'Balsas').  alias_base('balsas', 'balsas').  % 0704
miembro(canton, 'chilla').  ubicado_en('chilla', 'el_oro').  etiqueta('chilla', 'Chilla').  alias_base('chilla', 'chilla').  % 0705
miembro(canton, 'el_guabo').  ubicado_en('el_guabo', 'el_oro').  etiqueta('el_guabo', 'El Guabo').  alias_base('el guabo', 'el_guabo').  % 0706
miembro(canton, 'huaquillas').  ubicado_en('huaquillas', 'el_oro').  etiqueta('huaquillas', 'Huaquillas').  alias_base('huaquillas', 'huaquillas').  % 0707
miembro(canton, 'marcabeli').  ubicado_en('marcabeli', 'el_oro').  etiqueta('marcabeli', 'Marcabelí').  alias_base('marcabeli', 'marcabeli').  % 0708
miembro(canton, 'pasaje').  ubicado_en('pasaje', 'el_oro').  etiqueta('pasaje', 'Pasaje').  alias_base('pasaje', 'pasaje').  % 0709
miembro(canton, 'pinas').  ubicado_en('pinas', 'el_oro').  etiqueta('pinas', 'Piñas').  alias_base('pinas', 'pinas').  % 0710
miembro(canton, 'portovelo').  ubicado_en('portovelo', 'el_oro').  etiqueta('portovelo', 'Portovelo').  alias_base('portovelo', 'portovelo').  % 0711
miembro(canton, 'santa_rosa').  ubicado_en('santa_rosa', 'el_oro').  etiqueta('santa_rosa', 'Santa Rosa').  alias_base('santa rosa', 'santa_rosa').  % 0712
miembro(canton, 'zaruma').  ubicado_en('zaruma', 'el_oro').  etiqueta('zaruma', 'Zaruma').  alias_base('zaruma', 'zaruma').  % 0713
miembro(canton, 'las_lajas').  ubicado_en('las_lajas', 'el_oro').  etiqueta('las_lajas', 'Las Lajas').  alias_base('las lajas', 'las_lajas').  % 0714
miembro(canton, 'esmeraldas_canton').  ubicado_en('esmeraldas_canton', 'esmeraldas').  etiqueta('esmeraldas_canton', 'Esmeraldas').  alias_base('esmeraldas', 'esmeraldas_canton').  % 0801
miembro(canton, 'eloy_alfaro').  ubicado_en('eloy_alfaro', 'esmeraldas').  etiqueta('eloy_alfaro', 'Eloy Alfaro').  alias_base('eloy alfaro', 'eloy_alfaro').  % 0802
miembro(canton, 'muisne').  ubicado_en('muisne', 'esmeraldas').  etiqueta('muisne', 'Muisne').  alias_base('muisne', 'muisne').  % 0803
miembro(canton, 'quininde').  ubicado_en('quininde', 'esmeraldas').  etiqueta('quininde', 'Quinindé').  alias_base('quininde', 'quininde').  % 0804
miembro(canton, 'san_lorenzo').  ubicado_en('san_lorenzo', 'esmeraldas').  etiqueta('san_lorenzo', 'San Lorenzo').  alias_base('san lorenzo', 'san_lorenzo').  % 0805
miembro(canton, 'atacames').  ubicado_en('atacames', 'esmeraldas').  etiqueta('atacames', 'Atacames').  alias_base('atacames', 'atacames').  % 0806
miembro(canton, 'rioverde').  ubicado_en('rioverde', 'esmeraldas').  etiqueta('rioverde', 'Rioverde').  alias_base('rioverde', 'rioverde').  % 0807
miembro(canton, 'guayaquil').  ubicado_en('guayaquil', 'guayas').  etiqueta('guayaquil', 'Guayaquil').  alias_base('guayaquil', 'guayaquil').  % 0901
miembro(canton, 'alfredo_baquerizo_moreno_jujan').  ubicado_en('alfredo_baquerizo_moreno_jujan', 'guayas').  etiqueta('alfredo_baquerizo_moreno_jujan', 'Alfredo Baquerizo Moreno (Juján)').  alias_base('alfredo baquerizo moreno jujan', 'alfredo_baquerizo_moreno_jujan').  % 0902
miembro(canton, 'balao').  ubicado_en('balao', 'guayas').  etiqueta('balao', 'Balao').  alias_base('balao', 'balao').  % 0903
miembro(canton, 'balzar').  ubicado_en('balzar', 'guayas').  etiqueta('balzar', 'Balzar').  alias_base('balzar', 'balzar').  % 0904
miembro(canton, 'colimes').  ubicado_en('colimes', 'guayas').  etiqueta('colimes', 'Colimes').  alias_base('colimes', 'colimes').  % 0905
miembro(canton, 'daule').  ubicado_en('daule', 'guayas').  etiqueta('daule', 'Daule').  alias_base('daule', 'daule').  % 0906
miembro(canton, 'duran').  ubicado_en('duran', 'guayas').  etiqueta('duran', 'Durán').  alias_base('duran', 'duran').  % 0907
miembro(canton, 'el_empalme').  ubicado_en('el_empalme', 'guayas').  etiqueta('el_empalme', 'El Empalme').  alias_base('el empalme', 'el_empalme').  % 0908
miembro(canton, 'el_triunfo').  ubicado_en('el_triunfo', 'guayas').  etiqueta('el_triunfo', 'El Triunfo').  alias_base('el triunfo', 'el_triunfo').  % 0909
miembro(canton, 'milagro').  ubicado_en('milagro', 'guayas').  etiqueta('milagro', 'Milagro').  alias_base('milagro', 'milagro').  % 0910
miembro(canton, 'naranjal').  ubicado_en('naranjal', 'guayas').  etiqueta('naranjal', 'Naranjal').  alias_base('naranjal', 'naranjal').  % 0911
miembro(canton, 'naranjito').  ubicado_en('naranjito', 'guayas').  etiqueta('naranjito', 'Naranjito').  alias_base('naranjito', 'naranjito').  % 0912
miembro(canton, 'palestina').  ubicado_en('palestina', 'guayas').  etiqueta('palestina', 'Palestina').  alias_base('palestina', 'palestina').  % 0913
miembro(canton, 'pedro_carbo').  ubicado_en('pedro_carbo', 'guayas').  etiqueta('pedro_carbo', 'Pedro Carbo').  alias_base('pedro carbo', 'pedro_carbo').  % 0914
miembro(canton, 'samborondon').  ubicado_en('samborondon', 'guayas').  etiqueta('samborondon', 'Samborondón').  alias_base('samborondon', 'samborondon').  % 0916
miembro(canton, 'santa_lucia').  ubicado_en('santa_lucia', 'guayas').  etiqueta('santa_lucia', 'Santa Lucía').  alias_base('santa lucia', 'santa_lucia').  % 0918
miembro(canton, 'salitre').  ubicado_en('salitre', 'guayas').  etiqueta('salitre', 'Salitre').  alias_base('salitre', 'salitre').  % 0919
miembro(canton, 'san_jacinto_de_yaguachi').  ubicado_en('san_jacinto_de_yaguachi', 'guayas').  etiqueta('san_jacinto_de_yaguachi', 'San Jacinto De Yaguachi').  alias_base('san jacinto de yaguachi', 'san_jacinto_de_yaguachi').  % 0920
miembro(canton, 'playas').  ubicado_en('playas', 'guayas').  etiqueta('playas', 'Playas').  alias_base('playas', 'playas').  % 0921
miembro(canton, 'simon_bolivar').  ubicado_en('simon_bolivar', 'guayas').  etiqueta('simon_bolivar', 'Simón Bolívar').  alias_base('simon bolivar', 'simon_bolivar').  % 0922
miembro(canton, 'coronel_marcelino_mariduena').  ubicado_en('coronel_marcelino_mariduena', 'guayas').  etiqueta('coronel_marcelino_mariduena', 'Coronel Marcelino Maridueña').  alias_base('coronel marcelino mariduena', 'coronel_marcelino_mariduena').  % 0923
miembro(canton, 'lomas_de_sargentillo').  ubicado_en('lomas_de_sargentillo', 'guayas').  etiqueta('lomas_de_sargentillo', 'Lomas De Sargentillo').  alias_base('lomas de sargentillo', 'lomas_de_sargentillo').  % 0924
miembro(canton, 'nobol').  ubicado_en('nobol', 'guayas').  etiqueta('nobol', 'Nobol').  alias_base('nobol', 'nobol').  % 0925
miembro(canton, 'general_antonio_elizalde').  ubicado_en('general_antonio_elizalde', 'guayas').  etiqueta('general_antonio_elizalde', 'General Antonio Elizalde').  alias_base('general antonio elizalde', 'general_antonio_elizalde').  % 0927
miembro(canton, 'isidro_ayora').  ubicado_en('isidro_ayora', 'guayas').  etiqueta('isidro_ayora', 'Isidro Ayora').  alias_base('isidro ayora', 'isidro_ayora').  % 0928
miembro(canton, 'ibarra').  ubicado_en('ibarra', 'imbabura').  etiqueta('ibarra', 'Ibarra').  alias_base('ibarra', 'ibarra').  % 1001
miembro(canton, 'antonio_ante').  ubicado_en('antonio_ante', 'imbabura').  etiqueta('antonio_ante', 'Antonio Ante').  alias_base('antonio ante', 'antonio_ante').  % 1002
miembro(canton, 'cotacachi').  ubicado_en('cotacachi', 'imbabura').  etiqueta('cotacachi', 'Cotacachi').  alias_base('cotacachi', 'cotacachi').  % 1003
miembro(canton, 'otavalo').  ubicado_en('otavalo', 'imbabura').  etiqueta('otavalo', 'Otavalo').  alias_base('otavalo', 'otavalo').  % 1004
miembro(canton, 'pimampiro').  ubicado_en('pimampiro', 'imbabura').  etiqueta('pimampiro', 'Pimampiro').  alias_base('pimampiro', 'pimampiro').  % 1005
miembro(canton, 'san_miguel_de_urcuqui').  ubicado_en('san_miguel_de_urcuqui', 'imbabura').  etiqueta('san_miguel_de_urcuqui', 'San Miguel De Urcuquí').  alias_base('san miguel de urcuqui', 'san_miguel_de_urcuqui').  % 1006
miembro(canton, 'loja_canton').  ubicado_en('loja_canton', 'loja').  etiqueta('loja_canton', 'Loja').  alias_base('loja', 'loja_canton').  % 1101
miembro(canton, 'calvas').  ubicado_en('calvas', 'loja').  etiqueta('calvas', 'Calvas').  alias_base('calvas', 'calvas').  % 1102
miembro(canton, 'catamayo').  ubicado_en('catamayo', 'loja').  etiqueta('catamayo', 'Catamayo').  alias_base('catamayo', 'catamayo').  % 1103
miembro(canton, 'celica').  ubicado_en('celica', 'loja').  etiqueta('celica', 'Celica').  alias_base('celica', 'celica').  % 1104
miembro(canton, 'chaguarpamba').  ubicado_en('chaguarpamba', 'loja').  etiqueta('chaguarpamba', 'Chaguarpamba').  alias_base('chaguarpamba', 'chaguarpamba').  % 1105
miembro(canton, 'espindola').  ubicado_en('espindola', 'loja').  etiqueta('espindola', 'Espíndola').  alias_base('espindola', 'espindola').  % 1106
miembro(canton, 'gonzanama').  ubicado_en('gonzanama', 'loja').  etiqueta('gonzanama', 'Gonzanamá').  alias_base('gonzanama', 'gonzanama').  % 1107
miembro(canton, 'macara').  ubicado_en('macara', 'loja').  etiqueta('macara', 'Macará').  alias_base('macara', 'macara').  % 1108
miembro(canton, 'paltas').  ubicado_en('paltas', 'loja').  etiqueta('paltas', 'Paltas').  alias_base('paltas', 'paltas').  % 1109
miembro(canton, 'puyango').  ubicado_en('puyango', 'loja').  etiqueta('puyango', 'Puyango').  alias_base('puyango', 'puyango').  % 1110
miembro(canton, 'saraguro').  ubicado_en('saraguro', 'loja').  etiqueta('saraguro', 'Saraguro').  alias_base('saraguro', 'saraguro').  % 1111
miembro(canton, 'sozoranga').  ubicado_en('sozoranga', 'loja').  etiqueta('sozoranga', 'Sozoranga').  alias_base('sozoranga', 'sozoranga').  % 1112
miembro(canton, 'zapotillo').  ubicado_en('zapotillo', 'loja').  etiqueta('zapotillo', 'Zapotillo').  alias_base('zapotillo', 'zapotillo').  % 1113
miembro(canton, 'pindal').  ubicado_en('pindal', 'loja').  etiqueta('pindal', 'Pindal').  alias_base('pindal', 'pindal').  % 1114
miembro(canton, 'quilanga').  ubicado_en('quilanga', 'loja').  etiqueta('quilanga', 'Quilanga').  alias_base('quilanga', 'quilanga').  % 1115
miembro(canton, 'olmedo_loja').  ubicado_en('olmedo_loja', 'loja').  etiqueta('olmedo_loja', 'Olmedo').  alias_base('olmedo', 'olmedo_loja').  % 1116
miembro(canton, 'babahoyo').  ubicado_en('babahoyo', 'los_rios').  etiqueta('babahoyo', 'Babahoyo').  alias_base('babahoyo', 'babahoyo').  % 1201
miembro(canton, 'baba').  ubicado_en('baba', 'los_rios').  etiqueta('baba', 'Baba').  alias_base('baba', 'baba').  % 1202
miembro(canton, 'montalvo').  ubicado_en('montalvo', 'los_rios').  etiqueta('montalvo', 'Montalvo').  alias_base('montalvo', 'montalvo').  % 1203
miembro(canton, 'puebloviejo').  ubicado_en('puebloviejo', 'los_rios').  etiqueta('puebloviejo', 'Puebloviejo').  alias_base('puebloviejo', 'puebloviejo').  % 1204
miembro(canton, 'quevedo').  ubicado_en('quevedo', 'los_rios').  etiqueta('quevedo', 'Quevedo').  alias_base('quevedo', 'quevedo').  % 1205
miembro(canton, 'urdaneta').  ubicado_en('urdaneta', 'los_rios').  etiqueta('urdaneta', 'Urdaneta').  alias_base('urdaneta', 'urdaneta').  % 1206
miembro(canton, 'ventanas').  ubicado_en('ventanas', 'los_rios').  etiqueta('ventanas', 'Ventanas').  alias_base('ventanas', 'ventanas').  % 1207
miembro(canton, 'vinces').  ubicado_en('vinces', 'los_rios').  etiqueta('vinces', 'Vinces').  alias_base('vinces', 'vinces').  % 1208
miembro(canton, 'palenque').  ubicado_en('palenque', 'los_rios').  etiqueta('palenque', 'Palenque').  alias_base('palenque', 'palenque').  % 1209
miembro(canton, 'buena_fe').  ubicado_en('buena_fe', 'los_rios').  etiqueta('buena_fe', 'Buena Fe').  alias_base('buena fe', 'buena_fe').  % 1210
miembro(canton, 'valencia').  ubicado_en('valencia', 'los_rios').  etiqueta('valencia', 'Valencia').  alias_base('valencia', 'valencia').  % 1211
miembro(canton, 'mocache').  ubicado_en('mocache', 'los_rios').  etiqueta('mocache', 'Mocache').  alias_base('mocache', 'mocache').  % 1212
miembro(canton, 'quinsaloma').  ubicado_en('quinsaloma', 'los_rios').  etiqueta('quinsaloma', 'Quinsaloma').  alias_base('quinsaloma', 'quinsaloma').  % 1213
miembro(canton, 'portoviejo').  ubicado_en('portoviejo', 'manabi').  etiqueta('portoviejo', 'Portoviejo').  alias_base('portoviejo', 'portoviejo').  % 1301
miembro(canton, 'bolivar_manabi').  ubicado_en('bolivar_manabi', 'manabi').  etiqueta('bolivar_manabi', 'Bolívar').  alias_base('bolivar', 'bolivar_manabi').  % 1302
miembro(canton, 'chone').  ubicado_en('chone', 'manabi').  etiqueta('chone', 'Chone').  alias_base('chone', 'chone').  % 1303
miembro(canton, 'el_carmen').  ubicado_en('el_carmen', 'manabi').  etiqueta('el_carmen', 'El Carmen').  alias_base('el carmen', 'el_carmen').  % 1304
miembro(canton, 'flavio_alfaro').  ubicado_en('flavio_alfaro', 'manabi').  etiqueta('flavio_alfaro', 'Flavio Alfaro').  alias_base('flavio alfaro', 'flavio_alfaro').  % 1305
miembro(canton, 'jipijapa').  ubicado_en('jipijapa', 'manabi').  etiqueta('jipijapa', 'Jipijapa').  alias_base('jipijapa', 'jipijapa').  % 1306
miembro(canton, 'junin').  ubicado_en('junin', 'manabi').  etiqueta('junin', 'Junín').  alias_base('junin', 'junin').  % 1307
miembro(canton, 'manta').  ubicado_en('manta', 'manabi').  etiqueta('manta', 'Manta').  alias_base('manta', 'manta').  % 1308
miembro(canton, 'montecristi').  ubicado_en('montecristi', 'manabi').  etiqueta('montecristi', 'Montecristi').  alias_base('montecristi', 'montecristi').  % 1309
miembro(canton, 'pajan').  ubicado_en('pajan', 'manabi').  etiqueta('pajan', 'Paján').  alias_base('pajan', 'pajan').  % 1310
miembro(canton, 'pichincha_manabi').  ubicado_en('pichincha_manabi', 'manabi').  etiqueta('pichincha_manabi', 'Pichincha').  alias_base('pichincha', 'pichincha_manabi').  % 1311
miembro(canton, 'rocafuerte').  ubicado_en('rocafuerte', 'manabi').  etiqueta('rocafuerte', 'Rocafuerte').  alias_base('rocafuerte', 'rocafuerte').  % 1312
miembro(canton, 'santa_ana').  ubicado_en('santa_ana', 'manabi').  etiqueta('santa_ana', 'Santa Ana').  alias_base('santa ana', 'santa_ana').  % 1313
miembro(canton, 'sucre').  ubicado_en('sucre', 'manabi').  etiqueta('sucre', 'Sucre').  alias_base('sucre', 'sucre').  % 1314
miembro(canton, 'tosagua').  ubicado_en('tosagua', 'manabi').  etiqueta('tosagua', 'Tosagua').  alias_base('tosagua', 'tosagua').  % 1315
miembro(canton, '24_de_mayo').  ubicado_en('24_de_mayo', 'manabi').  etiqueta('24_de_mayo', '24 De Mayo').  alias_base('24 de mayo', '24_de_mayo').  % 1316
miembro(canton, 'pedernales').  ubicado_en('pedernales', 'manabi').  etiqueta('pedernales', 'Pedernales').  alias_base('pedernales', 'pedernales').  % 1317
miembro(canton, 'olmedo_manabi').  ubicado_en('olmedo_manabi', 'manabi').  etiqueta('olmedo_manabi', 'Olmedo').  alias_base('olmedo', 'olmedo_manabi').  % 1318
miembro(canton, 'puerto_lopez').  ubicado_en('puerto_lopez', 'manabi').  etiqueta('puerto_lopez', 'Puerto López').  alias_base('puerto lopez', 'puerto_lopez').  % 1319
miembro(canton, 'jama').  ubicado_en('jama', 'manabi').  etiqueta('jama', 'Jama').  alias_base('jama', 'jama').  % 1320
miembro(canton, 'jaramijo').  ubicado_en('jaramijo', 'manabi').  etiqueta('jaramijo', 'Jaramijó').  alias_base('jaramijo', 'jaramijo').  % 1321
miembro(canton, 'san_vicente').  ubicado_en('san_vicente', 'manabi').  etiqueta('san_vicente', 'San Vicente').  alias_base('san vicente', 'san_vicente').  % 1322
miembro(canton, 'morona').  ubicado_en('morona', 'morona_santiago').  etiqueta('morona', 'Morona').  alias_base('morona', 'morona').  % 1401
miembro(canton, 'gualaquiza').  ubicado_en('gualaquiza', 'morona_santiago').  etiqueta('gualaquiza', 'Gualaquiza').  alias_base('gualaquiza', 'gualaquiza').  % 1402
miembro(canton, 'limon_indanza').  ubicado_en('limon_indanza', 'morona_santiago').  etiqueta('limon_indanza', 'Limón Indanza').  alias_base('limon indanza', 'limon_indanza').  % 1403
miembro(canton, 'palora').  ubicado_en('palora', 'morona_santiago').  etiqueta('palora', 'Palora').  alias_base('palora', 'palora').  % 1404
miembro(canton, 'santiago').  ubicado_en('santiago', 'morona_santiago').  etiqueta('santiago', 'Santiago').  alias_base('santiago', 'santiago').  % 1405
miembro(canton, 'sucua').  ubicado_en('sucua', 'morona_santiago').  etiqueta('sucua', 'Sucúa').  alias_base('sucua', 'sucua').  % 1406
miembro(canton, 'huamboya').  ubicado_en('huamboya', 'morona_santiago').  etiqueta('huamboya', 'Huamboya').  alias_base('huamboya', 'huamboya').  % 1407
miembro(canton, 'san_juan_bosco').  ubicado_en('san_juan_bosco', 'morona_santiago').  etiqueta('san_juan_bosco', 'San Juan Bosco').  alias_base('san juan bosco', 'san_juan_bosco').  % 1408
miembro(canton, 'taisha').  ubicado_en('taisha', 'morona_santiago').  etiqueta('taisha', 'Taisha').  alias_base('taisha', 'taisha').  % 1409
miembro(canton, 'logrono').  ubicado_en('logrono', 'morona_santiago').  etiqueta('logrono', 'Logroño').  alias_base('logrono', 'logrono').  % 1410
miembro(canton, 'pablo_sexto').  ubicado_en('pablo_sexto', 'morona_santiago').  etiqueta('pablo_sexto', 'Pablo Sexto').  alias_base('pablo sexto', 'pablo_sexto').  % 1411
miembro(canton, 'tiwintza').  ubicado_en('tiwintza', 'morona_santiago').  etiqueta('tiwintza', 'Tiwintza').  alias_base('tiwintza', 'tiwintza').  % 1412
miembro(canton, 'sevilla_don_bosco').  ubicado_en('sevilla_don_bosco', 'morona_santiago').  etiqueta('sevilla_don_bosco', 'Sevilla Don Bosco').  alias_base('sevilla don bosco', 'sevilla_don_bosco').  % 1413
miembro(canton, 'tena').  ubicado_en('tena', 'napo').  etiqueta('tena', 'Tena').  alias_base('tena', 'tena').  % 1501
miembro(canton, 'archidona').  ubicado_en('archidona', 'napo').  etiqueta('archidona', 'Archidona').  alias_base('archidona', 'archidona').  % 1503
miembro(canton, 'el_chaco').  ubicado_en('el_chaco', 'napo').  etiqueta('el_chaco', 'El Chaco').  alias_base('el chaco', 'el_chaco').  % 1504
miembro(canton, 'quijos').  ubicado_en('quijos', 'napo').  etiqueta('quijos', 'Quijos').  alias_base('quijos', 'quijos').  % 1507
miembro(canton, 'carlos_julio_arosemena_tola').  ubicado_en('carlos_julio_arosemena_tola', 'napo').  etiqueta('carlos_julio_arosemena_tola', 'Carlos Julio Arosemena Tola').  alias_base('carlos julio arosemena tola', 'carlos_julio_arosemena_tola').  % 1509
miembro(canton, 'pastaza_canton').  ubicado_en('pastaza_canton', 'pastaza').  etiqueta('pastaza_canton', 'Pastaza').  alias_base('pastaza', 'pastaza_canton').  % 1601
miembro(canton, 'mera').  ubicado_en('mera', 'pastaza').  etiqueta('mera', 'Mera').  alias_base('mera', 'mera').  % 1602
miembro(canton, 'santa_clara').  ubicado_en('santa_clara', 'pastaza').  etiqueta('santa_clara', 'Santa Clara').  alias_base('santa clara', 'santa_clara').  % 1603
miembro(canton, 'arajuno').  ubicado_en('arajuno', 'pastaza').  etiqueta('arajuno', 'Arajuno').  alias_base('arajuno', 'arajuno').  % 1604
miembro(canton, 'distrito_metropolitano_de_quito').  ubicado_en('distrito_metropolitano_de_quito', 'pichincha').  etiqueta('distrito_metropolitano_de_quito', 'Distrito Metropolitano De Quito').  alias_base('distrito metropolitano de quito', 'distrito_metropolitano_de_quito').  % 1701
miembro(canton, 'cayambe').  ubicado_en('cayambe', 'pichincha').  etiqueta('cayambe', 'Cayambe').  alias_base('cayambe', 'cayambe').  % 1702
miembro(canton, 'mejia').  ubicado_en('mejia', 'pichincha').  etiqueta('mejia', 'Mejía').  alias_base('mejia', 'mejia').  % 1703
miembro(canton, 'pedro_moncayo').  ubicado_en('pedro_moncayo', 'pichincha').  etiqueta('pedro_moncayo', 'Pedro Moncayo').  alias_base('pedro moncayo', 'pedro_moncayo').  % 1704
miembro(canton, 'ruminahui').  ubicado_en('ruminahui', 'pichincha').  etiqueta('ruminahui', 'Rumiñahui').  alias_base('ruminahui', 'ruminahui').  % 1705
miembro(canton, 'san_miguel_de_los_bancos').  ubicado_en('san_miguel_de_los_bancos', 'pichincha').  etiqueta('san_miguel_de_los_bancos', 'San Miguel De Los Bancos').  alias_base('san miguel de los bancos', 'san_miguel_de_los_bancos').  % 1707
miembro(canton, 'pedro_vicente_maldonado').  ubicado_en('pedro_vicente_maldonado', 'pichincha').  etiqueta('pedro_vicente_maldonado', 'Pedro Vicente Maldonado').  alias_base('pedro vicente maldonado', 'pedro_vicente_maldonado').  % 1708
miembro(canton, 'puerto_quito').  ubicado_en('puerto_quito', 'pichincha').  etiqueta('puerto_quito', 'Puerto Quito').  alias_base('puerto quito', 'puerto_quito').  % 1709
miembro(canton, 'ambato').  ubicado_en('ambato', 'tungurahua').  etiqueta('ambato', 'Ambato').  alias_base('ambato', 'ambato').  % 1801
miembro(canton, 'banos_de_agua_santa').  ubicado_en('banos_de_agua_santa', 'tungurahua').  etiqueta('banos_de_agua_santa', 'Baños De Agua Santa').  alias_base('banos de agua santa', 'banos_de_agua_santa').  % 1802
miembro(canton, 'cevallos').  ubicado_en('cevallos', 'tungurahua').  etiqueta('cevallos', 'Cevallos').  alias_base('cevallos', 'cevallos').  % 1803
miembro(canton, 'mocha').  ubicado_en('mocha', 'tungurahua').  etiqueta('mocha', 'Mocha').  alias_base('mocha', 'mocha').  % 1804
miembro(canton, 'patate').  ubicado_en('patate', 'tungurahua').  etiqueta('patate', 'Patate').  alias_base('patate', 'patate').  % 1805
miembro(canton, 'quero').  ubicado_en('quero', 'tungurahua').  etiqueta('quero', 'Quero').  alias_base('quero', 'quero').  % 1806
miembro(canton, 'san_pedro_de_pelileo').  ubicado_en('san_pedro_de_pelileo', 'tungurahua').  etiqueta('san_pedro_de_pelileo', 'San Pedro De Pelileo').  alias_base('san pedro de pelileo', 'san_pedro_de_pelileo').  % 1807
miembro(canton, 'santiago_de_pillaro').  ubicado_en('santiago_de_pillaro', 'tungurahua').  etiqueta('santiago_de_pillaro', 'Santiago De Píllaro').  alias_base('santiago de pillaro', 'santiago_de_pillaro').  % 1808
miembro(canton, 'tisaleo').  ubicado_en('tisaleo', 'tungurahua').  etiqueta('tisaleo', 'Tisaleo').  alias_base('tisaleo', 'tisaleo').  % 1809
miembro(canton, 'zamora').  ubicado_en('zamora', 'zamora_chinchipe').  etiqueta('zamora', 'Zamora').  alias_base('zamora', 'zamora').  % 1901
miembro(canton, 'chinchipe').  ubicado_en('chinchipe', 'zamora_chinchipe').  etiqueta('chinchipe', 'Chinchipe').  alias_base('chinchipe', 'chinchipe').  % 1902
miembro(canton, 'nangaritza').  ubicado_en('nangaritza', 'zamora_chinchipe').  etiqueta('nangaritza', 'Nangaritza').  alias_base('nangaritza', 'nangaritza').  % 1903
miembro(canton, 'yacuambi').  ubicado_en('yacuambi', 'zamora_chinchipe').  etiqueta('yacuambi', 'Yacuambi').  alias_base('yacuambi', 'yacuambi').  % 1904
miembro(canton, 'yantzaza').  ubicado_en('yantzaza', 'zamora_chinchipe').  etiqueta('yantzaza', 'Yantzaza').  alias_base('yantzaza', 'yantzaza').  % 1905
miembro(canton, 'el_pangui').  ubicado_en('el_pangui', 'zamora_chinchipe').  etiqueta('el_pangui', 'El Pangui').  alias_base('el pangui', 'el_pangui').  % 1906
miembro(canton, 'centinela_del_condor').  ubicado_en('centinela_del_condor', 'zamora_chinchipe').  etiqueta('centinela_del_condor', 'Centinela Del Cóndor').  alias_base('centinela del condor', 'centinela_del_condor').  % 1907
miembro(canton, 'palanda').  ubicado_en('palanda', 'zamora_chinchipe').  etiqueta('palanda', 'Palanda').  alias_base('palanda', 'palanda').  % 1908
miembro(canton, 'paquisha').  ubicado_en('paquisha', 'zamora_chinchipe').  etiqueta('paquisha', 'Paquisha').  alias_base('paquisha', 'paquisha').  % 1909
miembro(canton, 'san_cristobal').  ubicado_en('san_cristobal', 'galapagos').  etiqueta('san_cristobal', 'San Cristóbal').  alias_base('san cristobal', 'san_cristobal').  % 2001
miembro(canton, 'isabela').  ubicado_en('isabela', 'galapagos').  etiqueta('isabela', 'Isabela').  alias_base('isabela', 'isabela').  % 2002
miembro(canton, 'santa_cruz').  ubicado_en('santa_cruz', 'galapagos').  etiqueta('santa_cruz', 'Santa Cruz').  alias_base('santa cruz', 'santa_cruz').  % 2003
miembro(canton, 'lago_agrio').  ubicado_en('lago_agrio', 'sucumbios').  etiqueta('lago_agrio', 'Lago Agrio').  alias_base('lago agrio', 'lago_agrio').  % 2101
miembro(canton, 'gonzalo_pizarro').  ubicado_en('gonzalo_pizarro', 'sucumbios').  etiqueta('gonzalo_pizarro', 'Gonzalo Pizarro').  alias_base('gonzalo pizarro', 'gonzalo_pizarro').  % 2102
miembro(canton, 'putumayo').  ubicado_en('putumayo', 'sucumbios').  etiqueta('putumayo', 'Putumayo').  alias_base('putumayo', 'putumayo').  % 2103
miembro(canton, 'shushufindi').  ubicado_en('shushufindi', 'sucumbios').  etiqueta('shushufindi', 'Shushufindi').  alias_base('shushufindi', 'shushufindi').  % 2104
miembro(canton, 'sucumbios_canton').  ubicado_en('sucumbios_canton', 'sucumbios').  etiqueta('sucumbios_canton', 'Sucumbíos').  alias_base('sucumbios', 'sucumbios_canton').  % 2105
miembro(canton, 'cascales').  ubicado_en('cascales', 'sucumbios').  etiqueta('cascales', 'Cascales').  alias_base('cascales', 'cascales').  % 2106
miembro(canton, 'cuyabeno').  ubicado_en('cuyabeno', 'sucumbios').  etiqueta('cuyabeno', 'Cuyabeno').  alias_base('cuyabeno', 'cuyabeno').  % 2107
miembro(canton, 'francisco_de_orellana').  ubicado_en('francisco_de_orellana', 'orellana').  etiqueta('francisco_de_orellana', 'Francisco De Orellana').  alias_base('francisco de orellana', 'francisco_de_orellana').  % 2201
miembro(canton, 'aguarico').  ubicado_en('aguarico', 'orellana').  etiqueta('aguarico', 'Aguarico').  alias_base('aguarico', 'aguarico').  % 2202
miembro(canton, 'la_joya_de_los_sachas').  ubicado_en('la_joya_de_los_sachas', 'orellana').  etiqueta('la_joya_de_los_sachas', 'La Joya De Los Sachas').  alias_base('la joya de los sachas', 'la_joya_de_los_sachas').  % 2203
miembro(canton, 'loreto').  ubicado_en('loreto', 'orellana').  etiqueta('loreto', 'Loreto').  alias_base('loreto', 'loreto').  % 2204
miembro(canton, 'santo_domingo').  ubicado_en('santo_domingo', 'santo_domingo_de_los_tsachilas').  etiqueta('santo_domingo', 'Santo Domingo').  alias_base('santo domingo', 'santo_domingo').  % 2301
miembro(canton, 'la_concordia').  ubicado_en('la_concordia', 'santo_domingo_de_los_tsachilas').  etiqueta('la_concordia', 'La Concordia').  alias_base('la concordia', 'la_concordia').  % 2302
miembro(canton, 'santa_elena_canton').  ubicado_en('santa_elena_canton', 'santa_elena').  etiqueta('santa_elena_canton', 'Santa Elena').  alias_base('santa elena', 'santa_elena_canton').  % 2401
miembro(canton, 'la_libertad').  ubicado_en('la_libertad', 'santa_elena').  etiqueta('la_libertad', 'La Libertad').  alias_base('la libertad', 'la_libertad').  % 2402
miembro(canton, 'salinas').  ubicado_en('salinas', 'santa_elena').  etiqueta('salinas', 'Salinas').  alias_base('salinas', 'salinas').  % 2403

% Tiempo: meses de 2023
miembro(anio, '2023').
etiqueta('2023', '2023').  alias_base('2023', '2023').
miembro(mes, '2023-01').  ubicado_en('2023-01', '2023').  etiqueta('2023-01', '2023-01').  alias_base('enero', '2023-01').
miembro(mes, '2023-02').  ubicado_en('2023-02', '2023').  etiqueta('2023-02', '2023-02').  alias_base('febrero', '2023-02').
miembro(mes, '2023-03').  ubicado_en('2023-03', '2023').  etiqueta('2023-03', '2023-03').  alias_base('marzo', '2023-03').
miembro(mes, '2023-04').  ubicado_en('2023-04', '2023').  etiqueta('2023-04', '2023-04').  alias_base('abril', '2023-04').
miembro(mes, '2023-05').  ubicado_en('2023-05', '2023').  etiqueta('2023-05', '2023-05').  alias_base('mayo', '2023-05').
miembro(mes, '2023-06').  ubicado_en('2023-06', '2023').  etiqueta('2023-06', '2023-06').  alias_base('junio', '2023-06').
miembro(mes, '2023-07').  ubicado_en('2023-07', '2023').  etiqueta('2023-07', '2023-07').  alias_base('julio', '2023-07').
miembro(mes, '2023-08').  ubicado_en('2023-08', '2023').  etiqueta('2023-08', '2023-08').  alias_base('agosto', '2023-08').
miembro(mes, '2023-09').  ubicado_en('2023-09', '2023').  etiqueta('2023-09', '2023-09').  alias_base('septiembre', '2023-09').
miembro(mes, '2023-10').  ubicado_en('2023-10', '2023').  etiqueta('2023-10', '2023-10').  alias_base('octubre', '2023-10').
miembro(mes, '2023-11').  ubicado_en('2023-11', '2023').  etiqueta('2023-11', '2023-11').  alias_base('noviembre', '2023-11').
miembro(mes, '2023-12').  ubicado_en('2023-12', '2023').  etiqueta('2023-12', '2023-12').  alias_base('diciembre', '2023-12').
