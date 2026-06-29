<?php
// ============================================================
//  FÉNIX — Settings públicos del Landing Page
//  GET  /api/landing.php        → leer (público, sin auth)
//  POST /api/landing.php        → guardar (requiere admin)
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

// Lazy-create tabla si no existe
db()->exec("
  CREATE TABLE IF NOT EXISTS `settings` (
    `clave`      VARCHAR(80) NOT NULL PRIMARY KEY,
    `valor`      TEXT        DEFAULT NULL,
    `updated_at` TIMESTAMP   DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");

$method = $_SERVER['REQUEST_METHOD'];

// ── GET — público ─────────────────────────────────────────────
if ($method === 'GET') {
    $rows = db()->query("SELECT clave, valor FROM settings WHERE clave LIKE 'land\\_%'")->fetchAll();
    $cfg  = [];
    foreach ($rows as $r) $cfg[$r['clave']] = $r['valor'];
    ok($cfg);
}

// ── POST — requiere admin ─────────────────────────────────────
if ($method === 'POST') {
    requireRole('admin', 'manager');
    $b = body();
    if (!is_array($b) || empty($b)) fail('Body vacío');

    $stmt = db()->prepare(
        "INSERT INTO settings (clave, valor) VALUES (?,?)
         ON DUPLICATE KEY UPDATE valor=VALUES(valor), updated_at=NOW()"
    );
    foreach ($b as $clave => $valor) {
        // Solo aceptar claves con prefijo land_
        $clave = preg_replace('/[^a-z0-9_]/', '', strtolower($clave));
        if (str_starts_with($clave, 'land_')) {
            $stmt->execute([$clave, (string)$valor]);
        }
    }
    ok(null, 'Landing actualizado');
}

fail('Método no permitido', 405);
