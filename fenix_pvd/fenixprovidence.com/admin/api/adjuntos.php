<?php
// ============================================================
//  Adjuntos de Tareas — Fénix Bar Lounge
//  GET    /api/adjuntos.php?tarea_id=X  → listar adjuntos
//  POST   /api/adjuntos.php             → subir adjunto (multipart)
//  DELETE /api/adjuntos.php?id=X        → eliminar adjunto
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me     = requireAuth();
$method = $_SERVER['REQUEST_METHOD'];
$id     = (int)get('id', 0);

// Directorio donde se guardan los archivos
$uploadDir = __DIR__ . '/../uploads/tareas/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

// Tipos permitidos
$allowedTypes = [
    'application/pdf',
    'image/jpeg', 'image/png', 'image/gif', 'image/webp',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
];
$maxSize = 10 * 1024 * 1024; // 10 MB

if ($method === 'GET') {
    $tarea_id = (int)get('tarea_id', 0);
    if (!$tarea_id) fail('tarea_id requerido');
    $rows = db()->prepare('SELECT * FROM tareas_adjuntos WHERE tarea_id=? ORDER BY created_at DESC');
    $rows->execute([$tarea_id]);
    ok($rows->fetchAll());
}

if ($method === 'POST') {
    $tarea_id = (int)($_POST['tarea_id'] ?? 0);
    if (!$tarea_id) fail('tarea_id requerido');

    // Verificar que la tarea existe
    $t = db()->prepare('SELECT id FROM tareas WHERE id=?');
    $t->execute([$tarea_id]);
    if (!$t->fetch()) fail('Tarea no encontrada', 404);

    if (empty($_FILES['archivo'])) fail('No se recibió ningún archivo');
    $file = $_FILES['archivo'];

    if ($file['error'] !== UPLOAD_ERR_OK) fail('Error al subir archivo: código ' . $file['error']);
    if ($file['size'] > $maxSize) fail('El archivo supera el límite de 10 MB');

    // Verificar tipo MIME real
    $finfo    = new finfo(FILEINFO_MIME_TYPE);
    $mimeReal = $finfo->file($file['tmp_name']);
    if (!in_array($mimeReal, $allowedTypes)) {
        fail("Tipo de archivo no permitido: {$mimeReal}");
    }

    // Nombre único para evitar colisiones
    $ext      = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    $safeName = preg_replace('/[^a-z0-9_\-]/i', '_', pathinfo($file['name'], PATHINFO_FILENAME));
    $filename = date('Ymd_His') . '_' . uniqid() . '_' . $safeName . '.' . $ext;
    $dest     = $uploadDir . $filename;

    if (!move_uploaded_file($file['tmp_name'], $dest)) fail('No se pudo mover el archivo');

    $stmt = db()->prepare('INSERT INTO tareas_adjuntos (tarea_id, nombre_original, filename, mime_type, tamanio, subido_por) VALUES (?,?,?,?,?,?)');
    $stmt->execute([
        $tarea_id,
        $file['name'],
        $filename,
        $mimeReal,
        $file['size'],
        $me['id'],
    ]);

    ok(['id' => db()->lastInsertId(), 'filename' => $filename], 'Archivo subido');
}

if ($method === 'DELETE') {
    if (!$id) fail('ID requerido');
    $row = db()->prepare('SELECT filename, subido_por FROM tareas_adjuntos WHERE id=?');
    $row->execute([$id]);
    $adj = $row->fetch();
    if (!$adj) fail('Adjunto no encontrado', 404);

    // Solo admin o quien lo subió puede eliminarlo
    if ($me['id'] != $adj['subido_por'] && $me['rol'] !== 'admin') {
        fail('Sin permiso para eliminar este adjunto', 403);
    }

    $filepath = $uploadDir . $adj['filename'];
    if (file_exists($filepath)) unlink($filepath);

    db()->prepare('DELETE FROM tareas_adjuntos WHERE id=?')->execute([$id]);
    ok(null, 'Adjunto eliminado');
}

fail('Método no permitido', 405);
