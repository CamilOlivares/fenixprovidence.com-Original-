-- ============================================================
--  FÉNIX COFFEE & LOUNGE — Candidatos Reclutamiento
--  migrate_candidatos.sql
--  Fuente: RECLUTAMIENTO FENIX (Google Sheets)
--  Los candidatos se importan como usuarios con activo=0
--  (inactivos hasta ser contratados)
--  IMPORTANTE: Password temporal = 'fenix2026' (cambiar al contratar)
--  Ejecutar DESPUÉS de schema.sql
-- ============================================================

SET NAMES utf8mb4;

-- Hash bcrypt de 'fenix2026' (rounds=10)
-- Para producción, generar hash individual por usuario
SET @pwd_tmp = '$2y$10$YkXVtJk6GqB4mZ9YwLn8.OMBs4ZhwrqT8u8sFaBa0.RBKxWqBPaKi';

-- ============================================================
-- CANDIDATOS (activo = 0 = pendiente de contratación)
-- cargo se registra como nota en observaciones
-- ============================================================

INSERT INTO usuarios (nombre, email, password, rol, cargo, avatar, activo) VALUES

-- Bilingues (INGLÉS + ESPAÑOL) - mayor prioridad operacional
('Maximus Rymer',      'maximus.rymer@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · Food Handler · Providence',    'MR', 0),
('Dana Jackson',       'dana.jackson@candidato.fenix',      @pwd_tmp, 'bartender', 'Candidato Mesero/Bartender · Inglés · ServSafe · Food Handler · AED · Pawtucket', 'DJ', 0),
('Chanellys Cruz',     'chanellys.cruz@candidato.fenix',    @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · Bartender exp. · Driver Lic · Puerto Rico',  'CC', 0),
('Matthew Gomes',      'matthew.gomes@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés/Portugués · ServSafe · Driver Lic · Taunton',   'MG', 0),
('Alexis Hamilton',    'alexis.hamilton@candidato.fenix',   @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · ServSafe · AED · First Aid · Providence',   'AH', 0),
('Naymarie Nichols',   'naymarie.nichols@candidato.fenix',  @pwd_tmp, 'mesero',    'Candidato Mesero · Bilingüe · Providence',                                 'NN', 0),

-- Inglés
('Grace Ford',         'grace.ford@candidato.fenix',        @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · AED · First Aid · Providence. No habla español.', 'GF', 0),
('Veronica Galligan',  'veronica.galligan@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Warwick',                                     'VG', 0),
('Shawn Skeffington',  'shawn.skeffington@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                        'SS', 0),
('Haven Barrett',      'haven.barrett@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · ServSafe · Food Handler · Driver Lic · Birmingham', 'HB', 0),
('Anthony Stroker',    'anthony.stroker@candidato.fenix',   @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Driver Lic · Warwick',                        'AS', 0),
('Jadys Garcia',       'jadys.garcia@candidato.fenix',      @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés · Providence',                                  'JG', 0),
('Yurian Junior',      'yurian.junior@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Inglés/Portugués · Pawtucket',                          'YJ', 0),

-- Español
('Humbelina Larios',   'humbelina.larios@candidato.fenix',  @pwd_tmp, 'mesero',    'Candidato Mesero · Español · ServSafe · Food Handler · Warwick',           'HL', 0),
('Eugenia Paola',      'eugenia.paola@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Craigslist',                                  'EP', 0),
('Evasandry Serrano',  'evasandry.serrano@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Aseo · Español · Craigslist',                                    'ES', 0),
('Keyira Taylor',      'keyira.taylor@candidato.fenix',     @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'KT', 0),
('Crismerly Familia',  'crismerly.familia@candidato.fenix', @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'CF', 0),
('Emanuel Montes',     'emanuel.montes@candidato.fenix',    @pwd_tmp, 'mesero',    'Candidato Mesero · Español · Providence',                                  'EM', 0),

-- Bartender
('Aura Lopez',         'aura.lopez@candidato.fenix',        @pwd_tmp, 'bartender', 'Candidato Bartender · Español · Disponible W-S después 4pm · Providence',  'AL', 0);

-- ============================================================
-- TELÉFONOS — guardados como anotaciones (tabla anotaciones_personal)
-- Se insertan referenciando el id de cada usuario por email
-- ============================================================

INSERT INTO anotaciones_personal (usuario_id, tipo, texto, creado_por)
SELECT u.id, 'neutra',
  CONCAT('📞 Tel: ', datos.tel, ' | Medio: indeed | ', datos.obs) AS texto,
  (SELECT id FROM usuarios WHERE rol='admin' LIMIT 1) AS creado_por
FROM usuarios u
JOIN (VALUES
  ROW('grace.ford@candidato.fenix',        '401-345-6544', 'No habla español'),
  ROW('veronica.galligan@candidato.fenix', '401-226-6500', ''),
  ROW('shawn.skeffington@candidato.fenix', '508-974-7696', ''),
  ROW('haven.barrett@candidato.fenix',     '205-569-9242', ''),
  ROW('maximus.rymer@candidato.fenix',     '401-408-6507', ''),
  ROW('dana.jackson@candidato.fenix',      '857-230-3193', ''),
  ROW('anthony.stroker@candidato.fenix',   '401-439-8576', ''),
  ROW('chanellys.cruz@candidato.fenix',    '401-578-5681', 'Puerto Rico'),
  ROW('matthew.gomes@candidato.fenix',     '508-813-3629', ''),
  ROW('jadys.garcia@candidato.fenix',      '401-327-0268', ''),
  ROW('yurian.junior@candidato.fenix',     '401-389-2330', ''),
  ROW('naymarie.nichols@candidato.fenix',  '401-470-2299', ''),
  ROW('alexis.hamilton@candidato.fenix',   '401-201-7004', ''),
  ROW('humbelina.larios@candidato.fenix',  '401-595-9523', ''),
  ROW('keyira.taylor@candidato.fenix',     '401-236-8932', ''),
  ROW('crismerly.familia@candidato.fenix', '401-418-0522', ''),
  ROW('emanuel.montes@candidato.fenix',    '401-654-3337', ''),
  ROW('aura.lopez@candidato.fenix',        '617-866-0415', 'Disponible W-S after 4pm')
) AS datos(email, tel, obs) ON u.email = datos.email;

-- ============================================================
-- VERIFICACIÓN RÁPIDA
-- ============================================================
-- SELECT nombre, cargo, activo, rol FROM usuarios WHERE activo=0 ORDER BY nombre;
-- Resultado esperado: 20 candidatos inactivos
-- ============================================================
-- FIN
-- ============================================================
