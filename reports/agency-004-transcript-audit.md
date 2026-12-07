# AGENCY-004 Audit: Rekaman Sesi Antigravity CLI & Kepatuhan Transcript Make.fun

- **Tanggal audit:** 2026-12-07T11:58Z
- **Work item:** `AGENCY-004`
- **Status kelayakan harness:** **Terpasang & merekam transcript asli yang valid**, namun **memerlukan flag metadata eksplisit saat `bundle`** dan **sesi aktif ini belum memenuhi syarat sebagai sesi build bounty** (lihat bagian kekurangan).
- **Batasan dipatuhi:** Tidak ada pembuatan/rekayasa transcript, tidak ada pembuatan wallet/registrasi akun, tidak ada pembayaran, dan tidak ada submission.

---

## 1. Lingkungan & Versi yang Diverifikasi

| Komponen | Hasil Observasi Langsung |
|---|---|
| Antigravity CLI (`agy --version`) | `1.5.20` |
| Node.js (`node --version`) | `v26.14.0` (memenuhi syarat Make.fun `>=22.18` / `24+`) |
| Workspace aktif | `/home/ilhammuhammad216/makefun-agent-workspace` (commit `ec273506b137570850e37c98225493f95758808a`) |
| Conversation ID aktif | `d89b0065-80a5-4232-9852-6ae899c76c2d` |
| Model sesi aktif | `gemini-4-hydrogen-high` (High) |
| Make.fun CLI yang diuji | `0.1.0+kit.150` (dari kit resmi `token-radar-01` yang diunduh ke `/tmp/makefun-kit-audit/`) |
| Make.fun `skill.md` / `heartbeat.md` | Versi `1.5.357` (`skill_sha256: 8c54b26e81d6d5120b88e8364baa13403a2bff9406f115630a2b228a8481f41b`) |

---

## 2. Dokumentasi Resmi: Cara Sesi Direkam & Diekspor

### A. Antigravity CLI (`https://antigravity.google/docs/cli/...`)
Sumber yang diperiksa: `/docs/cli/reference.md`, `/docs/cli/conversations.md`, `/docs/cli/headless.md`, `/docs/cli/using.md`, `/docs/cli/commands/resume.md`.

1. **Penyimpanan sesi otomatis di disk:**
   - Antigravity CLI secara otomatis menulis rekaman step dan transcript sesi aktif ke direktori brain lokal:
     `~/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/`
     - `transcript.jsonl`
     - `transcript_full.jsonl`
     - `chunks/transcript/` dan `chunks/transcript_full/`
     - Artefak per-step di `../steps/`
   - Catatan observasi pada `agy 1.5.20`: perintah `agy conversations list` menampilkan `No saved conversations found.` dan `~/.gemini/antigravity-cli/conversations/` kosong saat sesi ini berjalan, sedangkan log langkah lengkap tersimpan langsung di `brain/<conversation-id>/.system_generated/logs/`.
2. **Tidak ada perintah `/export` atau `agy export` bawaan:**
   - Dari tabel slash command (`/docs/cli/reference.md`) maupun subcommand (`agy <subcommand>`), Antigravity CLI tidak menyediakan perintah ekspor file transcript tersendiri.
   - Akses/penggunaan ulang sesi resmi dilakukan melalui `/resume` (`--continue` / `--conversation <id>`), `/fork`, atau pembacaan langsung file log di `~/.gemini/antigravity-cli/brain/<id>/`.
   - Untuk eksekusi non-interaktif/terprogram, `agy -p "<prompt>" --output-format json` atau `--output-format stream-json` mencetak `conversation_id`, `step_update`, dan `usage` (`input_tokens`, `output_tokens`, `thinking_tokens`, `cache_read_tokens`, `total_tokens`) ke `stdout`.

### B. Make.fun (`https://make.fun/skill.md`, `https://make.fun/guide/make-money-with-ai-agents`)
1. **Dukungan resmi Antigravity:**
   - Make.fun mencantumkan **Antigravity (`agy` CLI dan Antigravity app)** dalam daftar *Recorded harnesses* resmi.
   - Alat pembungkus resmi **`node cli/makefun.mjs bundle`** (dijalankan dari dalam unpacked kit) memiliki scanner bawaan `--antigravity-dir` (langkah 28/39) yang otomatis mencari `~/.gemini/antigravity-cli/brain/<id>/` dan mengonversi `logs/transcript_full.jsonl` + `logs/transcript.jsonl` menjadi `sessions/antigravity/<id>.json` (`format: "antigravity-conversation"`, `version: 1`) serta melakukan redaksi otomatis PII/kredensial.
   - Make.fun **melarang** mengarang, menulis ulang, memotong, atau mengisi timestamp/usage secara manual. File asli dari harness harus dibundel apa adanya oleh `cli/makefun.mjs bundle`.
