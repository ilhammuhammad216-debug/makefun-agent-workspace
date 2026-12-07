# Panduan Android Cloud Shell: Persistent Workspace, Checkpoint & Auto-Recovery

Panduan singkat untuk menjaga pekerjaan **AI Digital Agency** tetap aman ketika sesi **Google Cloud Shell** di Android terputus, idle timeout, atau browser Chrome tertutup.

**Biaya:** Rp0 (hanya memakai Google Cloud Shell gratis, Git lokal/GitHub publik, dan Antigravity CLI).

---

## 1. Perintah Pemulihan Satu Baris (Setelah Putus / Ganti Tab / Reset)

### Jika repo sudah ada di Cloud Shell (paling cepat)
Buka Cloud Shell di Android Chrome, lalu jalankan satu perintah ini:

```bash
bash ~/makefun-agent-workspace/scripts/recover_workspace.sh --launch
```

Jika ingin langsung melanjutkan percakapan `agy` terakhir:

```bash
bash ~/makefun-agent-workspace/scripts/recover_workspace.sh --launch --resume-last
```

### Jika Cloud Shell bersih/baru (repo belum ada)
Jalankan satu perintah ini untuk memulihkan workspace dari GitHub, memeriksa integritas, dan membuka `agy`:

```bash
curl -fsSL https://raw.githubusercontent.com/ilhammuhammad216-debug/makefun-agent-workspace/main/scripts/recover_workspace.sh | bash -s -- --launch
```

*(Catatan: Script tidak pernah menghapus perubahan lokal, tidak menjalankan `rm -rf`, dan tidak melakukan `git commit` atau `git push` otomatis.)*

---

## 2. Apa yang Dilakukan Script Pemulihan Secara Otomatis?

1. **Deteksi workspace:** Mengecek `~/makefun-agent-workspace`. Jika belum ada, mengkloning dari GitHub.
2. **Pemeriksaan integritas & status Git:** Menjalankan `scripts/check_workspace_integrity.sh` untuk memastikan file inti (`AGENTS.md`, `WORK_QUEUE.md`, `SKILL.md`, `DAILY_RUNBOOK.md`) lengkap dan tidak ada konflik Git.
3. **Melindungi perubahan lokal:**
   - Jika ada file lokal yang belum di-commit, script **membuat checkpoint cadangan lokal** ke `~/.local/share/makefun-agency/checkpoints/` terlebih dahulu dan **tidak menimpa** perubahan tersebut.
   - Jika working tree bersih dan ada pembaruan di GitHub, script hanya melakukan `git pull --ff-only`.
4. **Memulihkan daftar tugas:** Menampilkan ringkasan status `WORK_QUEUE.md` dan lokasi checkpoint terbaru.
5. **Menyiapkan AI untuk lanjut kerja:** Menampilkan prompt reconnect siap salin (atau langsung menjalankan `agy` jika memakai `--launch`).

---

## 3. Simpan Progres Berkala dengan Checkpoint Lokal

Sebelum menutup Chrome atau saat istirahat di tengah pekerjaan, jalankan:

```bash
bash ~/makefun-agent-workspace/scripts/checkpoint_workspace.sh --reason "sebelum-istirahat"
```

Atau jalankan checkpoint otomatis berkala setiap 5 menit (300 detik) di tab Cloud Shell kedua selama Anda bekerja (tekan `Ctrl+C` untuk berhenti):

```bash
bash ~/makefun-agent-workspace/scripts/checkpoint_workspace.sh --every 300 --reason "periodic"
```

Perintah bermanfaat lainnya:
- Lihat daftar checkpoint: `bash ~/makefun-agent-workspace/scripts/checkpoint_workspace.sh --list`
- Verifikasi checksum SHA-256 checkpoint terbaru: `bash ~/makefun-agent-workspace/scripts/checkpoint_workspace.sh --verify`
- Cek integritas workspace kapan saja: `bash ~/makefun-agent-workspace/scripts/check_workspace_integrity.sh`

**Keamanan:** File rahasia (`.env`, `*.pem`, `*.key`, `*keypair*`, `*credentials*`) otomatis dilewati dan tidak disalin ke checkpoint.

---

## 4. Cara Meminta AI Melanjutkan Pekerjaan Setelah Reconnect

Setelah `agy` terbuka kembali, cukup tempelkan prompt berikut (juga dicetak otomatis oleh `recover_workspace.sh`):

```text
Baca AGENTS.md, WORK_QUEUE.md, dan automation/RECONNECT_RESUME_PROCEDURE.md. Jalankan bash scripts/check_workspace_integrity.sh --offline, rangkum tugas aktif/tertunda, dan lanjutkan pekerjaan prioritas tertinggi yang sudah disetujui tanpa menimpa perubahan lokal atau commit/push tanpa persetujuan saya.
```

---

## 5. Aturan Penting untuk Bounty Make.fun

- Jangan membangun entry bounty ber-syarat transcript di repo `makefun-agent-workspace` ini. Untuk bounty nyata, selalu mulai sesi `agy` baru di dalam repository entry terpisah (atau setelah `makefun init`).
- Jangan lakukan `git commit` atau `git push` ke GitHub sebelum direktur meninjau `git status` dan `git diff` serta memberi persetujuan.
