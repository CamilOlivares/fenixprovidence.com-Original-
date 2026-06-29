<?php
// ============================================================
//  FÉNIX BAR LOUNGE — Helpers compartidos
//  api/helpers.php
// ============================================================

require_once __DIR__ . '/config.php';

// ── Exception / Error handler global ─────────────────────────
// Captura cualquier PDOException u otra excepción no manejada
// y devuelve JSON en lugar de respuesta vacía o HTML de error.
set_exception_handler(function (Throwable $e): void {
    if (!headers_sent()) {
        header('Content-Type: application/json; charset=utf-8');
        http_response_code(500);
    }
    $msg = $e->getMessage();
    if (str_contains($msg, 'Data truncated for column') ||
        str_contains($msg, 'Incorrect integer value')) {
        $msg = 'Valor inválido para un campo. Revisa los selectores del formulario.';
    }
    echo json_encode([
        'ok'    => false,
        'error' => $msg,
        'trace' => basename($e->getFile()) . ':' . $e->getLine(),
    ], JSON_UNESCAPED_UNICODE);
    exit;
});

// ── CORS ─────────────────────────────────────────────────────
function cors(): void {
    $origin = $_SERVER['HTTP_ORIGIN'] ?? '*';
    header("Access-Control-Allow-Origin: $origin");
    header('Access-Control-Allow-Credentials: true');
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');
    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

// ── JSON response ─────────────────────────────────────────────
function json(mixed $data, int $code = 200): never {
    header('Content-Type: application/json; charset=utf-8');
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function ok(mixed $data = null, string $msg = 'ok'): never {
    json(['ok' => true, 'msg' => $msg, 'data' => $data]);
}

function fail(string $msg, int $code = 400): never {
    json(['ok' => false, 'error' => $msg], $code);
}

// ── Sesión PHP ────────────────────────────────────────────────
function startSession(): void {
    if (session_status() === PHP_SESSION_NONE) {
        session_set_cookie_params([
            'lifetime' => 86400 * 7,   // 7 días
            'path'     => '/',
            'secure'   => true,
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
        session_start();
    }
}

function sessionUser(): ?array {
    startSession();
    return $_SESSION['fenix_user'] ?? null;
}

function requireAuth(): array {
    $user = sessionUser();
    if (!$user) fail('No autenticado', 401);
    session_write_close(); // libera el lock de sesión → permite requests concurrentes
    return $user;
}

function requireRole(string ...$roles): array {
    $user = requireAuth();
    if (!in_array($user['rol'], $roles, true) && $user['rol'] !== 'admin') {
        fail('Sin permiso para esta acción', 403);
    }
    return $user;
}

// ── Input ─────────────────────────────────────────────────────
function body(): array {
    $raw = file_get_contents('php://input');
    return json_decode($raw, true) ?? [];
}

function get(string $key, mixed $default = null): mixed {
    return $_GET[$key] ?? $default;
}

// ── Sanitize ──────────────────────────────────────────────────
function clean(string $str): string {
    return htmlspecialchars(trim($str), ENT_QUOTES, 'UTF-8');
}

// ── Paginar ───────────────────────────────────────────────────
function paginate(PDO $pdo, string $sql, array $params = [], int $page = 1, int $limit = 50): array {
    $offset = ($page - 1) * $limit;
    $stmt = $pdo->prepare("$sql LIMIT :limit OFFSET :offset");
    foreach ($params as $k => $v) $stmt->bindValue($k, $v);
    $stmt->bindValue(':limit',  $limit,  PDO::PARAM_INT);
    $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();
    $rows = $stmt->fetchAll();

    $countStmt = $pdo->prepare("SELECT COUNT(*) FROM ($sql) AS _cnt");
    $countStmt->execute($params);
    $total = (int)$countStmt->fetchColumn();

    return [
        'rows'       => $rows,
        'total'      => $total,
        'page'       => $page,
        'limit'      => $limit,
        'pages'      => (int)ceil($total / $limit),
    ];
}
