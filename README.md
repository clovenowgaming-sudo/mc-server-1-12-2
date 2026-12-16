# Server Minecraft 1.12.2 via GitHub Actions

Cara kerja: tiap kali kamu jalankan workflow ini, GitHub Actions bakal
download server 1.12.2 resmi dari Mojang, jalankan server-nya, lalu
bikin alamat publik lewat tunnel **playit.gg** supaya temen-temen kamu
bisa connect dari IP/domain yang playit kasih.

World disimpan otomatis ke repo di akhir sesi, jadi progress-nya tidak
hilang walau server tiap sesi cuma jalan maksimal ~6 jam (batas
GitHub Actions).

## Setup (sekali saja)

1. Bikin repo baru di GitHub (bisa public biar menit Actions gratis
   tanpa batas), lalu push semua file di folder ini:
   ```
   git init
   git add .
   git commit -m "Setup server Minecraft 1.12.2"
   gh repo create nama-repo-kamu --public --source=. --push
   ```

2. Daftar/login di https://playit.gg, lalu di dashboard buat **Tunnel**
   baru untuk Minecraft Java (port 25565, protokol TCP).

3. Di dashboard playit, cari opsi untuk generate **Secret Key** (atau
   jalankan `./playit` sekali di HP/laptop kamu, buka link klaim yang
   muncul di terminal, nanti dia bikin secret key).

4. Simpan secret key itu sebagai **GitHub Secret**:
   - Repo → Settings → Secrets and variables → Actions → New repository secret
   - Nama: `PLAYIT_SECRET`
   - Value: isi file `playit.toml` yang dihasilkan playit (bukan cuma
     key-nya, tapi seluruh isi file tomlnya)

## Menjalankan server

1. Buka tab **Actions** di repo.
2. Pilih workflow **Minecraft Server 1.12.2** → **Run workflow**.
3. Tunggu beberapa menit, lalu buka log step **"Jalankan tunnel playit
   di background"** — di situ atau di dashboard playit.gg bakal
   muncul alamat server (misal `xxxxx.playit.gg`).
4. Alamat itu yang dipakai temen-temen kamu buat connect di
   Minecraft 1.12.2.

Server otomatis stop & save sebelum 6 jam, lalu world-nya ke-commit
balik ke repo. Mau lanjut main? Tinggal run workflow lagi — world
lama otomatis ke-load lagi karena di-checkout dari repo.

## Catatan

- Java 8 dipakai karena paling kompatibel buat 1.12.2.
- `online-mode=true` artinya cuma akun Minecraft asli (bukan cracked)
  yang bisa masuk. Ubah ke `false` di `server.properties` kalau mau
  bebas akun apa saja.
- RAM server di-set 4GB (`-Xmx4G`) sesuai limit runner GitHub Actions;
  bisa diturunkan kalau sering lag/crash.
- Folder `world/`, `world_nether/`, `world_the_end/` adalah data
  dunia yang auto-disimpan — jangan dihapus manual dari repo kecuali
  memang mau reset map.
