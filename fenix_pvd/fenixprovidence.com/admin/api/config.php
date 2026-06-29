<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Configuración de Base de Datos
//  api/config.php
//
//  Las credenciales se cargan desde un archivo PHP fuera del
//  webroot para no exponerlas en Dropbox ni en el repositorio.
//
//  Ruta del archivo de credenciales en el servidor:
//    /home/fenix_pvd/.fenix_env.php
//
//  Si no existe (entorno local / desarrollo), usa fallback.
// ============================================================

$_env_file = dirname(__DIR__, 3) . '/.fenix_env.php'; // 3 niveles arriba del webroot
if (file_exists($_env_file)) {
    require $_env_file; // define FENIX_DB_HOST, FENIX_DB_NAME, FENIX_DB_USER, FENIX_DB_PASS
}

define('DB_HOST',    defined('FENIX_DB_HOST') ? FENIX_DB_HOST : 'mysql.fenix.lostoro.cl');
define('DB_NAME',    defined('FENIX_DB_NAME') ? FENIX_DB_NAME : 'db_fenix_bar');
define('DB_USER',    defined('FENIX_DB_USER') ? FENIX_DB_USER : 'adm_fenix');
define('DB_PASS',    defined('FENIX_DB_PASS') ? FENIX_DB_PASS : 'toro$2026');
define('DB_PORT',    3306);
define('DB_CHARSET', 'utf8mb4');

// Zona horaria Chile
date_default_timezone_set('America/Santiago');

define('FENIX_ENV', 'production');

/**
 * Retorna una conexión PDO singleton
 */
function db(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf(
            'mysql:host=%s;port=%d;dbname=%s;charset=%s',
            DB_HOST, DB_PORT, DB_NAME, DB_CHARSET
        );
        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]);
        } catch (PDOException $e) {
            http_response_code(503);
            echo json_encode(['ok' => false, 'error' => 'DB no disponible']);
            exit;
        }
    }
    return $pdo;
}
