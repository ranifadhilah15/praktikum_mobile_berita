<?php

header('Content-Type: application/json; charset=utf-8');

// Mengizinkan Flutter Web lokal mengakses REST API
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';

if (preg_match('~^http://(localhost|127\.0\.0\.1)(:[0-9]+)?$~', $origin)) {
    header('Access-Control-Allow-Origin: ' . $origin);
    header('Vary: Origin');
}

header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept, X-Auth-Token');

// Menangani preflight request dari browser
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/helpers.php';

try {
    $db = db();

    $action = $_GET['action'] ?? '';
    $method = $_SERVER['REQUEST_METHOD'];
    $id = (int) ($_GET['id'] ?? 0);

    if ($action === 'health' && $method === 'GET') {
        reply(200, [
            'message' => 'PHP dan MySQL terhubung'
        ]);
    }

    require __DIR__ . '/auth.php';
    require __DIR__ . '/news.php';
    require __DIR__ . '/interaction.php';
    require __DIR__ . '/admin.php';

    reply(404, [
        'message' => 'Endpoint tidak ditemukan'
    ]);

} catch (Throwable $e) {
    error_log($e->getMessage());

    reply(500, [
        'message' => 'Internal Server Error'
    ]);
}