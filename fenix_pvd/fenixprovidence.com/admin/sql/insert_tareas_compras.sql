-- ============================================================
--  FÉNIX BAR LOUNGE — Lista de Compra de Materiales
--  Basado en: Render conceptual + Planimetría 68.4 m²
--  Insertadas como TAREAS con categoria = 'Compras'
--  Fecha: 2026-04-01 · Providence, Rhode Island
-- ============================================================
--  IMPORTANTE: Ajustar responsable_id y creado_por (id=1 = René Toro / Admin)
-- ============================================================

SET @admin = 1;  -- id de René Toro en usuarios

-- ============================================================
--  1. OBRA Y CONSTRUCCIÓN
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Construcción y terminación de barra (estructura + carpintería)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Barra 3.00 x 3.20 m. Estructura metálica interna, terminación en madera oscura con frente estriado. Incluye espacio botellera 0.90 m paso staff. Frente clientes 1.10 m. Ver render: panel frontal con logo Fénix iluminado.',
 @admin),

('Instalación piso concreto pulido oscuro (50 m²)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Superficie total aprox. 53.5 m² (salón). Acabado polished concrete gris oscuro/antracita. Ver render: piso brillante con reflejos ámbar. Incluye nivelación previa.',
 @admin),

('Pintura interior paredes y techo (negro/grafito oscuro)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Paredes y cielo en negro mate o grafito muy oscuro. ~90 m² estimado (paredes + techo 68.4 m²). Ver render: ambiente oscuro total para resaltar iluminación LED.',
 @admin),

('Plataforma elevada zona DJ (+15 cm, 2.00 x 2.00 m)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Tarima 2.00 x 2.00 m con elevación de 15 cm según planimetría. Terminación coordinada con piso general. Incluye rampa de acceso si se requiere por normativa.',
 @admin),

('Reforma Baño Standard (2.10 x 1.50 m)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Demolición y revestimiento completo. Azulejo oscuro coordinado con concepto. Incluye ventilación. Ver plano: zona superior izquierda del local.',
 @admin),

('Reforma Baño ADA Accesible (1.83 x 2.13 m)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Baño accesible con radio de giro ø1.50 m según normativa. Puerta mínima 90 cm. Espacio libre lateral 80 cm. Barras de apoyo. Ver planimetría superior derecha.',
 @admin),

('Construcción área de pase / ventana de servicio (1.20 x 1.40 m)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Ventana de pase entre cocina y salón. Countertop acero inox. Dimensiones según plano. Incluye protección vidrio/acrílico si requiere normativa sanitaria.',
 @admin),

('Instalación sistema de extracción cocina (campana + ductos)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Campana extractora profesional + ductos al exterior. Cumplir código sanitario Providence RI. Cocina 2.30 x 2.00 m. Incluir revisión de ventilación según normativa.',
 @admin),

('Instalación tabiques/jardineras separadoras zona VIP (4 unidades)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Separadores vegetales entre sectores VIP según plano. Ver render: plantas tropicales en maceteros integrados que delimitan cada zona VIP lateralmente. Estructura metálica o madera oscura.',
 @admin),

('Instalación tablero eléctrico + cableado general (68.4 m²)',
 'Obra', 'Compras', 'alta', 'pendiente',
 'Tablero de distribución con diferencial y térmicos. Cableado completo para iluminación, equipos cocina, DJ y barra. Según código eléctrico Providence RI. Incluir circuitos separados por zona.',
 @admin);

-- ============================================================
--  2. BARRA — ESTRUCTURA Y EQUIPAMIENTO
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Countertop barra: cuarzo o granito negro (3.00 m x 0.60 m)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Superficie de trabajo principal de la barra. Material: cuarzo engineered stone negro o granito. 3.00 m largo x 0.60 m profundidad + 0.05 vuelo. Ver render: superficie brillante oscura.',
 @admin),

('Botellera retroiluminada pared izquierda (3 niveles, 3.00 m lineal)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Estantería empotrada en muro izquierdo, 3 niveles de botellas. Retroiluminación LED cálida. Ver render: toda la pared izquierda cubierta de botellas retroiluminadas. Aprox 3.00 m ancho x 2.20 m alto.',
 @admin),

