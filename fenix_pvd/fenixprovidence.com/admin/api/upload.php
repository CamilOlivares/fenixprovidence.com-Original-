<?php
// ============================================================
//  FÉNIX — Upload de imágenes de productos
//  POST /api/upload.php   (multipart/form-data, campo: imagen)
//  Requiere autenticación. Guarda en /uploads/menu/
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();
$me = requireAuth();

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Solo POST', 405);

if (empty($_FILES['imagen']) || $_FILES['imagen']['error'] === UPLOAD_ERR_NO_FILE) {
    fail('No se recibió ningún archivo');
}

$file  = $_FILES['imagen'];
$allow = ['image/jpeg', 'image/png', 'image/webp', 'image/gif'];
$maxMB = 5;

// Códigos de error PHP de upload
$errMsg = [
    UPLOAD_ERR_INI_SIZE   => 'Archivo demasiado grande (límite del servidor)',
    UPLOAD_ERR_FORM_SIZE  => 'Archivo demasiado grande (límite del formulario)',
    UPLOAD_ERR_PARTIAL    => 'Subida incompleta, intenta de nuevo',
    UPLOAD_ERR_NO_TMP_DIR => 'Error de configuración del servidor (no tmp)',
    UPLOAD_ERR_CANT_WRITE => 'Error al escribir en el servidor',
];
if ($file['error'] !== UPLOAD_ERR_OK) {
    fail($errMsg[$file['error']] ?? 'Error desconocido al subir (' . $file['error'] . ')');
}

// Verificar tipo MIME real (no confiar en el tipo declarado)
$finfo = finfo_open(FILEINFO_MIME_TYPE);
$mime  = finfo_file($finfo, $file['tmp_name']);
finfo_close($finfo);

if (!in_array($mime, $allow)) {
    fail('Formato no permitido. Usa JPG, PNG, WebP o GIF.');
}
if ($file['size'] > $maxMB * 1024 * 1024) {
    fail("La imagen supera los {$maxMB} MB. Reduce el tamaño e intenta de nuevo.");
}

// Extensión segura basada en MIME real
$ext = match($mime) {
    'image/jpeg' => 'jpg',
    'image/png'  => 'png',
    'image/webp' => 'webp',
    'image/gif'  => 'gif',
    default      => 'jpg',
};

// Crear directorio si no existe
$dir = dirname(__DIR__) . '/uploads/menu/';
if (!is_dir($dir)) {
    if (!mkdir($dir, 0755, true)) {
        fail('No se pudo crear el directorio de uploads en el servidor');
    }
}

// Nombre único: fecha + 4 bytes random
$nombre = date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
$ruta   = $dir . $nombre;

if (!move_uploaded_file($file['tmp_name'], $ruta)) {
    fail('No se pudo guardar la imagen. Verifica permisos del servidor.');
}

// URL pública relativa a fenix-backend/
$url = 'uploads/menu/' . $nombre;

ok(['url' => $url], 'Imagen subida correctamente');
