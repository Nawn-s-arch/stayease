-- ## DDL: membuat database
DROP DATABASE IF EXISTS stayease;
CREATE DATABASE stayease;
USE stayease;
-- ## DDL: tabel cabang, tipe kamar, musim tarif
CREATE TABLE cabang (
  id_cabang INT AUTO_INCREMENT PRIMARY KEY,
  nama_cabang VARCHAR(60) NOT NULL UNIQUE,
  kota VARCHAR(40) NOT NULL,
  telepon VARCHAR(20));
CREATE TABLE tipe_kamar (
  id_tipe INT AUTO_INCREMENT PRIMARY KEY,
  nama_tipe VARCHAR(30) NOT NULL UNIQUE,
  kapasitas INT NOT NULL CHECK (kapasitas > 0),
  tarif_dasar DECIMAL(12,2) NOT NULL CHECK (tarif_dasar > 0));
CREATE TABLE musim_tarif (
  id_musim INT AUTO_INCREMENT PRIMARY KEY,
  nama_musim VARCHAR(20) NOT NULL,
  pengali DECIMAL(4,2) NOT NULL DEFAULT 1.00,
  tgl_mulai DATE NULL,
  tgl_selesai DATE NULL);
-- ## DDL: tabel kamar, tamu, pegawai, layanan
CREATE TABLE kamar (
  id_kamar INT AUTO_INCREMENT PRIMARY KEY,
  id_cabang INT NOT NULL,
  id_tipe INT NOT NULL,
  nomor VARCHAR(5) NOT NULL,
  lantai INT NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'kosong' CHECK (status IN ('kosong','terisi','perbaikan')),
  UNIQUE (id_cabang, nomor),
  FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_tipe) REFERENCES tipe_kamar(id_tipe) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE tamu (
  id_tamu INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(60) NOT NULL,
  nik CHAR(16) NOT NULL UNIQUE,
  no_hp VARCHAR(20),
  kota VARCHAR(40) DEFAULT 'Pekanbaru');