('Fregadero 2 pozas + grifería profesional bar (hand sink)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Pila doble de acero inox empotrada en barra. Grifería mezcladora profesional. Incluye trampa y conexión a alcantarillado. Ver plano: hand sink marcado en área de cocina/barra.',
 @admin),

('Máquina de hielo profesional (min. 50 kg/día)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Máquina de hielo en cubos o media luna. Ubicación: zona hielo/preparación (ver plano). Requiere conexión agua y desagüe. Marcas sugeridas: Scotsman, Hoshizaki, Ice-O-Matic.',
 @admin),

('Refrigerador bajo mesón (2 unidades)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Bajo mesón refrigerado para cervezas y mixers. 2 unidades de 60 cm de ancho c/u. Temperatura 2-8°C. Puerta corrediza preferida para acceso rápido.',
 @admin),

('Mesa de preparación acero inoxidable (90 x 60 cm)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Mesa de trabajo en zona de preparación de la barra (0.90 m paso staff según plano). Acero inox 304. Incluye repisa inferior si es posible.',
 @admin),

('Copero/escurridor de cristalería (overhead glass rack)',
 'Barra', 'Compras', 'media', 'pendiente',
 'Rack aéreo para copas y vasos sobre la barra. Acero inox. Largo aprox. 1.50 m. Instalación empotrada en cielo de la barra.',
 @admin),

('Taburetes de barra negros, alto, con base metálica (10 unidades)',
 'Barra', 'Compras', 'alta', 'pendiente',
 'Bar stools de altura ~75-80 cm. Asiento tapizado negro o cuero sintético. Base metálica negra o cromo oscuro. Ver render: ~8-10 taburetes frente a la barra. Capacidad silla: 120 kg mín.',
 @admin),

('Alfombra antideslizante paso de staff (0.90 x 3.20 m)',
 'Barra', 'Compras', 'media', 'pendiente',
 'Alfombra antifatiga/antideslizante negra para zona de trabajo detrás de la barra. 0.90 m ancho x 3.20 m largo según plano. Material: goma perforada.',
 @admin);

-- ============================================================
--  3. MOBILIARIO — SALÓN
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Mesas cuadradas oscuras 75 x 75 cm (6 unidades)',
 'Mobiliario Salón', 'Compras', 'alta', 'pendiente',
 'Mesas de salón según planimetría. Color: negro o madera oscura. Base metálica negra. 0.75 x 0.75 m x 0.75 m alto. Ver render: mesas compactas con portavelas en pasillo central.',
 @admin),

('Sillas negras tapizadas para salón (24 unidades — 4 por mesa)',
 'Mobiliario Salón', 'Compras', 'alta', 'pendiente',
 'Silla tipo bucket o tulip, tapizado negro, estructura metálica negra. Apilables preferible. Ver render: sillas compactas alrededor de mesas cuadradas. 24 unidades (6 mesas × 4 sillas).',
 @admin),

('Portavelas/candelabros de mesa (12 unidades)',
 'Mobiliario Salón', 'Compras', 'media', 'pendiente',
 'Portavelas de vidrio o metal, bajo perfil. 2 por mesa = 12 unidades. Ver render: velas cálidas sobre cada mesa del salón. Incluir velas tea light recargables LED si se prefiere mantenimiento bajo.',
 @admin);

-- ============================================================
--  4. MOBILIARIO — VIP
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Sofás lounge 2-3 plazas para zonas VIP (8 unidades)',
 'Mobiliario VIP', 'Compras', 'alta', 'pendiente',
 'Sofás para 4 sectores VIP (VIP1-VIP4). 2 sofás por sector = 8 unidades. Tapizado gris oscuro/charcoal o negro. Ver render: sofás en zona derecha, profundos y bajos. Medidas: aprox. 1.80 m ancho x 0.85 m prof.',
 @admin),

