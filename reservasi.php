<?php require 'lib.php';
handle(function () {
    $p = $_POST;
    $kamar = q("SELECT id_cabang, status FROM kamar WHERE id_kamar=?", [$p['kamar']])->fetch();
    $peg = q("SELECT id_cabang FROM pegawai WHERE id_pegawai=?", [$p['pegawai']])->fetch();
    if (!$kamar || !$peg) throw new RuntimeException('Kamar atau pegawai tidak ditemukan.');
    if ($kamar['id_cabang'] != $peg['id_cabang']) throw new RuntimeException('Pegawai dan kamar harus dari cabang yang sama.');
    if ($kamar['status'] === 'perbaikan') throw new RuntimeException('Kamar sedang dalam perbaikan.');
    if ($p['masuk'] < date('Y-m-d')) throw new RuntimeException('Tanggal masuk sudah lewat.');
    if ((int)$p['jumlah'] < 1) throw new RuntimeException('Jumlah tamu minimal 1.');
    q("CALL sp_buat_reservasi(?,?,?,?,?,?,@id)", [$p['tamu'], $p['kamar'], $p['pegawai'], $p['masuk'], $p['keluar'], $p['jumlah']])->closeCursor();
    return 'Reservasi #' . q("SELECT @id")->fetchColumn() . ' berhasil dibuat.';
}, 'reservasi.php');

$tamu = q("SELECT id_tamu, nama FROM tamu ORDER BY nama")->fetchAll();
$kamar = q("SELECT k.id_kamar, CONCAT(c.kota,' - ',k.nomor,' (',t.nama_tipe,')') label FROM kamar k JOIN cabang c USING(id_cabang) JOIN tipe_kamar t USING(id_tipe) WHERE k.status<>'perbaikan' ORDER BY c.id_cabang,k.nomor")->fetchAll();
$peg = q("SELECT p.id_pegawai, CONCAT(p.nama,' (',c.kota,')') label FROM pegawai p JOIN cabang c USING(id_cabang) ORDER BY c.id_cabang,p.nama")->fetchAll();
$list = q("SELECT r.id_reservasi, t.nama, c.kota, r.status, MIN(d.tgl_checkin) masuk, MAX(d.tgl_checkout) keluar
           FROM reservasi r JOIN tamu t USING(id_tamu) JOIN cabang c USING(id_cabang) JOIN detail_reservasi d USING(id_reservasi)
           GROUP BY r.id_reservasi, t.nama, c.kota, r.status
           ORDER BY FIELD(r.status,'checkin','dipesan','selesai','batal'), r.id_reservasi DESC LIMIT 50")->fetchAll();
head('Reservasi'); ?>
<form method="post" class="box"><?= csrf() ?>
<label>Tamu<select name="tamu"><?php foreach ($tamu as $x) echo '<option value="'.e($x['id_tamu']).'">'.e($x['nama']).'</option>'; ?></select></label>
<label>Kamar<select name="kamar"><?php foreach ($kamar as $x) echo '<option value="'.e($x['id_kamar']).'">'.e($x['label']).'</option>'; ?></select></label>
<label>Pegawai<select name="pegawai"><?php foreach ($peg as $x) echo '<option value="'.e($x['id_pegawai']).'">'.e($x['label']).'</option>'; ?></select></label>
<label>Masuk<input type="date" name="masuk" min="<?= date('Y-m-d') ?>" required></label>
<label>Keluar<input type="date" name="keluar" required></label>
<label>Jumlah tamu<input type="number" name="jumlah" min="1" value="1" required></label>
<button>Pesan</button></form>
<div class="tbl"><table><tr><th>#</th><th>Tamu</th><th>Cabang</th><th>Masuk</th><th>Keluar</th><th>Status</th><th></th></tr>
<?php foreach ($list as $r): ?>
<tr><td><?= e($r['id_reservasi']) ?></td><td><?= e($r['nama']) ?></td><td><?= e($r['kota']) ?></td><td><?= e($r['masuk']) ?></td><td><?= e($r['keluar']) ?></td><td><?= e($r['status']) ?></td>
<td><a href="detail.php?id=<?= (int)$r['id_reservasi'] ?>">Buka</a></td></tr>
<?php endforeach; ?></table></div>
<?php foot();
