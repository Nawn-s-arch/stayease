<?php require 'lib.php';
$rows = q("SELECT c.nama_cabang, k.nomor, k.lantai, t.nama_tipe, t.kapasitas, t.tarif_dasar, k.status
           FROM kamar k JOIN cabang c USING(id_cabang) JOIN tipe_kamar t USING(id_tipe)
           ORDER BY c.id_cabang, k.nomor")->fetchAll();
head('Status Kamar'); ?>
<div class="tbl"><table><tr><th>Cabang</th><th>Nomor</th><th>Lantai</th><th>Tipe</th><th>Kapasitas</th><th>Tarif dasar</th><th>Status</th></tr>
<?php foreach ($rows as $r): ?>
<tr><td><?= e($r['nama_cabang']) ?></td><td><?= e($r['nomor']) ?></td><td><?= e($r['lantai']) ?></td><td><?= e($r['nama_tipe']) ?></td><td><?= e($r['kapasitas']) ?></td><td><?= rp($r['tarif_dasar']) ?></td><td><?= e($r['status']) ?></td></tr>
<?php endforeach; ?></table></div>
<?php foot();
