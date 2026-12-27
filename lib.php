<?php
session_start();
date_default_timezone_set('Asia/Jakarta');

function db(): PDO {
    static $pdo;
    if (!$pdo) {
        $c = require __DIR__ . (file_exists(__DIR__ . '/config.php') ? '/config.php' : '/config.example.php');
        $pdo = new PDO($c['dsn'], $c['user'], $c['pass'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }
    return $pdo;
}
function q(string $sql, array $p = []): PDOStatement { $s = db()->prepare($sql); $s->execute($p); return $s; }
function e($v): string { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function rp($v): string { return 'Rp' . number_format((float)$v, 0, ',', '.'); }
function csrf(): string {
    $_SESSION['csrf'] ??= bin2hex(random_bytes(16));
    return '<input type="hidden" name="csrf" value="' . $_SESSION['csrf'] . '">';
}
// Jalankan aksi POST, simpan pesan, lalu redirect.
function handle(callable $fn, string $back): void {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') return;
    if (!hash_equals($_SESSION['csrf'] ?? '', $_POST['csrf'] ?? '')) { http_response_code(403); exit('Token tidak valid'); }
    try {
        $_SESSION['msg'] = ['ok', $fn()];
    } catch (PDOException $ex) {
        if (db()->inTransaction()) db()->rollBack();
        $pesan = ($ex->errorInfo[0] ?? '') === '45000' ? $ex->errorInfo[2] : 'Data gagal disimpan. Periksa kembali isian.';
        $_SESSION['msg'] = ['err', $pesan];
    } catch (RuntimeException $ex) {
        if (db()->inTransaction()) db()->rollBack();
        $_SESSION['msg'] = ['err', $ex->getMessage()];
    }
    header("Location: $back"); exit;
}
function head(string $title): void { ?>
<!doctype html><html lang="id"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title><?= e($title) ?> - StayEase</title><link rel="stylesheet" href="style.css"></head><body>
<nav><b>StayEase</b><a href="index.php">Kamar</a><a href="reservasi.php">Reservasi</a><a href="laporan.php">Laporan</a></nav>
<main><h1><?= e($title) ?></h1>
<?php if (!empty($_SESSION['msg'])) { [$t, $m] = $_SESSION['msg']; unset($_SESSION['msg']); echo '<p class="' . e($t) . '">' . e($m) . '</p>'; }
}
function foot(): void { echo '</main></body></html>'; }