('Mesas bajas VIP rectangulares (4 unidades)',
 'Mobiliario VIP', 'Compras', 'alta', 'pendiente',
 '1 mesa baja por sector VIP = 4 unidades. Material: negro/madera oscura. Medidas aprox. 0.80 x 0.50 m. Altura: 40-45 cm. Ver render: mesas con portavelas y decoración en zonas VIP.',
 @admin),

('Cojines decorativos grises/charcoal para sofás VIP (24 unidades)',
 'Mobiliario VIP', 'Compras', 'media', 'pendiente',
 '~3 cojines por sofá = 24 cojines. Combinación gris oscuro, gris claro, y tono cálido. Funda lavable. Ver render: abundancia de cojines en sofás VIP y VIP Abierto.',
 @admin),

('Paneles señalética VIP acrílico con retroiluminación (8 unidades)',
 'Mobiliario VIP', 'Compras', 'alta', 'pendiente',
 '2 paneles por zona VIP = 8 unidades. Acrílico transparente o negro con texto "VIP" grabado/impreso. LED perimetral integrado. Ver render: paneles blancos/iluminados en bordes de cada zona VIP.',
 @admin),

('Sofá seccional VIP Abierto (zona DJ, 2.10 x 2.00 m)',
 'Mobiliario VIP', 'Compras', 'alta', 'pendiente',
 'Sofá seccional L o U para zona VIP Abierto junto a DJ. Tapizado gris oscuro. Área aprox. 2.10 x 2.00 m. Ver render: zona VIP Abierto a la izquierda con sofás amplios.',
 @admin),

('Mesa central lounge VIP Abierto (1 unidad)',
 'Mobiliario VIP', 'Compras', 'media', 'pendiente',
 'Mesa de centro baja para zona VIP Abierto. Material negro/oscuro. Aprox. 0.60 x 0.60 m x 0.40 m alto. Coordinada con sofá seccional.',
 @admin);

-- ============================================================
--  5. ZONA DJ
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Mesa/consola DJ profesional (2.00 m)',
 'Zona DJ', 'Compras', 'alta', 'pendiente',
 'Mesa DJ de 2.00 m de ancho coordinada con espacio 2.00 x 2.00 m del plano. Diseño: acabado negro. Ver render: setup DJ visible en zona elevada izquierda. Con bandeja y compartimentos para equipo.',
 @admin),

('Rack de equipos DJ (amplificador, mixer, controlador)',
 'Zona DJ', 'Compras', 'alta', 'pendiente',
 'Rack de 6-8 unidades para equipos DJ. Incluye: mixer profesional 4 canales, controlador DJ, amplificador de potencia. Especificaciones según requerimiento técnico del DJ.',
 @admin),

('Monitor de retorno DJ (2 unidades)',
 'Zona DJ', 'Compras', 'media', 'pendiente',
 'Monitores de escenario tipo wedge o compact. 1 par para DJ. 200-300W RMS mínimo. Coordinado con sistema de audio general del local.',
 @admin);

-- ============================================================
--  6. ILUMINACIÓN
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Tira LED roja RGB perimetral techo (30 metros lineales)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'LED strip RGB para recorrido perimetral del techo. Color principal: rojo (ver render: tiras rojas a ambos lados del techo formando un corredor de luz). Controlador DMX o WiFi. Mínimo 14.4W/m. IP20.',
 @admin),

('Tira LED cálida/ámbar bajo barra (5 metros lineales)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'LED strip 2700K-3000K bajo el countertop de la barra. Ver render: luz ámbar cálida en la base de la barra que ilumina hacia el piso. Creando efecto flotante. Mínimo 14.4W/m.',
 @admin),

('Tira LED cálida piso/zócalo perimetral salón (25 metros lineales)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'LED strip 2700K en zócalo perimetral del salón para acento al piso. Ver render: luz ámbar cálida en la base de las paredes. Incluye perfil aluminio para terminación profesional.',
 @admin),

('Downlights/focos empotrados techo (20 unidades)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'Luminarias empotradas tipo downlight. 7-10W LED, temperatura 2700-3000K para ambiente cálido. Ver render: focos circulares en el techo. Espaciado aprox. 1.2-1.5 m. Incluir driver regulable (dimmeable).',
 @admin),

