<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Configuración del negocio
//  GET  /api/settings.php           → leer todos los ajustes
//  POST /api/settings.php           → guardar/actualizar ajustes (batch)
//  PUT  /api/settings.php?action=password → cambiar contraseña propia
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

$me     = requireRole('admin', 'manager');
$method = $_SERVER['REQUEST_METHOD'];
$action = get('action', '');

// Lazy-create tabla settings si no existe
db()->exec("
  CREATE TABLE IF NOT EXISTS `settings` (
    `clave`        VARCHAR(80)  NOT NULL PRIMARY KEY,
    `valor`        TEXT         DEFAULT NULL,
    `updated_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
");

// ── Cambiar contraseña propia ─────────────────────────────────
if ($action === 'password') {
    if ($method !== 'PUT') fail('Usa PUT para cambiar contraseña', 405);
    $b = body();
    if (empty($b['current_password']) || empty($b['new_password'])) {
        fail('Campos requeridos: current_password, new_password');
    }
    if (strlen($b['new_password']) < 8) fail('La contraseña debe tener al menos 8 caracteres');

    $stmt = db()->prepare('SELECT password FROM usuarios WHERE id=?');
    $stmt->execute([$me['id']]);
    $row = $stmt->fetch();
    if (!$row || !password_verify($b['current_password'], $row['password'])) {
        fail('Contraseña actual incorrecta', 401);
    }
    $hash = password_hash($b['new_password'], PASSWORD_BCRYPT, ['cost'=>12]);
    db()->prepare('UPDATE usuarios SET password=? WHERE id=?')->execute([$hash, $me['id']]);
    ok(null, 'Contraseña actualizada');
}

// ── GET — leer todos los ajustes ──────────────────────────────
if ($method === 'GET') {
    $rows = db()->query('SELECT clave, valor FROM settings')->fetchAll();
    $cfg  = [];
    foreach ($rows as $r) $cfg[$r['clave']] = $r['valor'];
    ok($cfg);
}

// ── POST — guardar ajustes en lote ────────────────────────────
if ($method === 'POST') {
    requireRole('admin');
    $b = body();
    if (!is_array($b) || empty($b)) fail('Body vacío');

    $stmt = db()->prepare(
        'INSERT INTO settings (clave, valor) VALUES (?,?)
         ON DUPLICATE KEY UPDATE valor=VALUES(valor), updated_at=NOW()'
    );
    foreach ($b as $clave => $valor) {
        $stmt->execute([preg_replace('/[^a-z0-9_]/', '', strtolower($clave)), (string)$valor]);
    }
    ok(null, 'Configuración guardada');
}

fail('Método no permitido', 405);
