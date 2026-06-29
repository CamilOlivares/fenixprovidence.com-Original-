<?php
// ============================================================
//  POST /api/auth.php?action=login
//  POST /api/auth.php?action=logout
//  GET  /api/auth.php?action=me
// ============================================================
require_once __DIR__ . '/helpers.php';
cors();

$action = get('action', 'me');

// ── LOGIN ─────────────────────────────────────────────────────
if ($action === 'login') {
    $b = body();
    $email    = strtolower(trim($b['email'] ?? ''));
    $password = $b['password'] ?? '';

    if (!$email || !$password) fail('Email y contraseña requeridos');

    $stmt = db()->prepare('SELECT * FROM usuarios WHERE email = ? AND activo = 1 LIMIT 1');
    $stmt->execute([$email]);
    $user = $stmt->fetch();

    if (!$user || !password_verify($password, $user['password'])) {
        fail('Credenciales incorrectas', 401);
    }

    startSession();
    $_SESSION['fenix_user'] = [
        'id'     => $user['id'],
        'nombre' => $user['nombre'],
        'email'  => $user['email'],
        'rol'    => $user['rol'],
        'cargo'  => $user['cargo'],
        'avatar' => $user['avatar'],
    ];

    ok($_SESSION['fenix_user'], 'Sesión iniciada');
}

// ── LOGOUT ────────────────────────────────────────────────────
if ($action === 'logout') {
    startSession();
    session_destroy();
    ok(null, 'Sesión cerrada');
}

// ── ME ────────────────────────────────────────────────────────
if ($action === 'me') {
    $user = sessionUser();
    if (!$user) fail('No autenticado', 401);
    ok($user);
}

fail('Acción no válida');