('Spots direccionales/decorativos (8 unidades)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'Focos dicroicos o PAR adjustables para iluminar zonas VIP y pared botellera. Ver render: iluminación focalizada en plantas y zonas de acento. Tipo track o superficie. Dimmeable.',
 @admin),

('Letrero FÉNIX retroiluminado LED — área de fotos (1 unidad)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'Letrero "FÉNIX LOUNGE BAR" retroiluminado para zona de fotos (3.12 m ancho, ver plano). Fondo metálico, letras metálicas o acrílico con LED perimetral dorado. Ver render: logo dorado al fondo. Pieza clave de branding.',
 @admin),

('Logo FÉNIX iluminado pared barra (1 unidad)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'Logo del ave Fénix dorado con luz LED integrada. Montado en frente de la barra. Ver render: logo ámbar/dorado grande en el panel frontal de la barra. Acrílico cortado con retroiluminación.',
 @admin),

('Controlador/dimmer sistema de iluminación (1 sistema)',
 'Iluminación', 'Compras', 'alta', 'pendiente',
 'Sistema de control de iluminación centralizado. Mínimo 4 circuitos independientes: techo rojo, zócalo, downlights, zonas VIP. Compatible con smartphone o panel táctil. Opción: DMX o sistema Lutron.',
 @admin);

-- ============================================================
--  7. AUDIO Y TECNOLOGÍA
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Sistema de audio ambiental (amplificador + parlantes empotrados)',
 'Audio y Tech', 'Compras', 'alta', 'pendiente',
 'Sistema de sonido ambiental para todo el local (68.4 m²). Mínimo 4 parlantes empotrados en techo + 2 de zona VIP. Amplificador de distribución 100V. Potencia mínima: 300W total. Marcas sugeridas: JBL, QSC.',
 @admin),

('Cámaras de seguridad CCTV (4 unidades + grabador)',
 'Audio y Tech', 'Compras', 'media', 'pendiente',
 '4 cámaras IP 1080p para cobertura del local. Incluir: entrada principal, barra, salón y zona DJ. Grabador NVR + almacenamiento 30 días. Acceso remoto vía app.',
 @admin),

('Router WiFi profesional (cobertura 70+ m²)',
 'Audio y Tech', 'Compras', 'media', 'pendiente',
 'Router WiFi 802.11ac o WiFi 6. Cobertura mínima 70 m². Red separada: staff y clientes. Opción: UniFi de Ubiquiti para cobertura uniforme.',
 @admin),

('Sistema POS/tablet punto de venta (2 unidades)',
 'Audio y Tech', 'Compras', 'alta', 'pendiente',
 '2 tablets para sistema POS integrado con Fénix App. Soporte de escritorio + cubierta protectora. Incluir impresora de ticket si se requiere para cocina.',
 @admin);

-- ============================================================
--  8. COCINA — EQUIPAMIENTO
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Mesón acero inoxidable cocina (2.30 m x 0.60 m)',
 'Cocina', 'Compras', 'alta', 'pendiente',
 'Mesa de trabajo principal cocina 2.30 x 0.60 m según plano. Acero inox 304, espesor 1.2 mm mínimo. Con repisa inferior. Altura estándar 0.85 m.',
 @admin),

('Cocina/plancha profesional (4 fogones o 2 fogones + plancha)',
 'Cocina', 'Compras', 'alta', 'pendiente',
 'Equipo de cocción para menú de bar-lounge. Opción: 4 fogones a gas + plancha. O plancha doble + 2 fogones. Según menú final a definir. Incluir conección a gas.',
 @admin),

('Campana extractora cocina (2.30 m)',
 'Cocina', 'Compras', 'alta', 'pendiente',
 'Campana de extracción alineada con la cocina (2.30 m). Caudal mínimo: 800 m³/h. Incluir filtros de grasa y motor. Coordinar ducto de salida con obra (extractor ya en lista de construcción).',
 @admin),

