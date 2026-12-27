<?php require 'lib.php';
$tahun = (int)($_GET['tahun'] ?? date('Y'));
$s = q("CALL sp_laporan_okupansi(?)", [$tahun]); $rows = $s->fetchAll(); $s->closeCursor();
head('Laporan Okupansi'); ?>
<form class="box"><label>Tahun<input type="number" name="tahun" value="<?= $tahun ?>"></label><button>Tampilkan</button></form>
<div class="tbl"><table><tr><th>Cabang</th><th>Bulan</th><th>Malam terjual</th><th>Keterangan</th></tr>
<?php foreach ($rows as $r): ?>
<tr><td><?= e($r['nama_cabang']) ?></td><td><?= e($r['bulan']) ?></td><td><?= e($r['malam']) ?></td><td><?= e($r['keterangan']) ?></td></tr>
<?php endforeach; ?></table></div>
<?php foot();
