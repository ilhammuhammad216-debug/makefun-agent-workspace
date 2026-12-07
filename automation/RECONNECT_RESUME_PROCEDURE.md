# Prosedur Auto-Resume AI Setelah Reconnect

Dokumen ini wajib diikuti oleh agen AI (**Antigravity CLI**) setiap kali sesi baru dibuka ulang atau terhubung kembali setelah Google Cloud Shell terputus, timeout, atau aplikasi ditutup.

---

## Langkah Wajib Saat Reconnect

1. **Verifikasi integritas workspace terlebih dahulu (read-only):**
   ```bash
   bash scripts/check_workspace_integrity.sh --offline
   ```
   - Jika keluar dengan kode `1` (file inti hilang, konflik Git, atau `WORK_QUEUE.md` rusak), **berhenti** dari perubahan kode, buat checkpoint darurat jika memungkinkan (`bash scripts/checkpoint_workspace.sh --reason "emergency"`), dan laporkan masalah tepatnya ke direktur.

2. **Periksa status kerja dan checkpoint lokal:**
   ```bash
   git status -s
   bash scripts/checkpoint_workspace.sh --list
   ```
   - Jangan pernah menghapus atau menimpa perubahan lokal yang belum di-commit (`git reset --hard`, `git clean`, atau `rm -rf` dilarang).

3. **Baca konteks terkini sebelum bertindak:**
   - [AGENTS.md](../AGENTS.md) — aturan agency, kebijakan Rp0, dan batasan Make.fun.
   - [WORK_QUEUE.md](../WORK_QUEUE.md) — status setiap work item, acceptance criteria, dan `Next action`.
   - Laporan terbaru di `reports/` (urutkan berdasarkan tanggal/nama file) untuk melihat progres terakhir yang sudah teruji vs yang belum selesai.

4. **Lanjutkan dari `WORK_QUEUE.md`:**
   - Identifikasi item berstatus `In progress`, `Active`, `Review`, `Ready...`, atau `Blocked`.
   - Bedakan dengan jelas antara pekerjaan yang sudah selesai & teruji, yang masih berjalan, dan yang membutuhkan persetujuan direktur (`commit`/`push`, wallet, biaya, atau submission).
   - Lanjutkan item prioritas tertinggi yang sudah diotorisasi (atau minta persetujuan bila langkah berikutnya bersifat eksternal/berisiko).

5. **Simpan checkpoint & perbarui antrean sebelum selesai:**
   - Setelah pekerjaan material selesai dan diuji, perbarui `WORK_QUEUE.md`, tulis laporan bertanggal di `reports/`, dan jalankan:
     ```bash
     bash scripts/checkpoint_workspace.sh --reason "task-update"
     ```
   - Jangan menjalankan `git commit` atau `git push` tanpa persetujuan eksplisit direktur.
