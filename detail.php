<?php require 'lib.php';
$id = (int)($_GET['id'] ?? 0);
function reservasi(int $id) {
    return q("SELECT r.*, t.nama FROM reservasi r JOIN tamu t USING(id_tamu) WHERE id_reservasi=?", [$id])->fetch();
}
handle(function () use ($id) {
    $r = reservasi($id);
    if (!$r) throw new RuntimeException('Reservasi tidak ditemukan.');
    $aksi = $_POST['aksi'] ?? '';
    if ($aksi === 'checkin') {
        if ($r['status'] !== 'dipesan') throw new RuntimeException('Reservasi tidak bisa check-in.');
        db()->beginTransaction();
        $d = q("SELECT d.id_detail, d.tgl_checkin, d.tgl_checkout, k.status FROM detail_reservasi d JOIN kamar k USING(id_kamar) WHERE d.id_reservasi=? FOR UPDATE", [$id])->fetchAll();
        foreach ($d as $x) {
            $hari = date('Y-m-d');
            if ($hari < $x['tgl_checkin'] || $hari >= $x['tgl_checkout']) throw new RuntimeException('Check-in hanya bisa pada masa menginap.');
            if ($x['status'] !== 'kosong') throw new RuntimeException('Kamar belum kosong.');
            q("INSERT INTO check_in (id_detail,id_pegawai,waktu_checkin) VALUES (?,?,?)", [$x['id_detail'], $r['id_pegawai'], date('Y-m-d H:i:s')]);
        }
        db()->commit();
        return 'Check-in berhasil.';
    }
    if ($aksi === 'layanan') {
        $d = q("SELECT d.id_detail FROM detail_reservasi d JOIN check_in c USING(id_detail) WHERE d.id_reservasi=? AND c.waktu_checkout IS NULL LIMIT 1", [$id])->fetchColumn();
        if (!$d || $r['status'] !== 'checkin') throw new RuntimeException('Layanan hanya untuk tamu yang sedang menginap.');
        q("INSERT INTO pemakaian_layanan (id_detail,id_layanan,jumlah,tanggal) VALUES (?,?,?,?)", [$d, $_POST['layanan'], max(1, (int)$_POST['jumlah']), date('Y-m-d')]);
        return 'Layanan ditambahkan.';
    }
    if ($aksi === 'checkout') {
        q("CALL sp_checkout(?,@total)", [$id])->closeCursor();
        return 'Checkout selesai. Total dibayar: ' . rp(q("SELECT @total")->fetchColumn());
    }
    throw new RuntimeException('Aksi tidak dikenal.');
}, "detail.php?id=$id");

$r = reservasi($id);
if (!$r) { http_response_code(404); exit('Reservasi tidak ditemukan'); }
$kamar = q("SELECT k.nomor, d.* FROM detail_reservasi d JOIN kamar k USING(id_kamar) WHERE d.id_reservasi=?", [$id])->fetchAll();
$pakai = q("SELECT l.nama_layanan, p.jumlah, p.jumlah*l.harga subtotal FROM pemakaian_layanan p JOIN layanan l USING(id_layanan) JOIN detail_reservasi d USING(id_detail) WHERE d.id_reservasi=?", [$id])->fetchAll();
$total = 0;
head("Reservasi #$id - {$r['nama']}"); ?>
<p>Status: <b><?= e($r['status']) ?></b></p>
<div class="tbl"><table><tr><th>Item</th><th>Keterangan</th><th>Subtotal</th></tr>
<?php foreach ($kamar as $k): $malam = (new DateTime($k['tgl_checkin']))->diff(new DateTime($k['tgl_checkout']))->days; $sub = $malam * $k['tarif_per_malam']; $total += $sub; ?>
<tr><td>Kamar <?= e($k['nomor']) ?></td><td><?= e($k['tgl_checkin']) ?> s.d. <?= e($k['tgl_checkout']) ?> (<?= $malam ?> malam)</td><td><?= rp($sub) ?></td></tr>
<?php endforeach; foreach ($pakai as $p): $total += $p['subtotal']; ?>
<tr><td><?= e($p['nama_layanan']) ?></td><td><?= e($p['jumlah']) ?>x</td><td><?= rp($p['subtotal']) ?></td></tr>
<?php endforeach; ?>
<tr><th colspan="2">Total</th><th><?= rp($total) ?></th></tr></table></div>
<?php if ($r['status'] === 'dipesan'): ?>
<form method="post" class="box"><?= csrf() ?><button name="aksi" value="checkin">Check-in</button></form>
<?php elseif ($r['status'] === 'checkin'): ?>
<form method="post" class="box"><?= csrf() ?>
<label>Layanan<select name="layanan"><?php foreach (q("SELECT * FROM layanan") as $l) echo '<option value="'.e($l['id_layanan']).'">'.e($l['nama_layanan']).' - '.rp($l['harga']).'</option>'; ?></select></label>
<label>Jumlah<input type="number" name="jumlah" min="1" value="1"></label>
<button name="aksi" value="layanan">Tambah</button></form>
<form method="post" class="box"><?= csrf() ?><button name="aksi" value="checkout">Checkout dan bayar tunai</button></form>
<?php endif; foot();