CREATE TABLE pegawai (
  id_pegawai INT AUTO_INCREMENT PRIMARY KEY,
  id_cabang INT NOT NULL,
  nama VARCHAR(40) NOT NULL,
  jabatan VARCHAR(30) NOT NULL,
  gaji DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE layanan (
  id_layanan INT AUTO_INCREMENT PRIMARY KEY,
  nama_layanan VARCHAR(40) NOT NULL UNIQUE,
  harga DECIMAL(10,2) NOT NULL CHECK (harga > 0));
-- ## DDL: tabel transaksi
CREATE TABLE reservasi (
  id_reservasi INT AUTO_INCREMENT PRIMARY KEY,
  id_tamu INT NOT NULL,
  id_cabang INT NOT NULL,
  id_pegawai INT NOT NULL,
  tgl_pesan DATE NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'dipesan' CHECK (status IN ('dipesan','checkin','selesai','batal')),
  FOREIGN KEY (id_tamu) REFERENCES tamu(id_tamu) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_cabang) REFERENCES cabang(id_cabang) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (id_pegawai) REFERENCES pegawai(id_pegawai) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE detail_reservasi (
  id_detail INT AUTO_INCREMENT PRIMARY KEY,
  id_reservasi INT NOT NULL,
  id_kamar INT NOT NULL,
  tgl_checkin DATE NOT NULL,
  tgl_checkout DATE NOT NULL,
  jumlah_tamu INT NOT NULL DEFAULT 1,
  tarif_per_malam DECIMAL(12,2) NOT NULL,
  CHECK (tgl_checkout > tgl_checkin),
  FOREIGN KEY (id_reservasi) REFERENCES reservasi(id_reservasi) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (id_kamar) REFERENCES kamar(id_kamar) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE check_in (
  id_checkin INT AUTO_INCREMENT PRIMARY KEY,
  id_detail INT NOT NULL UNIQUE,
  id_pegawai INT NOT NULL,
  waktu_checkin DATETIME NOT NULL,
  waktu_checkout DATETIME NULL,
  FOREIGN KEY (id_detail) REFERENCES detail_reservasi(id_detail) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (id_pegawai) REFERENCES pegawai(id_pegawai) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE pemakaian_layanan (
  id_pemakaian INT AUTO_INCREMENT PRIMARY KEY,
  id_detail INT NOT NULL,
  id_layanan INT NOT NULL,
  jumlah INT NOT NULL DEFAULT 1 CHECK (jumlah > 0),
  tanggal DATE NOT NULL,
  FOREIGN KEY (id_detail) REFERENCES detail_reservasi(id_detail) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (id_layanan) REFERENCES layanan(id_layanan) ON UPDATE CASCADE ON DELETE RESTRICT);
CREATE TABLE pembayaran (
  id_pembayaran INT AUTO_INCREMENT PRIMARY KEY,
  id_reservasi INT NOT NULL,
  tgl_bayar DATE NOT NULL,
  jumlah DECIMAL(12,2) NOT NULL CHECK (jumlah >= 0),
  metode VARCHAR(15) NOT NULL DEFAULT 'tunai',
  FOREIGN KEY (id_reservasi) REFERENCES reservasi(id_reservasi) ON UPDATE CASCADE ON DELETE CASCADE);
-- ## DDL: tiga ALTER dan satu DROP
ALTER TABLE tamu ADD COLUMN email VARCHAR(60) NULL;
ALTER TABLE pegawai MODIFY nama VARCHAR(60) NOT NULL;
ALTER TABLE pegawai ADD CONSTRAINT chk_gaji CHECK (gaji >= 2000000);
CREATE TABLE log_sementara (id INT);
DROP TABLE log_sementara;
SHOW TABLES;
-- ## DML: data cabang, tipe, musim, layanan, pegawai
USE stayease;
INSERT INTO cabang (nama_cabang,kota,telepon) VALUES
('StayEase Pekanbaru','Pekanbaru','0761-111111'),('StayEase Dumai','Dumai','0765-222222'),('StayEase Bengkalis','Bengkalis','0766-333333');
INSERT INTO tipe_kamar (nama_tipe,kapasitas,tarif_dasar) VALUES
('Standard',2,350000),('Deluxe',2,500000),('Family',4,750000),('Suite',3,1200000),('Presidential',4,2500000);
INSERT INTO musim_tarif (nama_musim,pengali,tgl_mulai,tgl_selesai) VALUES
('Reguler',1.00,NULL,NULL),('Akhir Pekan',1.20,NULL,NULL),('Libur',1.50,'2026-12-24','2027-01-03');
INSERT INTO layanan (nama_layanan,harga) VALUES
('Sarapan',50000),('Laundry',30000),('Extra Bed',150000),('Antar Jemput',100000),('Spa',200000),('Makan Malam',85000);
INSERT INTO pegawai (id_cabang,nama,jabatan,gaji) VALUES
(1,'Rina','Resepsionis',3500000),(1,'Budi','Manajer',7000000),(2,'Sari','Resepsionis',3400000),
(2,'Doni','Manajer',6800000),(3,'Maya','Resepsionis',3300000),(3,'Agus','Manajer',6500000);
-- ## DML: 25 kamar
INSERT INTO kamar (id_cabang,id_tipe,nomor,lantai)
WITH RECURSIVE s(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM s WHERE n<24)
SELECT (n-1) DIV 8 + 1, (n-1) % 4 + 1,
       CONCAT(((n-1) % 8) DIV 4 + 1, '0', (n-1) % 4 + 1), ((n-1) % 8) DIV 4 + 1
FROM s ORDER BY n;
INSERT INTO kamar (id_cabang,id_tipe,nomor,lantai) VALUES (1,5,'301',3);
-- ## DML: 20 tamu
INSERT INTO tamu (nama,nik,no_hp,kota,email) VALUES
('Andi Saputra','1471000000000001','081200000001','Pekanbaru','andi@mail.com'),
('Bella Putri','1471000000000002','081200000002','Dumai','bella@mail.com'),
('Citra Dewi','1471000000000003','081200000003','Bengkalis',NULL),
('Dimas Pratama','1471000000000004','081200000004','Pekanbaru','dimas@mail.com'),
('Eka Wulandari','1471000000000005','081200000005','Siak','eka@mail.com'),
('Fajar Ramadhan','1471000000000006','081200000006','Pekanbaru',NULL),
('Gita Permata','1471000000000007','081200000007','Padang','gita@mail.com'),
('Hadi Wijaya','1471000000000008','081200000008','Medan','hadi@mail.com'),
('Indah Lestari','1471000000000009','081200000009','Dumai',NULL),
('Joko Susilo','1471000000000010','081200000010','Pekanbaru','joko@mail.com'),
('Kartika Sari','1471000000000011','081200000011','Duri','kartika@mail.com'),
('Lukman Hakim','1471000000000012','081200000012','Pekanbaru','lukman@mail.com'),
('Mega Utami','1471000000000013','081200000013','Batam',NULL),
('Nanda Kurnia','1471000000000014','081200000014','Pekanbaru','nanda@mail.com'),
('Oki Setiawan','1471000000000015','081200000015','Siak','oki@mail.com'),
('Putri Ayu','1471000000000016','081200000016','Bengkalis','putri@mail.com'),
('Qori Amalia','1471000000000017','081200000017','Dumai','qori@mail.com'),
('Rudi Hartono','1471000000000018','081200000018','Medan',NULL),
('Sinta Maharani','1471000000000019','081200000019','Padang','sinta@mail.com'),
('Toni Kurniawan','1471000000000020','081200000020','Pekanbaru','toni@mail.com');
-- ## DML: 60 reservasi dan 60 detail reservasi
INSERT INTO reservasi (id_reservasi,id_tamu,id_cabang,id_pegawai,tgl_pesan,status)
WITH RECURSIVE s(n) AS (SELECT 1 UNION ALL SELECT n+1 FROM s WHERE n<60)
SELECT n, (n-1) % 20 + 1, ((n-1) % 24) DIV 8 + 1, (((n-1) % 24) DIV 8) * 2 + 1,
       DATE_ADD('2026-07-03', INTERVAL (n-1)*3 DAY),
       CASE WHEN n > 57 THEN 'dipesan' WHEN n % 19 = 0 THEN 'batal' ELSE 'selesai' END
FROM s;
INSERT INTO detail_reservasi (id_reservasi,id_kamar,tgl_checkin,tgl_checkout,jumlah_tamu,tarif_per_malam)
SELECT r.id_reservasi, k.id_kamar,
       DATE_ADD('2026-07-10', INTERVAL (r.id_reservasi-1)*3 DAY),
       DATE_ADD('2026-07-10', INTERVAL (r.id_reservasi-1)*3 + 1 + r.id_reservasi % 3 DAY),
       1 + r.id_reservasi % 2, t.tarif_dasar
FROM reservasi r
JOIN kamar k ON k.id_kamar = (r.id_reservasi-1) % 24 + 1
JOIN tipe_kamar t ON t.id_tipe = k.id_tipe
ORDER BY r.id_reservasi;
-- ## DML: check-in, layanan, pembayaran
INSERT INTO check_in (id_detail,id_pegawai,waktu_checkin,waktu_checkout)
SELECT d.id_detail, r.id_pegawai, TIMESTAMP(d.tgl_checkin,'14:00:00'), TIMESTAMP(d.tgl_checkout,'12:00:00')
FROM detail_reservasi d JOIN reservasi r USING (id_reservasi) WHERE r.status='selesai';
INSERT INTO pemakaian_layanan (id_detail,id_layanan,jumlah,tanggal)
SELECT d.id_detail, d.id_detail % 6 + 1, 1 + d.id_detail % 2, d.tgl_checkin
FROM detail_reservasi d JOIN reservasi r USING (id_reservasi) WHERE r.status='selesai';
INSERT INTO pembayaran (id_reservasi,tgl_bayar,jumlah,metode)
SELECT id_reservasi, tgl_checkout, DATEDIFF(tgl_checkout,tgl_checkin)*tarif_per_malam,
       ELT(id_reservasi % 3 + 1,'tunai','transfer','qris')
FROM detail_reservasi JOIN reservasi USING (id_reservasi) WHERE status='selesai';
-- ## DML: lima UPDATE bersyarat
UPDATE tipe_kamar SET tarif_dasar = tarif_dasar * 1.05 WHERE nama_tipe = 'Standard';
UPDATE pegawai SET gaji = gaji + 250000 WHERE jabatan = 'Resepsionis';
UPDATE tamu SET email = 'belum-ada@stayease.id' WHERE email IS NULL;
UPDATE layanan SET harga = harga + 5000 WHERE harga < 60000;
UPDATE kamar SET status = 'perbaikan' WHERE id_cabang = 3 AND nomor = '204';
-- ## DML: tiga DELETE bersyarat
INSERT INTO tamu (nama,nik) VALUES ('Tamu Uji','1471000000000099');
DELETE FROM reservasi WHERE status = 'batal' AND tgl_pesan < '2026-12-01';
DELETE FROM pemakaian_layanan WHERE tanggal < '2026-07-15';
DELETE FROM tamu WHERE nama = 'Tamu Uji' AND NOT EXISTS (SELECT 1 FROM reservasi r WHERE r.id_tamu = tamu.id_tamu);
SELECT (SELECT COUNT(*) FROM reservasi) reservasi, (SELECT COUNT(*) FROM detail_reservasi) detail, (SELECT COUNT(*) FROM tamu) tamu, (SELECT COUNT(*) FROM kamar) kamar;
-- ## DQL 1: DISTINCT kota asal tamu
USE stayease;
SELECT DISTINCT kota FROM tamu;
-- ## DQL 2: LIKE
SELECT nama, no_hp FROM tamu WHERE nama LIKE '%an%';
-- ## DQL 3: IN
SELECT nama, kota FROM tamu WHERE kota IN ('Dumai','Bengkalis');
-- ## DQL 4: NOT IN
SELECT nama, kota FROM tamu WHERE kota NOT IN ('Pekanbaru','Dumai');
-- ## DQL 5: BETWEEN
SELECT * FROM detail_reservasi WHERE tgl_checkin BETWEEN '2026-10-01' AND '2026-10-31';
-- ## DQL 6: operator aritmatika
SELECT id_detail, DATEDIFF(tgl_checkout,tgl_checkin) * tarif_per_malam AS total_kamar FROM detail_reservasi;
-- ## DQL 7: operator AND
SELECT * FROM kamar WHERE status = 'kosong' AND id_cabang = 1;
-- ## DQL 8: operator OR dan NOT
SELECT * FROM tipe_kamar WHERE NOT (kapasitas = 2 OR tarif_dasar > 2000000);
-- ## DQL 9: perbandingan
SELECT nama_layanan, harga FROM layanan WHERE harga >= 100000;
-- ## DQL 10: gabungan kondisi
SELECT * FROM pembayaran WHERE jumlah > 1000000 AND metode <> 'tunai';
-- ## Fungsi 1: string
SELECT UPPER(nama) nama, LENGTH(nama) panjang, CONCAT(LEFT(nik,4),'********') nik FROM tamu;
-- ## Fungsi 2: numerik
SELECT nama_tipe, ROUND(tarif_dasar*1.11,-3) dengan_pajak, CEIL(tarif_dasar/kapasitas) per_orang FROM tipe_kamar;
-- ## Fungsi 3: tanggal
SELECT id_reservasi, DATE_FORMAT(tgl_checkin,'%d-%m-%Y') checkin, DAYNAME(tgl_checkin) hari, DATEDIFF(tgl_checkout,tgl_checkin) malam FROM detail_reservasi ORDER BY tgl_checkin DESC LIMIT 10;
-- ## Fungsi 4: agregat
SELECT COUNT(*) transaksi, SUM(jumlah) total, AVG(jumlah) rata, MIN(jumlah) minimum, MAX(jumlah) maksimum FROM pembayaran;
-- ## Fungsi 5: GROUP BY dan HAVING
SELECT id_tamu, COUNT(*) jumlah FROM reservasi GROUP BY id_tamu HAVING COUNT(*) >= 3 ORDER BY jumlah DESC;
-- ## Fungsi 6: pendapatan per metode
SELECT metode, SUM(jumlah) total FROM pembayaran GROUP BY metode HAVING SUM(jumlah) > 0 ORDER BY total DESC;
-- ## Fungsi 7: pendapatan per bulan
SELECT DATE_FORMAT(tgl_bayar,'%Y-%m') bulan, SUM(jumlah) total FROM pembayaran GROUP BY bulan ORDER BY bulan ASC;
-- ## Fungsi 8: kamar per cabang
SELECT id_cabang, COUNT(*) jumlah_kamar FROM kamar GROUP BY id_cabang HAVING COUNT(*) >= 8 ORDER BY id_cabang ASC;
-- ## JOIN 1: INNER JOIN data reservasi
SELECT r.id_reservasi, t.nama, c.kota, k.nomor, d.tgl_checkin FROM reservasi r
JOIN tamu t USING(id_tamu) JOIN cabang c USING(id_cabang)
JOIN detail_reservasi d USING(id_reservasi) JOIN kamar k ON k.id_kamar=d.id_kamar ORDER BY r.id_reservasi;
-- ## JOIN 2: tipe kamar tidak dipesan 2 bulan terakhir (LEFT JOIN)
SELECT tk.nama_tipe FROM tipe_kamar tk LEFT JOIN
(SELECT DISTINCT k.id_tipe FROM detail_reservasi d JOIN kamar k USING(id_kamar) JOIN reservasi r USING(id_reservasi)
 WHERE r.tgl_pesan >= CURDATE() - INTERVAL 2 MONTH AND r.status<>'batal') x ON x.id_tipe=tk.id_tipe
WHERE x.id_tipe IS NULL;
-- ## JOIN 3: RIGHT JOIN pemakaian per layanan
SELECT l.nama_layanan, COALESCE(SUM(p.jumlah),0) dipakai FROM pemakaian_layanan p
RIGHT JOIN layanan l USING(id_layanan) GROUP BY l.id_layanan, l.nama_layanan;
-- ## JOIN 4: self join tamu sekota
SELECT a.nama tamu_1, b.nama tamu_2, a.kota FROM tamu a JOIN tamu b ON a.kota=b.kota AND a.id_tamu<b.id_tamu;
-- ## JOIN 5: tamu menginap di lebih dari satu cabang
SELECT t.nama, COUNT(DISTINCT r.id_cabang) jumlah_cabang FROM tamu t JOIN reservasi r USING(id_tamu)
WHERE r.status IN ('selesai','checkin') GROUP BY t.id_tamu, t.nama HAVING COUNT(DISTINCT r.id_cabang) > 1;
-- ## JOIN 6: tingkat hunian per cabang per bulan (menurut bulan check-in)
SELECT c.nama_cabang, DATE_FORMAT(d.tgl_checkin,'%Y-%m') bulan,
ROUND(SUM(DATEDIFF(d.tgl_checkout,d.tgl_checkin)) * 100 /
((SELECT COUNT(*) FROM kamar k2 WHERE k2.id_cabang=c.id_cabang) * DAY(LAST_DAY(MIN(d.tgl_checkin)))),2) hunian_persen
FROM detail_reservasi d JOIN reservasi r USING(id_reservasi) JOIN cabang c ON c.id_cabang=r.id_cabang
WHERE r.status<>'batal' GROUP BY c.id_cabang, c.nama_cabang, bulan ORDER BY bulan, c.id_cabang;
-- ## Subkueri 1: skalar, tarif di atas rata-rata
SELECT nama_tipe, tarif_dasar FROM tipe_kamar WHERE tarif_dasar > (SELECT AVG(tarif_dasar) FROM tipe_kamar);
-- ## Subkueri 2: IN, tamu yang membayar dengan qris
SELECT nama FROM tamu WHERE id_tamu IN (SELECT r.id_tamu FROM reservasi r JOIN pembayaran p USING(id_reservasi) WHERE p.metode='qris');
-- ## Subkueri 3: EXISTS, kamar yang pernah dipesan
SELECT id_kamar, nomor FROM kamar k WHERE EXISTS (SELECT 1 FROM detail_reservasi d WHERE d.id_kamar=k.id_kamar);
-- ## Subkueri 4: NOT EXISTS, kamar belum pernah dipesan
SELECT id_kamar, nomor FROM kamar k WHERE NOT EXISTS (SELECT 1 FROM detail_reservasi d WHERE d.id_kamar=k.id_kamar);
-- ## Subkueri 5: korelasi, pembayaran di atas rata-rata cabangnya
SELECT p.id_pembayaran, r.id_cabang, p.jumlah FROM pembayaran p JOIN reservasi r USING(id_reservasi)
WHERE p.jumlah > (SELECT AVG(p2.jumlah) FROM pembayaran p2 JOIN reservasi r2 USING(id_reservasi) WHERE r2.id_cabang=r.id_cabang);
-- ## Subkueri 6: skalar dengan agregat
SELECT nama, (SELECT COUNT(*) FROM reservasi r WHERE r.id_tamu=t.id_tamu) total_reservasi FROM tamu t ORDER BY total_reservasi DESC;
-- ## VIEW 1: kamar kosong (updatable)
USE stayease;
CREATE VIEW view_kamar_kosong AS SELECT id_kamar,id_cabang,id_tipe,nomor,lantai,status FROM kamar WHERE status='kosong';
SELECT * FROM view_kamar_kosong;
-- ## VIEW 1: uji UPDATE melalui view
UPDATE view_kamar_kosong SET lantai = 4 WHERE id_kamar = 25;
SELECT * FROM kamar WHERE id_kamar = 25;
-- ## VIEW 2: tagihan tamu
CREATE VIEW view_tagihan_tamu AS
SELECT r.id_reservasi, t.nama, SUM(DATEDIFF(d.tgl_checkout,d.tgl_checkin)*d.tarif_per_malam) total_kamar,
COALESCE(SUM((SELECT SUM(p.jumlah*l.harga) FROM pemakaian_layanan p JOIN layanan l USING(id_layanan) WHERE p.id_detail=d.id_detail)),0) total_layanan
FROM reservasi r JOIN tamu t USING(id_tamu) JOIN detail_reservasi d USING(id_reservasi)
GROUP BY r.id_reservasi, t.nama;
SELECT * FROM view_tagihan_tamu LIMIT 10;
-- ## VIEW 3: ringkasan cabang
CREATE VIEW view_ringkasan_cabang AS
SELECT c.nama_cabang, COUNT(r.id_reservasi) jumlah_reservasi FROM cabang c LEFT JOIN reservasi r USING(id_cabang) GROUP BY c.id_cabang, c.nama_cabang;
SELECT * FROM view_ringkasan_cabang;
-- ## EXPLAIN sebelum index
EXPLAIN SELECT * FROM detail_reservasi WHERE id_kamar=5 AND tgl_checkin>='2026-09-01' AND tgl_checkout<='2026-12-31';
EXPLAIN SELECT * FROM reservasi WHERE tgl_pesan BETWEEN '2026-12-01' AND '2026-12-10';
EXPLAIN SELECT * FROM tamu WHERE nama = 'Putri Ayu';
-- ## Membuat 3 index
CREATE INDEX idx_detail_kamar_tgl ON detail_reservasi (id_kamar, tgl_checkin, tgl_checkout);
CREATE INDEX idx_reservasi_tgl ON reservasi (tgl_pesan);
CREATE INDEX idx_tamu_nama ON tamu (nama);
-- ## EXPLAIN sesudah index
EXPLAIN SELECT * FROM detail_reservasi WHERE id_kamar=5 AND tgl_checkin>='2026-09-01' AND tgl_checkout<='2026-12-31';
EXPLAIN SELECT * FROM reservasi WHERE tgl_pesan BETWEEN '2026-12-01' AND '2026-12-10';
EXPLAIN SELECT * FROM tamu WHERE nama = 'Putri Ayu';
-- ## Stored procedure sp_buat_reservasi (tarif musim)
USE stayease;
DELIMITER $$
CREATE PROCEDURE sp_buat_reservasi(IN p_tamu INT, IN p_kamar INT, IN p_pegawai INT, IN p_in DATE, IN p_out DATE, IN p_jml INT, OUT p_id INT)
BEGIN
  DECLARE v_cabang INT; DECLARE v_dasar DECIMAL(12,2); DECLARE v_total DECIMAL(14,2) DEFAULT 0;
  DECLARE v_kali DECIMAL(4,2); DECLARE v_tgl DATE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  IF p_out <= p_in THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tanggal tidak valid'; END IF;
  START TRANSACTION;
  SELECT k.id_cabang, t.tarif_dasar INTO v_cabang, v_dasar FROM kamar k JOIN tipe_kamar t USING(id_tipe) WHERE k.id_kamar=p_kamar FOR UPDATE;
  IF EXISTS (SELECT 1 FROM detail_reservasi d JOIN reservasi r USING(id_reservasi)
      WHERE d.id_kamar=p_kamar AND r.status IN ('dipesan','checkin') AND d.tgl_checkin<p_out AND d.tgl_checkout>p_in) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Kamar sudah dipesan pada tanggal tersebut';
  END IF;
  SET v_tgl = p_in;
  WHILE v_tgl < p_out DO
    IF EXISTS (SELECT 1 FROM musim_tarif WHERE nama_musim='Libur' AND v_tgl BETWEEN tgl_mulai AND tgl_selesai) THEN
      SELECT MAX(pengali) INTO v_kali FROM musim_tarif WHERE nama_musim='Libur' AND v_tgl BETWEEN tgl_mulai AND tgl_selesai;
    ELSEIF DAYOFWEEK(v_tgl) IN (6,7) THEN
      SELECT pengali INTO v_kali FROM musim_tarif WHERE nama_musim='Akhir Pekan';
    ELSE
      SELECT pengali INTO v_kali FROM musim_tarif WHERE nama_musim='Reguler';
    END IF;
    SET v_total = v_total + v_dasar*v_kali;
    SET v_tgl = v_tgl + INTERVAL 1 DAY;
  END WHILE;
  INSERT INTO reservasi (id_tamu,id_cabang,id_pegawai,tgl_pesan) VALUES (p_tamu,v_cabang,p_pegawai,CURDATE());
  SET p_id = LAST_INSERT_ID();
  INSERT INTO detail_reservasi (id_reservasi,id_kamar,tgl_checkin,tgl_checkout,jumlah_tamu,tarif_per_malam)
  VALUES (p_id,p_kamar,p_in,p_out,p_jml,v_total/DATEDIFF(p_out,p_in));
  COMMIT;
END$$
DELIMITER ;
-- ## Stored procedure sp_checkout (kamar + layanan)
DELIMITER $$
CREATE PROCEDURE sp_checkout(IN p_res INT, OUT p_total DECIMAL(14,2))
BEGIN
  DECLARE v_kamar DECIMAL(14,2); DECLARE v_layanan DECIMAL(14,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  IF (SELECT COUNT(*) FROM reservasi WHERE id_reservasi=p_res AND status='checkin') = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Reservasi belum check-in atau sudah selesai';
  END IF;
  START TRANSACTION;
  SELECT SUM(DATEDIFF(tgl_checkout,tgl_checkin)*tarif_per_malam) INTO v_kamar FROM detail_reservasi WHERE id_reservasi=p_res;
  SELECT COALESCE(SUM(p.jumlah*l.harga),0) INTO v_layanan FROM pemakaian_layanan p JOIN layanan l USING(id_layanan)
    JOIN detail_reservasi d USING(id_detail) WHERE d.id_reservasi=p_res;
  SET p_total = v_kamar + v_layanan;
  UPDATE check_in c JOIN detail_reservasi d USING(id_detail) SET c.waktu_checkout=NOW()
    WHERE d.id_reservasi=p_res AND c.waktu_checkout IS NULL;
  INSERT INTO pembayaran (id_reservasi,tgl_bayar,jumlah,metode) VALUES (p_res,CURDATE(),p_total,'tunai');
  UPDATE reservasi SET status='selesai' WHERE id_reservasi=p_res;
  COMMIT;
END$$
DELIMITER ;
-- ## Stored procedure sp_laporan_okupansi (temporary table)
DELIMITER $$
CREATE PROCEDURE sp_laporan_okupansi(IN p_tahun INT)
BEGIN
  DROP TEMPORARY TABLE IF EXISTS tmp_okupansi;
  CREATE TEMPORARY TABLE tmp_okupansi AS
    SELECT r.id_cabang, MONTH(d.tgl_checkin) bulan, SUM(DATEDIFF(d.tgl_checkout,d.tgl_checkin)) malam
    FROM detail_reservasi d JOIN reservasi r USING(id_reservasi)
    WHERE YEAR(d.tgl_checkin)=p_tahun AND r.status<>'batal' GROUP BY r.id_cabang, MONTH(d.tgl_checkin);
  SELECT c.nama_cabang, x.bulan, x.malam, CASE WHEN x.malam>=15 THEN 'Ramai' ELSE 'Sepi' END keterangan
  FROM tmp_okupansi x JOIN cabang c USING(id_cabang) ORDER BY x.bulan, c.id_cabang;
END$$
DELIMITER ;
CALL sp_laporan_okupansi(2026);
-- ## Trigger 1 (BEFORE INSERT): tolak melebihi kapasitas
USE stayease;
DELIMITER $$
CREATE TRIGGER trg_cek_kapasitas BEFORE INSERT ON detail_reservasi FOR EACH ROW
BEGIN
  IF NEW.jumlah_tamu > (SELECT t.kapasitas FROM kamar k JOIN tipe_kamar t USING(id_tipe) WHERE k.id_kamar=NEW.id_kamar) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Jumlah tamu melebihi kapasitas kamar';
  END IF;
END$$
-- ## Trigger 2 (AFTER INSERT): status kamar saat check-in
CREATE TRIGGER trg_checkin AFTER INSERT ON check_in FOR EACH ROW
BEGIN
  IF NEW.waktu_checkout IS NULL THEN
    UPDATE kamar k JOIN detail_reservasi d USING(id_kamar) SET k.status='terisi' WHERE d.id_detail=NEW.id_detail;
    UPDATE reservasi r JOIN detail_reservasi d USING(id_reservasi) SET r.status='checkin' WHERE d.id_detail=NEW.id_detail;
  END IF;
END$$
-- ## Trigger 3 (AFTER UPDATE): status kamar saat check-out
CREATE TRIGGER trg_checkout AFTER UPDATE ON check_in FOR EACH ROW
BEGIN
  IF OLD.waktu_checkout IS NULL AND NEW.waktu_checkout IS NOT NULL THEN
    UPDATE kamar k JOIN detail_reservasi d USING(id_kamar) SET k.status='kosong' WHERE d.id_detail=NEW.id_detail;
  END IF;
END$$
DELIMITER ;
SHOW TRIGGERS;
-- ## Uji trigger kapasitas (harus menghasilkan error)
USE stayease;
CALL sp_buat_reservasi(1,1,1,'2027-02-01','2027-02-03',5,@gagal);
-- ## Uji sp_buat_reservasi dan check-in
CALL sp_buat_reservasi(1,2,1,'2026-12-26','2026-12-29',2,@res);
SET @det = (SELECT id_detail FROM detail_reservasi WHERE id_reservasi=@res);
INSERT INTO check_in (id_detail,id_pegawai,waktu_checkin) VALUES (@det,1,NOW());
SELECT d.*, k.status FROM detail_reservasi d JOIN kamar k USING(id_kamar) WHERE d.id_detail=@det;
-- ## TCL 1: pindah kamar (COMMIT)
START TRANSACTION;
UPDATE detail_reservasi SET tgl_checkout='2026-12-27' WHERE id_detail=@det;
UPDATE check_in SET waktu_checkout=NOW() WHERE id_detail=@det;
SAVEPOINT kamar_lama_ditutup;
INSERT INTO detail_reservasi (id_reservasi,id_kamar,tgl_checkin,tgl_checkout,jumlah_tamu,tarif_per_malam)
VALUES (@res,6,'2026-12-27','2026-12-29',2,750000);
SET @det2 = LAST_INSERT_ID();
INSERT INTO check_in (id_detail,id_pegawai,waktu_checkin) VALUES (@det2,1,NOW());
COMMIT;
SELECT id_kamar, nomor, status FROM kamar WHERE id_kamar IN (2,6);
-- ## TCL 2: simulasi gagal, SAVEPOINT dan ROLLBACK (jalankan baris per baris)
START TRANSACTION;
UPDATE kamar SET status='perbaikan' WHERE id_kamar=3;
SAVEPOINT sebelum_pindah;
UPDATE kamar SET status='terisi' WHERE id_kamar=5;
INSERT INTO detail_reservasi (id_reservasi,id_kamar,tgl_checkin,tgl_checkout,jumlah_tamu,tarif_per_malam)
VALUES (@res,5,'2026-12-28','2026-12-29',9,350000); -- error: kapasitas
ROLLBACK TO SAVEPOINT sebelum_pindah;
SELECT id_kamar, status FROM kamar WHERE id_kamar IN (3,5);
ROLLBACK;
SELECT id_kamar, status FROM kamar WHERE id_kamar IN (3,5);
-- ## Uji sp_checkout
INSERT INTO pemakaian_layanan (id_detail,id_layanan,jumlah,tanggal) VALUES (@det2,1,2,'2026-12-27');
CALL sp_checkout(@res,@total);
SELECT @total AS total_tagihan;
SELECT id_kamar, status FROM kamar WHERE id_kamar=6;
SELECT VERSION();