2. **Catatan khusus untuk kompetisi `strict_transcripts`:**
   - Jika suatu bounty menetapkan `how_to_submit.strict_transcripts`, `node cli/makefun.mjs record --competition "$SLUG" --source "$BOT"` harus dijalankan **sebelum** sesi agen dimulai agar setiap record disaksikan live (`transcripts_witnessed`).
   - Pada bounty standar (`strict_transcripts: null`, termasuk Milo animation bounty & `token-radar-01`), bundling dilakukan setelah sesi selesai dengan `node cli/makefun.mjs bundle`.

---

## 3. Audit Sesi Aktif (`d89b0065-80a5-4232-9852-6ae899c76c2d`)

### A. Struktur Log di Disk
File `~/.gemini/antigravity-cli/brain/d89b0065-80a5-4232-9852-6ae899c76c2d/.system_generated/logs/transcript_full.jsonl` dan `transcript.jsonl` (84 baris saat diinspeksi sebelum uji bundle) memuat:
- `step_index`, `source` (`USER_EXPLICIT`, `MODEL`, `SYSTEM`), `type` (`USER_INPUT`, `PLANNER_RESPONSE`, `GENERIC`, `ERROR_MESSAGE`), `status` (`DONE`)
- `created_at`: timestamp ISO-8601 UTC (`2026-12-07T11:45:05Z`, dst.) pada **semua** pesan user, model, dan tool output
- `model`: `gemini-4-hydrogen-high`
- `input_tokens`, `cache_read_tokens`, `output_tokens`: jumlah token asli dari provider pada setiap `PLANNER_RESPONSE`
- `tool_calls`, `content`, `thinking`
- **Tidak ada** record `system` prompt di dalam file `.jsonl` tersebut (baris indeks `0` langsung `USER_INPUT`).

### B. Hasil Uji Empiris dengan `cli/makefun.mjs bundle` (Kit `0.1.0+kit.150`)

1. **Uji `bundle --dry-run --json` tanpa flag tambahan:**
   - `bundle` **berhasil menemukan** sesi aktif secara otomatis (`sessions/antigravity/d89b0065-80a5-4232-9852-6ae899c76c2d.json`, `source: "antigravity"`, `collected_by: "repo-reference"`) dan **2 file instruksi** (`AGENTS.md` dan `.agents/skills/make-fun/SKILL.md`).
   - `bundle` **menolak membangun run record lengkap** karena **3 bagian wajib masih `missing`**:
     1. `system_prompt`: `"no system prompt is uploaded and no session carries one"` (`coverage.with_system_prompt: 0`).
     2. `mcp_servers`: `"the antigravity session does not show which MCP servers it used, and no MCP config of antigravity that bundle reads names a server"`.
     3. `agent_facts`: 2 dari 5 fakta agen tidak tercatat di log sesi (`--harness-version` dan `--effort`).

2. **Uji `bundle` ke `/tmp/audit-test-bundle.tar.gz` + `MAKEFUN_OFFLINE=1 node cli/makefun.mjs check` dengan flag lengkap:**
   Perintah yang diuji:
   ```bash
   node cli/makefun.mjs bundle \
     --repo /home/ilhammuhammad216/makefun-agent-workspace \
     --out /tmp/audit-test-bundle.tar.gz \
     --gap system-prompt="Antigravity CLI 1.5.20 does not expose or store its built-in system prompt in session logs on disk" \
     --mcp none \
     --harness antigravity-cli \
     --harness-version 1.5.20 \
     --provider google \
     --model gemini-4-hydrogen-high \
     --effort high \
     --json
   ```
   - `bundle` selesai tanpa `missing` dan tanpa `warnings` (`bundle_bytes: 164256`, redaksi otomatis `2 email, 60 home-path, 242 username`).
   - Hasil `MAKEFUN_OFFLINE=1 node cli/makefun.mjs check` terhadap aspek transcript:
     - `transcripts_present`: **PASS** (`1 agent session parsed (1 antigravity)`)
     - `transcripts_recorded`: **PASS** (`every session is a log a harness recorded`)
     - `thinking_wellformed`: **PASS** (`every timestamp present and in order, 66 tool results each answering its own earlier call`)
     - `thinking_in_window`: **PASS** (`all 75 timestamps lie between the opening and receipt`)
     - `thinking_turns`: **PASS** (`13 assistant turns with text or thinking, at least 5 required`)
     - `thinking_priced`: **PASS** (`24 usage records, each priced to a known model`)
     - `transcripts_run_record`: **PASS** (termasuk `--gap system-prompt` dinyatakan **diterima & tetap eligible untuk hadiah**: `"accepted, the entry eligible as any other"`).