('Lavadero cocina 1 poza acero inox (60 x 50 cm)',
 'Cocina', 'Compras', 'alta', 'pendiente',
 'Lavadero de 1 poza empotrado en mesón. Acero inox. Grifería mezcladora. Trampa y conexión a alcantarillado.',
 @admin),

('Refrigerador comercial cocina (1 unidad)',
 'Cocina', 'Compras', 'alta', 'pendiente',
 'Refrigerador tipo reach-in de 1 puerta. Capacidad 300-450 litros. 0-5°C. Acero inox. Para almacenamiento de ingredientes de cocina. Sin incluir bodega (acceso subterráneo separado).',
 @admin);

-- ============================================================
--  9. BAÑOS Y SANITARIOS
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('WC/sanitarios (2 unidades — 1 por baño)',
 'Baños', 'Compras', 'alta', 'pendiente',
 '2 inodoros. Baño ADA debe ser alargado con altura estándar ADA (43-48 cm). Incluir mecanismo dual flush para eficiencia hídrica. Marca: Kohler, American Standard o similar.',
 @admin),

('Lavamanos (2 unidades)',
 'Baños', 'Compras', 'alta', 'pendiente',
 '2 lavamanos. Baño regular: lavamanos estándar de pared o sobrepuesto. Baño ADA: lavamanos con espacio libre inferior (sin pedestal) a 85 cm máx. de altura. Grifería sensor preferible.',
 @admin),

('Espejos baños (2 unidades)',
 'Baños', 'Compras', 'alta', 'pendiente',
 '2 espejos. Marco coordinado con concepto oscuro del local. Baño ADA: espejo inclinado o doble cara para accesibilidad. Mínimo 40 x 60 cm.',
 @admin),

('Barras de apoyo ADA baño accesible (2 barras)',
 'Baños', 'Compras', 'alta', 'pendiente',
 'Barras de apoyo de acero inox para baño ADA. 1 barra lateral (90 cm) + 1 barra posterior (60 cm). Instalación a 85-90 cm del suelo. Resistencia: 250 kg mínimo. Cumplir ADA Standards for Accessible Design.',
 @admin),

('Accesorios baños: jaboneras, toalleros, dispensadores (2 sets)',
 'Baños', 'Compras', 'media', 'pendiente',
 'Por cada baño: dispensador de jabón, dispensador de papel, toallero/secador de manos, papelera. Acabado: acero inox o negro mate coordinado con diseño.',
 @admin),

('Secador de manos eléctrico (2 unidades)',
 'Baños', 'Compras', 'media', 'pendiente',
 '2 secadores de manos de alta velocidad. Potencia 1000-1400W. Tiempo de secado <15 seg. Acabado inox o negro. Tipo: Dyson Airblade, Excel XLerator o similar. ADA compatible en baño accesible.',
 @admin),

('Azulejos/revestimiento baños (2 baños)',
 'Baños', 'Compras', 'alta', 'pendiente',
 'Revestimiento de paredes para ambos baños. Estilo: azulejo negro/grafito similar a cocina (ver render). Baño estándar: 2.10x1.50m = ~10 m² de pared. Baño ADA: 1.83x2.13m = ~12 m² de pared. Total: ~22 m² + extra.',
 @admin);

-- ============================================================
--  10. DECORACIÓN Y BRANDING
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Plantas tropicales (palmeras, helechos, plantas de interior) — 12 unidades',
 'Decoración', 'Compras', 'alta', 'pendiente',
 'Plantas de interior de alta resistencia a baja luz. Ver render: palmeras grandes en zona VIP y plantas medianas intercaladas. Variedad: Kentia Palm, Bird of Paradise, Pothos, ZZ Plant. Mínimo 5 plantas grandes (>1.5m) y 7 medianas.',
 @admin),

('Maceteros/jardineras negras coordinadas (12 unidades)',
 'Decoración', 'Compras', 'alta', 'pendiente',
 'Maceteros grandes en negro o grafito. Coordinados con paleta del local. 5 grandes (para plantas de piso) + 7 medianos. Idealmente con ruedas internas para movilidad en limpieza.',
 @admin),

