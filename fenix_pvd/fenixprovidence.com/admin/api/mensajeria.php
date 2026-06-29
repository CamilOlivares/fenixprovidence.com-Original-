<?php
// ============================================================
//  FENIX BAR LOUNGE - Mensajeria Interna
//  GET    /api/mensajeria.php?canal=general        → mensajes del canal
//  GET    /api/mensajeria.php?action=canales       → canales con no leidos
//  GET    /api/mensajeria.php?action=contactos     → usuarios activos
//  POST   /api/mensajeria.php                      → enviar mensaje
//  PUT    /api/mensajeria.php?action=leer&canal=X  → marcar canal como leido
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$action = get('action', '');
$canal  = get('canal', 'general');

// ── GET contactos (usuarios activos) ──────────────────────────
if ($method === 'GET' && $action === 'contactos') {
    $rows = db()->prepare(
        'SELECT id, nombre, rol, cargo, avatar
         FROM usuarios
         WHERE activo = 1 AND id != ?
         ORDER BY nombre'
    );
    $rows->execute([$me['id']]);
    ok($rows->fetchAll());
}

// ── GET canales con conteo no leidos ─────────────────────────
if ($method === 'GET' && $action === 'canales') {
    // Canales donde hay mensajes NO enviados por mi y NO leidos
    $stmt = db()->prepare(
        'SELECT canal, COUNT(*) as no_leidos
         FROM mensajes
         WHERE leido = 0 AND remitente_id != ?
         GROUP BY canal'
    );
    $stmt->execute([$me['id']]);
    $rows = $stmt->fetchAll();
    $result = [];
    foreach ($rows as $r) {
        $result[$r['canal']] = (int)$r['no_leidos'];
    }
    ok($result);
}

// ── GET mensajes de un canal ──────────────────────────────────
if ($method === 'GET') {
    $limit  = (int)get('limit', 50);
    $since  = get('since', '');   // timestamp para polling: solo nuevos

    $sql    = 'SELECT m.id, m.canal, m.remitente_id, m.contenido, m.leido, m.created_at,
                      u.nombre AS remitente_nombre, u.avatar AS remitente_avatar
               FROM mensajes m
               LEFT JOIN usuarios u ON u.id = m.remitente_id
               WHERE m.canal = ?';
    $params = [$canal];

    if ($since) {
        $sql    .= ' AND m.created_at > ?';
        $params[] = $since;
    }

    $sql .= ' ORDER BY m.created_at ASC LIMIT ?';
    $params[] = $limit;

    $stmt = db()->prepare($sql);
    // bind manual para el INT del LIMIT
    $stmt->bindValue(1, $canal);
    if ($since) {
        $stmt->bindValue(2, $since);
        $stmt->bindValue(3, $limit, PDO::PARAM_INT);
    } else {
        $stmt->bindValue(2, $limit, PDO::PARAM_INT);
    }
    $stmt->execute();
    ok($stmt->fetchAll());
}

// ── POST enviar mensaje ───────────────────────────────────────
if ($method === 'POST') {
    $b = body();
    if (empty($b['contenido'])) fail('Contenido requerido');
    $canalDest = $b['canal'] ?? 'general';

    $stmt = db()->prepare(
        'INSERT INTO mensajes (canal, remitente_id, contenido) VALUES (?, ?, ?)'
    );
    $stmt->execute([
        $canalDest,
        $me['id'],
        clean($b['contenido']),
    ]);
    $newId = db()->lastInsertId();

    // Devolver el mensaje recien creado
    $row = db()->prepare(
        'SELECT m.id, m.canal, m.remitente_id, m.contenido, m.leido, m.created_at,
                u.nombre AS remitente_nombre, u.avatar AS remitente_avatar
         FROM mensajes m LEFT JOIN usuarios u ON u.id = m.remitente_id
         WHERE m.id = ?'
    );
    $row->execute([$newId]);
    ok($row->fetch(), 'Mensaje enviado');
}

// ── PUT marcar canal como leido ───────────────────────────────
if ($method === 'PUT' && $action === 'leer') {
    $stmt = db()->prepare(
        'UPDATE mensajes SET leido = 1
         WHERE canal = ? AND remitente_id != ? AND leido = 0'
    );
    $stmt->execute([$canal, $me['id']]);
    ok(null, 'Marcado como leido');
}

fail('Metodo no permitido', 405);