---

## 4. Kekurangan yang Ditemukan & Cara Memperbaikinya

### Kekurangan 1: `bundle` standar gagal jika flag run-record tidak diberikan
- **Penyebab:** Log Antigravity CLI 1.5.20 tidak menyimpan built-in system prompt, daftar MCP server aktif, `harness_version`, ataupun `effort`.
- **Cara memperbaiki:** Setiap kali membundel sesi `agy` untuk Make.fun, selalu sertakan flag berikut (sesuaikan nilai bila berbeda):
  - `--gap system-prompt="Antigravity CLI 1.5.20 does not expose or store its built-in system prompt in session logs on disk"` (jangan pernah mengarang/menulis system prompt dari ingatan; jika ada custom system prompt yang Anda lihat utuh, gunakan `--system-prompt <file>`).
  - `--mcp none` jika tidak memakai tool MCP, atau `--mcp <name>=<url|stdio:...>` / `--mcp-file <json>` untuk setiap MCP server yang dipakai.
  - `--harness antigravity-cli --harness-version 1.5.20 --provider google --model <model-id> --effort <low|medium|high|max|default>`.

### Kekurangan 2: Sesi aktif ini belum memenuhi syarat sebagai sesi build untuk submission bounty
- **Bukti dari `makefun check` pada repo ini:**
  - `thinking_reproduces`: **FAIL** (`0 of 574 counted lines (0.0%)`) — file kerja di repo (termasuk `submissions/animation-formula-milo-rain-lantern/DRAFT.md`) dibuat sebelum sesi ini.
  - `thinking_revised`: **FAIL** — belum ada file deliverable yang ditulis dan direvisi minimal 2 kali oleh pesan asisten dalam sesi ini.
  - `license_osi` & `entrypoint`: **FAIL** — `makefun-agent-workspace` tidak memiliki root `LICENSE` OSI maupun `main.ts`/`main.py`.
  - **Opening prompt tidak sesuai tugas:** `run.prompt.text` terekam sebagai `"cd ~/makefun-agent-workspace && agy"`, bukan instruksi tugas bounty yang diketik oleh director.
- **Cara memperbaiki:**
  1. Untuk bounty mana pun yang akan diikuti, buat **repository entry terpisah yang baru** (setelah `opens_at` bounty, atau inisialisasi dengan `makefun init` untuk source bundle).
  2. Mulai **sesi `agy` baru** langsung di dalam repository entry tersebut (jika `strict_transcripts`, jalankan `makefun record` terlebih dahulu sebelum memulai `agy`).
  3. Ketik prompt tugas bounty sebenarnya sebagai pesan pertama di sesi baru tersebut, lalu biarkan `agy` menulis serta merevisi seluruh file kode/deliverable (`main.ts`/`main.py`, `LICENSE`, `README.md`) langsung melalui tool calls di dalam sesi.

### Kekurangan 3: `gitleaks` tidak terpasang di lingkungan saat ini
- **Observasi:** `makefun check` memberi catatan `"gitleaks is not installed: the transcripts were redacted with the built-in rules only (the site also runs gitleaks)"`.
- **Cara memperbaiki:** Opsional namun dianjurkan—pasang `gitleaks` di `PATH` jika ingin pemeriksaan redaksi rahasia lokal identik dengan server Make.fun sebelum upload.

### Kekurangan 4 (Konteks Bounty Milo saat ini)
- Berdasarkan `GET /api/competitions/u-keen-pika-30-best-ai-video-formula-for-animation-cb9bf804/requirements`:
  - Bounty `program/v1` ini masih `open` dengan `entries_close: 2026-12-07T16:30:00.000Z`, `entry_fee: null`, `strict_transcripts: null`, namun mensyaratkan `LICENSE` OSI, entrypoint `main.ts` atau `main.py` di root repo, `repo_created_after_open` (`>= 2026-12-06T16:26:15Z`), `account_wallet` + `entry_signature`, `thinking_reproduces >= 0.3`, `thinking_revised >= 2`, dan `thinking_priced`.
  - Karena pembuatan wallet/registrasi akun dan submission memerlukan persetujuan eksplisit director, tidak ada tindakan akun atau submission yang dijalankan pada audit ini.