('Alfombra de entrada personalizada FÉNIX (1.50 x 2.00 m aprox.)',
 'Decoración', 'Compras', 'alta', 'pendiente',
 'Alfombra personalizada con logo FÉNIX LOUNGE BAR. Negra con texto dorado. Ver render: alfombra de bienvenida al frente de la entrada. Aprox. 1.50 x 2.00 m. Antideslizante y de alta resistencia al tráfico.',
 @admin),

('Mural/fondo decorativo área de fotos (3.12 m ancho)',
 'Decoración', 'Compras', 'alta', 'pendiente',
 'Fondo visual para zona de fotos (3.12 m de ancho según plano). Puede ser: papel mural, panel metálico, o revestimiento decorativo oscuro. Base para el letrero FÉNIX retroiluminado. Ver render: fondo oscuro con textura detrás del logo.',
 @admin),

('Velas LED recargables para mesas (12 unidades)',
 'Decoración', 'Compras', 'media', 'pendiente',
 'Velas LED sin llama tipo tea light o cilíndricas. Recargables por USB. Efecto flicker realista. 2 por mesa de salón = 12 unidades. Color luz: ámbar/cálido. Ver render: velas en cada mesa del salón.',
 @admin),

('Logo FÉNIX decorativo pared fondo (mural o placa)',
 'Decoración', 'Compras', 'media', 'pendiente',
 'Elemento decorativo del ave Fénix para pared de fondo. Puede ser placa metálica cortada por CNC o vinilo de alta calidad. Dorado o ámbar. Complementa el letrero del área de fotos.',
 @admin);

-- ============================================================
--  11. SEGURIDAD Y NORMATIVA
-- ============================================================
INSERT INTO `tareas` (descripcion, fase, categoria, prioridad, estado, observaciones, creado_por) VALUES

('Extintor ABC 6 kg (3 unidades)',
 'Seguridad', 'Compras', 'alta', 'pendiente',
 '3 extintores ABC 6 kg según simbología del plano. Ubicación: 1 en cocina, 1 en barra, 1 en zona de entrada. Requieren revisión anual certificada. Según normativa Fire Code Rhode Island.',
 @admin),

('Señalética de emergencia/salida iluminada (6 unidades)',
 'Seguridad', 'Compras', 'alta', 'pendiente',
 'Señales de salida LED (exit signs) con batería de emergencia. Colocación sobre salida principal y rutas de evacuación. Mínimo 6 unidades. Cumplir NFPA 101 Life Safety Code.',
 @admin),

('Lámparas de emergencia (3 unidades)',
 'Seguridad', 'Compras', 'alta', 'pendiente',
 '3 lámparas de emergencia con batería interna (90 min mínimo). Para corte de suministro eléctrico. Zonas: entrada, centro salón, cocina. Cumplir NFPA y código local Providence.',
 @admin),

('Detectores de humo/calor (4 unidades)',
 'Seguridad', 'Compras', 'alta', 'pendiente',
 '4 detectores: 1 en cocina (calor), 3 en salón/VIP/barra (humo). Interconectados. Con alarma audible 85dB mínimo. Cumplir normativa Providence Fire Department.',
 @admin),

('Señalética ADA interior (6 unidades)',
 'Seguridad', 'Compras', 'alta', 'pendiente',
 'Señalética accesible: baño ADA, rampa (si aplica), braille en puertas principales. Según ADA Standards for Accessible Design. Coordinar con inspector municipal antes de apertura.',
 @admin),

('Botiquín de primeros auxilios (1 unidad)',
 'Seguridad', 'Compras', 'media', 'pendiente',
 'Botiquín certificado OSHA para establecimientos de alimentos y bebidas. Contenido mínimo: vendas, antiséptico, guantes, parches. Ubicación visible en cocina o barra.',
 @admin);

-- ============================================================
--  VERIFICACIÓN POST-INSERT:
--  SELECT categoria, fase, COUNT(*) as items FROM tareas
--  WHERE categoria = 'Compras' GROUP BY fase ORDER BY fase;
-- ============================================================
