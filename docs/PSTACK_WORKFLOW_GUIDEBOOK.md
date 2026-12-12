# Panduan Lengkap Workflow `pstack` dan Komparasi `agent-stack` v2.2.1

Dokumen ini adalah guidebook operasional end-to-end untuk menjalankan [`backnotprop/pstack`](../pstack/README.md) (mirror resmi dari `pstack` karya Lauren Tan / `@poteto`) di atas `agent-stack` v2.2.1 dengan runtime 100% Antigravity CLI (`agy`) dan OpenBot 2-Bot.
Guidebook ini ditulis secara jujur dan kritis: membedakan secara tegas mana yang **100% asli Lauren Tan**, mana yang **adaptasi teknis untuk `agy` + OpenBot**, bagaimana prinsip operasional Lauren Tan dari sesi publik V1-V5 diterjemahkan untuk workstation solo 15 GiB RAM, mana **celah residu yang masih ada**, dan bagaimana menangani skenario sulit lewat QnA anti-kritik.

---

## Daftar Isi

1. [Kebenaran Arsitektur: Real `pstack` vs `agent-stack` v2.2.1](#1-kebenaran-arsitektur-real-pstack-vs-agent-stack-v221)
2. [Matriks Komparasi 3 Mode Eksekusi](#2-matriks-komparasi-3-mode-eksekusi)
3. [Customer Journey End-to-End (Tahap 0 sampai Tahap 7)](#3-customer-journey-end-to-end-tahap-0-sampai-tahap-7)
4. [Katalog Lengkap 22 Playbooks `/poteto-mode`](#4-katalog-lengkap-22-playbooks-poteto-mode)
5. [Katalog Lengkap 24 Engineering Principles (Steering Cheatsheet)](#5-katalog-lengkap-24-engineering-principles-steering-cheatsheet)
6. [Katalog Lengkap 36 Action Skills, 2 Agents, dan 1 Host Extra](#6-katalog-lengkap-36-action-skills-2-agents-dan-1-host-extra)
7. [Pemetaan Teknis Antigravity (`agy`) dan Batas Runtime](#7-pemetaan-teknis-antigravity-agy-dan-batas-runtime)
8. [Protokol Operasional OpenBot 2-Bot dan Guardrails Host](#8-protokol-operasional-openbot-2-bot-dan-guardrails-host)
9. [Prinsip Inti Lauren Tan (Sintesis V1-V5) dan Penerapannya di `agent-stack` v2.2.1](#9-prinsip-inti-lauren-tan-sintesis-v1-v5-dan-penerapannya-di-agent-stack-v221)
10. [Audit Celah Residu dan Blindspot (Jujur + Mitigasi)](#10-audit-celah-residu-dan-blindspot-jujur--mitigasi)
11. [QnA Skenario Anti-Kritik (18 Skenario Nyata & Edge Cases)](#11-qna-skenario-anti-kritik-18-skenario-nyata--edge-cases)

---

## 1. Kebenaran Arsitektur: Real `pstack` vs `agent-stack` v2.2.1

Sebelum masuk ke workflow, pahami 4 fakta struktural ini agar tidak ada ilusi atau salah kaprah:

1. **Isi metodologi `pstack` kita 100% identik dengan upstream:**
   - Folder `pstack/` di `agent-stack` berisi salinan verbatim [`backnotprop/pstack`](https://github.com/backnotprop/pstack) (`60` skills, `24` principles, `22` playbooks, `2` agents, dan `docs/harness/antigravity.md`) dengan **0 modifikasi lokal**.
2. **Lauren Tan tidak menggunakan 4 bot atau 2 bot permanen:**
   - Di desain asli Lauren Tan (Cursor), hanya ada **1 chat utama** (`poteto-agent` dalam sticky `/poteto-mode`) yang secara dinamis memanggil subagent *ephemeral* (termasuk `comment-sicko` dan multi-model reviewers pada `/interrogate`).
3. **Kenapa `agent-stack` menggunakan 2 bot OpenBot (`@poteto` + `@interrogator`):**
   - Tool `invoke_subagent` di `agy` hanya menerima 4 tier generik (`inherit`, `flash_lite`, `flash`, `pro`), bukan slug vendor spesifik (`claude-opus-5-5-high` vs `gemini-4-neon-xhigh`).
   - Oleh karena itu, OpenBot 2-Bot adalah **kompensasi paling ramping** untuk mendapatkan cross-family fresh-context review (Claude membangun di `@poteto`, Gemini `xhigh` mengaudit di `@interrogator`) tanpa birokrasi 4 bot (`orchestrator` -> `architect` -> `builder` -> `reviewer`) yang memutus context.
4. **Strategic Layer (`second-brain` + `handoff/BRIEF.md`) adalah tambahan milikmu, bukan dari Lauren Tan:**
   - Lauren langsung mengetik 1-3 kalimat goal + done check di chat.
   - Layer 1 milikmu (One-Line Sanity Check, Alexandr Wang 4-Step, Scorecard Gates A-H) berguna untuk **kualifikasi proyek/fitur besar** sebelum menulis kode, dan **boleh dilewati** untuk bug fix harian atau tugas kecil.

---

## 2. Matriks Komparasi 3 Mode Eksekusi

| Dimensi | Mode A: Real `pstack` di Cursor | Mode B: `agent-stack` Direct `agy` CLI (Tanpa OpenBot) | Mode C: `agent-stack` OpenBot 2-Bot (`@poteto` + `@interrogator`) |
|---|---|---|---|
| **Jumlah Window / Bot** | 1 chat utama + subagent ephemeral | 1 sesi terminal `agy` + `invoke_subagent` / `/swarm` | 2 bot terpisah (`@poteto` + `@interrogator`) |
| **Kepatuhan ke Desain Lauren Tan** | 100% native | 95% (terdekat dengan Lauren di `agy`) | 90% (adaptasi 2-bot untuk cross-family review) |
| **Cross-Family Review (`/interrogate`)** | Otomatis via Cursor `Task` multi-slug | Terbatas ke tier `pro`/`inherit` kecuali pakai `/swarm` | **Asli lintas keluarga:** Claude (`@poteto`) vs Gemini `xhigh` (`@interrogator`) |
| **Fresh-Context Audit** | Otomatis lewat subagent baru | Lewat `invoke_subagent` (tier sama) | **Terisolasi penuh** di bot dan memori sesi berbeda |
| **Biaya RAM (Host 15 GiB)** | Berat (Electron IDE + agents) | **Paling ringan** (CLI murni) | Sedang (dibatasi `systemd-run` `MemoryMax=6G` + turn-taking) |
| **Strategic Gate (`BRIEF.md`)** | Tidak ada | Opsional | Terstruktur via `scripts/init-workspace.sh` |
| **Deterministic Hygiene Gate** | Tidak bawaan | `scripts/verify-hygiene.sh` | `scripts/verify-hygiene.sh` wajib sebelum `@mention @interrogator` |
| **Kapan Dipakai** | Jika bekerja di Cursor | **90% kerja harian:** bug fix, refactor, eksplorasi, fitur kecil-menengah | **Fitur besar / high-stakes / proyek pilot** yang butuh GUI + audit silang lintas model |

---

## 3. Customer Journey End-to-End (Tahap 0 sampai Tahap 7)

Berikut perjalanan lengkap dari ide mentah sampai kode terverifikasi, bersih, dan siap merge.
Setiap tahap menandai apakah berlaku di **Direct `agy`** (real Lauren Tan), **OpenBot 2-Bot**, atau **Keduanya**.

### Tahap 0 - Kualifikasi Strategis (Khusus Proyek/Fitur Besar)
- **Berlaku di:** OpenBot 2-Bot (wajib untuk proyek baru) / Direct `agy` (opsional, skip untuk bug fix kecil).
- **Aksi manusia:**
  1. Kualifikasi ide di `~/Projects/second-brain`: One-Line Sanity Check, Alexandr Wang 4-Step (Memo -> PoC -> Harden -> Memorable), dan Scorecard Gates A-H (minimal A, B, C `GREEN` untuk PoC).
  2. Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/init-workspace.sh <workspace-path>`.
  3. Isi `handoff/BRIEF.md` secara singkat (1 halaman maksimal, wajib punya kill criterion).

### Tahap 1 - Tajamkan Masalah Sebelum Eksekusi (Opsional)
- **Berlaku di:** Keduanya.
- **Kapan dipakai:** Saat ide masih kabur, istilah teknis belum jelas, atau kamu ingin memvalidasi asumsi dulu.
- **Perintah:**
  - `/reframe <deskripsi mentah>` -> dapatkan 8-12 istilah industri yang mengubah cara membangun solusi.
  - `/sharpen <draft prompt>` -> agent menulis ulang prompt-mu ke standar profesional tertinggi tanpa langsung bekerja.
  - `/in-your-own-words` -> minta agent mengulang pemahaman masalah dengan bahasanya sendiri sebelum menyentuh kode.
  - `/grilling` (host extra skill) -> interogasi rancangan/keputusanmu secara agresif untuk membongkar asumsi lemah.
  - `/poteto-help <pertanyaan>` -> jika bingung skill mana yang tepat.

### Tahap 2 - Pintu Masuk Tunggal: `/poteto-mode`
- **Berlaku di:** Keduanya (`agy` langsung atau `@poteto` di OpenBot).
- **Aturan emas prompt Lauren Tan:** Tulis maksimal 5 elemen singkat, masing-masing 1 kalimat:
  1. **Goal:** apa yang rusak atau apa yang ingin dibangun.
  2. **Done check:** kriteria lulus/gagal yang bisa diverifikasi (bukan "buat lebih bagus").
  3. **Bukti yang diminta:** output command nyata, angka before/after, atau hasil run app asli.
  4. **Yang sudah kamu tahu:** log error, file terkait, atau repro step agar agent tidak buang waktu.
  5. **Constraint nyata:** misal `"repro first"`, `"don't change code yet"`, `"zero behavior change"`.
- **2 hal yang HARUS dihilangkan dari prompt:**
  - Jangan mendikte *cara* teknis atau daftar skill satu per satu (biarkan `/poteto-mode` memilih playbook).
  - Jangan langsung menyodorkan tebakan penyebab bug di awal agar pencarian agent tidak bias.
- **Contoh prompt ideal:**
  ```text
  /poteto-mode export CSV kehilangan baris terakhir setelah refactor parser.
  repro first, then fix. done berarti fixture 60k baris ter-export penuh tanpa duplikat.
  tunjukkan jumlah baris before dan after dari CLI nyata.
  ```
- **Yang dilakukan agent:** membaca `poteto-mode/SKILL.md` + index 24 principles, memilih 1 dari 22 playbooks, dan menyalin langkahnya ke `update_steps`.

### Tahap 3 - Pahami Codebase Sebelum Edit 1 Baris Pun
- **Berlaku di:** Keduanya (otomatis dipicu oleh playbook).
- **Skill yang berjalan:**
  - `/how` -> eksplorasi read-only cara kerja subsistem.
  - `/why` -> telusuri sejarah keputusan desain dan alasan kode lama.
  - `/blast-radius` -> hitung dampak perubahan ke seluruh caller dan modul.
  - `/teach` atau `/recall` -> jika kamu butuh penjelasan konseptual atau mengambil konteks sesi sebelumnya.

### Tahap 4 - Desain dan Eksplorasi Ruang Solusi
- **Berlaku di:** Keduanya.
- **Skill yang berjalan:**
  - `/architect` -> menetapkan data shape, tipe, dan batas modul sebelum coding (wajib jika perubahan melintasi boundary fungsi).
  - `/arena` -> adu 2-3 pendekatan desain/kode lalu ambil basis terbaik dan cangkok kelebihannya.
  - `/swarm` -> fan-out paralel untuk matriks coverage atau eksplorasi terpisah.
  - `prototype` playbook -> jika ada pertanyaan faktual (perf, layout, behavior), buat prototipe cepat agar fakta yang menjawab, bukan menebak atau bertanya ke manusia (`principle-never-block-on-the-human`).
  - `/interrogate` -> adversarial review sebelum coding untuk desain yang berisiko tinggi.

### Tahap 5 - Implementasi, Steering, dan Pembersihan Slop
- **Berlaku di:** Keduanya.
- **Eksekusi:**
  - Agent membangun secara inkremental dengan `/tdd` dan `principle-sequence-verifiable-units`.
  - Follow-up manusia cukup pendek: `continue`, `/poteto-mode do it`, atau `keep going until done`.
- **Steering cepat saat agent melenceng:**
  - Cukup ketik nama prinsipnya (lihat Bagian 5), misalnya: `"apply principle-subtract-before-you-add"` atau `"apply principle-attack-the-premise"`.
- **Pembersihan wajib sebelum review:**
  - `/no-comments` -> memanggil subagent global **`comment-sicko`** untuk menghapus komentar narasi/alibi dan menandai workaround `MUST KILL`.
  - `/unslop` -> membersihkan gaya bahasa AI di README, docs, commit message, dan PR body.
  - `/technical-writing` -> memoles dokumentasi teknis/RFC/README.
  - `/no-prose` -> jika kamu hanya ingin output super padat tanpa narasi.

### Tahap 6 - Bukti Nyata, Verifikasi Formal, dan Hygiene Gate
- **Berlaku di:** Keduanya.
- **Verifikasi runtime nyata (`principle-prove-it-works`):**
  - Agent dilarang berhenti di "kompilasi lolos" atau mock test.
  - `/create-verification-skill` dan `/maintain-verification-skill` -> membuat dan merawat skill verifikasi lokal yang menjalankan app/CLI/UI nyata.
  - `/create-formal-verification-skill`, `/maintain-formal-verification-skill`, dan `/statechart` -> verifikasi formal untuk state machine, concurrency, retry, dan invariant kritis.
  - `/benchmark-checklist` + `principle-explain-the-number` -> memvalidasi angka benchmark agar tidak bias.
- **Hygiene gate deterministik (`agent-stack`):**
  - Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh <workspace-path>`.
  - Gate gagal otomatis (exit `2`) jika ada whitespace/conflict marker, file `.env`/key ter-stage, injeksi `skip`/`xfail`/`assert True` di diff kode, atau pola raw secret.

### Tahap 7 - Cross-Family Review, Ship, dan Evolusi Berkelanjutan
- **Di Direct `agy`:**
  - Jalankan `/interrogate` (atau `/swarm` jika ingin pin model berbeda secara eksplisit), lalu `opening-a-pr` -> `babysit` -> `shipping`.
- **Di OpenBot 2-Bot:**
  - `@poteto` menyerahkan diff + bukti runtime + status `HYGIENE GATE: PASS` dengan `@mention @interrogator`.
  - `@interrogator` (`gemini-4-neon-xhigh`, fresh context) menjalankan `/interrogate`, `/blast-radius`, `/correct`, `comment-sicko`, dan `/unslop`, lalu menulis verdict `PASS` atau `NEEDS_FIX` ke `handoff/REVIEW.md`.
  - Jika `NEEDS_FIX`, `@interrogator` `@mention @poteto` dengan daftar blocker dan langkah reproduksi.
- **Kerja semalaman & pasca-milestone:**
  - `/show-me-your-work` -> catatan jejak keputusan yang bisa diaudit untuk pekerjaan panjang/overnight.
  - `/ketchup` atau `/ketchup-video` -> ringkasan cepat progres terbaru setelah kamu meninggalkan proyek.
  - `/reflect` -> ekstrak pelajaran dari sesi.
  - `/correct` -> saat kesalahan yang sama terjadi berulang, ubah menjadi cek deterministik (`principle-encode-lessons-in-structure`).

---

## 4. Katalog Lengkap 22 Playbooks `/poteto-mode`

Semua 22 file playbook berada di `pstack/skills/poteto-mode/playbooks/`:

| # | Playbook | Kapan Dipicu | Fokus Utama |
|---|---|---|---|
| 1 | `investigation.md` | Pertanyaan read-only ("kenapa X terjadi?", "bagaimana Y bekerja?") | Jawaban berbasis bukti tanpa mengubah kode |
| 2 | `bug-fix.md` | Defect / regresi / error | Repro dulu -> root cause -> fix minimal -> bukti fix |
| 3 | `feature.md` | Perilaku / fitur baru | Data shape -> boundary (`/architect`) -> TDD -> runtime proof |
| 4 | `refactoring.md` | Perbaikan struktur tanpa ubah perilaku | Subtract dulu -> migrasi caller -> hapus legacy |
| 5 | `perf-issue.md` | Kelambatan terukur | Baseline terukur -> profiling -> optimasi -> before/after |
| 6 | `hillclimb.md` | Optimasi metrik iteratif (eval score, latency, accuracy) | Loop eksperimen terukur dengan keep/revert |
| 7 | `prototype.md` | Pilihan desain/behavior yang bisa dijawab eksperimen | Bangun sketch cepat agar hasil nyata memutuskan |
| 8 | `visual-parity.md` | Menyamakan tampilan UI dengan referensi/desain | Bandingkan visual nyata sampai presisi |
| 9 | `runtime-forensics.md` | Gejala runtime aneh (hang, memory spike, race) | Investigasi proses/log hidup hingga akar penyebab |
| 10 | `trace-forensics.md` | Analisis trace / profil / log tercapture | Bedah bottleneck dan anomali dari trace nyata |
| 11 | `multi-phase-plan.md` | Pekerjaan besar multi-fase | Pecah fase berurutan yang masing-masing berakhir dengan verifikasi |
| 12 | `autonomous-run.md` | Eksekusi mandiri panjang tanpa sering bertanya | Kontrak jelas, decision trail (`/show-me-your-work`), pause hanya untuk aksi ireversibel |
| 13 | `session-pickup.md` | Melanjutkan pekerjaan dari sesi/agent sebelumnya | Baca state/handoff, verifikasi realita repo sebelum lanjut |
| 14 | `pause-safely.md` | Menghentikan pekerjaan di tengah jalan secara aman | Simpan state bersih agar sesi berikutnya tidak kehilangan konteks |
| 15 | `opening-a-pr.md` | Membuka Pull Request | Diff bersih, `/no-comments`, `/unslop`, deskripsi berbasis bukti |
| 16 | `babysit.md` | "check on PR X", "get it green", "address review comments" | Triase komentar review secara skeptis dan dorong CI sampai hijau |
| 17 | `shipping.md` | Mendaratkan/merge PR atau stack yang sudah hijau | Verdict independen per-PR sebelum merge (hijau belum tentu aman) |
| 18 | `autopilot-full.md` | Menjalankan antrean PR secara otonom | Orkestrasi queue penuh (catatan: bagian Cursor-only di-skip di `agy`) |
| 19 | `autopilot-stack.md` | Menjalankan stack PR berurutan secara otonom | Jaga stack konsisten dari root sampai tip |
| 20 | `worktree-cleanup.md` | Membersihkan Git worktree selesai pakai | Pastikan tidak ada perubahan penting hilang sebelum hapus worktree |
| 21 | `authoring-a-skill.md` | Membuat atau merevisi `SKILL.md` | Struktur ringkas, trigger akurat, verifikasi skill |
| 22 | `eval.md` | Mengukur kualitas prompt/skill/agent | Evaluasi terstruktur dengan rubrik dan baseline |

---

## 5. Katalog Lengkap 24 Engineering Principles (Steering Cheatsheet)

Panggil nama prinsipnya di tengah sesi jika agent mulai mengambil jalan pintas atau overengineering.

### Core (10)
1. **`principle-laziness-protocol`** - Bias ke penghapusan dan perubahan terkecil; tolak abstraksi berlebih.
2. **`principle-foundational-thinking`** - Tetapkan tipe inti dan struktur data sebelum menulis logika.
3. **`principle-redesign-from-first-principles`** - Saat syarat baru masuk, rancang ulang seolah itu fondasi sejak hari pertama, bukan tempelan.
4. **`principle-attack-the-premise`** - Jika 2+ perbaikan dengan premis yang sama gagal di gate yang sama, pertanyakan premisnya.
5. **`principle-subtract-before-you-add`** - Hapus dead code/kompleksitas dulu sebelum menambah fitur baru.
6. **`principle-minimize-reader-load`** - Kurangi lapisan, state tersembunyi, dan wrapper satu-pemanggil.
7. **`principle-outcome-oriented-execution`** - Konvergen ke arsitektur target; jangan mempertahankan compat layer sampah.
8. **`principle-experience-first`** - Utamakan kualitas pengalaman pengguna daripada kemudahan implementasi.
9. **`principle-exhaust-the-design-space`** - Untuk masalah baru tanpa preseden, bandingkan 2-3 prototipe sebelum memilih.
10. **`principle-build-the-lever`** - Bangun script/codemod/tool yang bisa dijalankan ulang reviewer, bukan edit manual berulang.

### Architecture (6)
11. **`principle-model-the-domain`** - Ganti percabangan tersebar dengan state machine, tabel, atau model bertipe kuat.
12. **`principle-boundary-discipline`** - Validasi ketat di boundary luar, percaya tipe internal, jaga logika bisnis tetap murni.
13. **`principle-type-system-discipline`** - Buat illegal states tidak bisa direpresentasikan; parse data eksternal di boundary.
14. **`principle-make-operations-idempotent`** - Perintah/lifecycle harus aman diulang setelah crash/retry dan konvergen ke state sama.
15. **`principle-migrate-callers-then-delete-legacy-apis`** - Migrasi semua caller lalu hapus API lama dalam satu gelombang.
16. **`principle-separate-before-serializing-shared-state`** - Hilangkan sharing state antar aktor konkuren sebelum menambah lock/serialisasi.

### Verification (5)
17. **`principle-prove-it-works`** - Verifikasi pada artifact nyata setelah edit terakhir, bukan proxy atau "kompilasi lolos".
18. **`principle-fix-root-causes`** - Repro dulu, telusuri sampai akar masalah, dilarang menambal gejala.
19. **`principle-sequence-verifiable-units`** - Pecah pekerjaan jadi unit kecil yang masing-masing berakhir dengan cek lulus.
20. **`principle-test-behavior-not-implementation`** - Uji perilaku seperti pengguna nyata terhadap literal expected value, bukan mock internal.
21. **`principle-explain-the-number`** - Setiap angka metrik/benchmark wajib punya definisi, pembilang/penyebut, dan kondisi ukur yang jujur.

### Delegation (2)
22. **`principle-guard-the-context-window`** - Lempar pembacaan besar/fan-out ke subagent; simpan ringkasan padat di thread utama.
23. **`principle-never-block-on-the-human`** - Untuk kerja reversibel atau pertanyaan faktual yang bisa diuji, lanjutkan dan laporkan hasilnya.

### Meta (1)
24. **`principle-encode-lessons-in-structure`** - Jika kamu mengulang instruksi teks dua kali, ubah menjadi lint, tipe, test, atau script deterministik.

---

## 6. Katalog Lengkap 36 Action Skills, 2 Agents, dan 1 Host Extra

Total `60` skills `pstack` (`24` principles + `36` action skills) + `2` agents + `1` host extra (`grilling`):

| Kategori | Skills / Agents | Fungsi Singkat |
|---|---|---|
| **Routing & Framing (6)** | `poteto-mode`, `poteto-help`, `figure-it-out`, `reframe`, `sharpen`, `in-your-own-words` | Pintu masuk playbook, bantuan pilih skill, pemecahan masalah besar, reframing istilah, penajaman prompt, restatement masalah |
| **Understanding & Context (7)** | `how`, `why`, `blast-radius`, `teach`, `recall`, `ketchup`, `ketchup-video` | Investigasi cara kerja, sejarah desain, dampak perubahan, penjelasan, recall konteks, ringkasan progres (teks/video) |
| **Design & Parallelism (4)** | `architect`, `arena`, `swarm`, `interrogate` | Desain boundary paralel, bakeoff prototipe, fan-out paralel, review adversarial multi-model |
| **Build & Code Quality (6)** | `tdd`, `typescript-best-practices`, `no-comments`, `unslop`, `no-prose`, `technical-writing` | Test-driven development, disiplin TS, hapus komentar sampah, bersih-bersih bahasa AI, mode ringkas, penulisan teknis |
| **Verification & Benchmarks (6)** | `create-verification-skill`, `maintain-verification-skill`, `create-formal-verification-skill`, `maintain-formal-verification-skill`, `statechart`, `benchmark-checklist` | Skill verifikasi app nyata, verifikasi formal/model checking, statechart, audit angka benchmark |
| **Audit, Meta & Ops (7)** | `show-me-your-work`, `reflect`, `correct`, `setup-pstack`, `automate-me`, `make-bot-ui`, `bro` | Decision trail overnight, refleksi sesi, encode perbaikan berulang, setup tier model, otomasi berulang, bot UI, komunikasi santai/sparring |
| **Bundled Agents (2)** | `poteto-agent`, `comment-sicko` | Agent utama `/poteto-mode` (di `agy` dipetakan ke `self` + baca `SKILL.md`); `comment-sicko` terdaftar global di `~/.gemini/config/agents/comment-sicko.md` |
| **Host Extra (1)** | `grilling` (dipertahankan di `~/.agents/skills/grilling`) | Interogasi rencana/keputusan secara tajam sebelum masuk implementasi |

---

## 7. Pemetaan Teknis Antigravity (`agy`) dan Batas Runtime

Referensi kanonik ada di [`pstack/docs/harness/antigravity.md`](../pstack/docs/harness/antigravity.md).
Ringkasan operasional yang wajib diingat setiap sesi:

1. **Tool Mapping:**
   - `Task` -> `invoke_subagent` (`TypeName`, `Role`, `Prompt`, `Model`, `Workspace`)
   - `AskQuestion` -> `ask_question`
   - Todolist -> `update_steps` (3-12 langkah)
   - `/loop` -> `schedule` (`DurationSeconds` / `CronExpression`)
   - `subagent_type: generalPurpose` -> `TypeName: "self"`
   - `readonly: true` -> `TypeName: "research"`
   - `environment: "cloud"` -> `Workspace: "branch"` atau `"share"`
2. **Batas Model Tier `invoke_subagent`:**
   - `invoke_subagent` **hanya menerima** `inherit`, `flash_lite`, `flash`, `pro`.
   - File `~/.agents/pstack-models.md` (synced dari [config/pstack-models.md](../config/pstack-models.md)) sengaja hanya berisi tier Antigravity agar tidak pernah error schema.
   - Raw model slug (`claude-sonnet-5-5-high`, `gemini-4-neon-xhigh`, dll.) hanya dipakai di level sesi `agy --model`, tool `/swarm`, dan roster bot OpenBot ([openbot/bots.json](../openbot/bots.json)).
3. **Collision `/swarm`:**
   - Antigravity punya built-in `/swarm`. Jika ingin menjalankan prosedur `pstack` swarm pada standalone install, baca `pstack/skills/swarm/SKILL.md` secara eksplisit.
4. **Fitur Cursor-Only yang Di-Skip Jujur di `agy`:**
   - Cursor Automations (`api2.cursor.sh/automations`), Cursor Bugbot runner (tapi komentar PR Bugbot tetap bisa ditriase lewat `gh`), Cursor cloud dashboard, dan built-in Cursor PR tool (diganti `gh pr create`).
   - Saat bertemu fitur ini, agent menulis 1 baris `Skipped in Antigravity: <step>. <reason>.` lalu lanjut tanpa berhenti.

---

## 8. Protokol Operasional OpenBot 2-Bot dan Guardrails Host

### Alur Kerja Harian
1. **Sync global sekali (atau tiap tambah bot baru di OpenBot GUI):**
   ```bash
   bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh
   ```
2. **Buat workspace proyek baru:**
   ```bash
   bash ~/Projects/github/npcmaul/agent-stack/scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project>
   ```
3. **Eksekusi di `@poteto` (`claude-sonnet-5-5-high` atau `claude-opus-5-5-high`):**
   - Terima `handoff/BRIEF.md` -> buat branch fitur (`feat/<slice>`) -> jalankan `/poteto-mode` -> bukti runtime nyata -> `/no-comments` -> jalankan `scripts/verify-hygiene.sh`.
4. **Handoff ke `@interrogator` (`gemini-4-neon-xhigh`):**
   - `@poteto` selesai dulu (turn-taking ketat agar RAM tetap aman di bawah 15 GiB).
   - `@interrogator` mengaudit diff + bukti runtime di context bersih, menulis `PASS` atau `NEEDS_FIX` ke `handoff/REVIEW.md`.
5. **Pengiriman PR Seamless & Human Merge Gate (Model 2 - Repo-Scoped PAT + Protected `main`):**
   - Setelah `handoff/REVIEW.md` berstatus `PASS`, `@poteto` melakukan `git push -u origin <branch>`, membuka PR via `.github/PULL_REQUEST_TEMPLATE.md` (berisi Verification Artifacts + `Review Focus` 2-3 file boundary + 1 pertanyaan invariant/kegagalan), dan memantau CI (`gh run watch`).
   - Sebelum klik **Merge** ke `main` (`One-Way Door`), manusia menjalankan 4-Step Active Review Loop di [docs/HUMAN_MERGE_GATE.md](HUMAN_MERGE_GATE.md): (1) cek temuan Round 1 `handoff/REVIEW.md`, (2) telusuri 2-3 file boundary + 1 regression test, (3) live smoke 60 detik mencoba merusak fitur, (4) jawab pertanyaan invariant & lulus Tes Kepemilikan 2 Kalimat. Lihat [docs/OPENBOT_SETUP.md](OPENBOT_SETUP.md) untuk setup PAT 1-repo tanpa akses `Workflows`.
6. **Circuit Breaker (`MAX_RETRIES=3`):**
   - Jika gate atau test yang sama gagal 3 kali berturut-turut, hentikan loop dan eskalasi raw error ke manusia.

### Batas GUI vs CLI di OpenBot
- **OpenBot Desktop GUI** memegang eksklusif pembuatan/penghapusan bot dan pengaturan model/prompt di `openbot.db` (event-sourced SQLite, dilarang tulis SQL langsung).
- **CLI (`scripts/install.sh`)** memegang sinkronisasi filesystem: `GLOBAL_AGENTS.md`, `skills.json`, `comment-sicko.md`, `pstack-models.md`, dan 60 skills ke host, sandbox home, serta semua `OpenBot/Agents/agent-*/.agents/skills/`.

---

## 9. Prinsip Inti Lauren Tan (Sintesis V1-V5) dan Penerapannya di `agent-stack` v2.2.1

Berdasarkan sintesis presentasi dan Q&A Lauren Tan (V1 Matt Pocock, V2-V4 sesi SpaceX/xAI, dan V5 konferensi AI Engineer), `pstack` hanyalah satu bagian dari sistem yang lebih besar.
Berikut pemetaan jujur bagaimana setiap pilar diterjemahkan ke `agent-stack` v2.2.1 untuk workstation solo `15 GiB` RAM + zero-billing:

| Pilar Lauren Tan (V1-V4) | Esensi Prinsip | Implementasi Nyata di `agent-stack` v2.2.1 |
|---|---|---|
| **Trust Ladder & Michelin Kitchen** | Jangan lompat ke 100 cloud agents sebelum 1 agent lokal bisa dipercaya; engineer adalah Head Chef yang merawat kualitas lingkungan, bukan pabrik slop. | Klasifikasi eksplisit **Trust Ladder Rung (1-4)** di `handoff/BRIEF.md`; 2-bot ramping (`@poteto` + `@interrogator`) alih-alih cloud swarm mahal. |
| **Stop Being the Meat Proxy + Feature Map** | Beri agent "mata dan tangan" di app nyata sebelum investasi skill lain; sertakan Feature Map agar agent tidak asal klik. | `scripts/init-workspace.sh` men-scaffold `docs/FEATURE_MAP.md` hari pertama untuk dipakai `/create-verification-skill` dan `/maintain-verification-skill`. |
| **Hard Enforcement > Soft Rules** | `AGENTS.md` dan skills adalah pertahanan sekunder (soft); pertahanan utama adalah CI merah, tipe ketat, import boundary, dan linter yang menolak kebiasaan buruk. | `.github/workflows/ci.yml` di `agent-stack` + Git `pre-commit` hygiene hook otomatis via `scripts/init-workspace.sh` + aturan Atomic PR di `WORKSPACE_AGENTS_TEMPLATE.md`. |
| **Extract Determinism + Own Set of Knives** | Pindahkan kerja mekanis ke CLI/script; jangan telan mentah plugin orang lain; gali kegagalan nyata dari transkrip lama. | Direktori `custom-skills/` (ikut disync `install.sh` tanpa menyentuh `pstack/`) + `scripts/mine-transcripts.py` untuk menambang `transcript.jsonl`. |
| **Anti-Bias Evals (Unit Tests for Agents)** | Uji perubahan skill/prompt di direktori bernama netral agar tidak kena *eval awareness*, dan nilai dengan judge lintas model. | `scripts/eval-sandbox.sh` membuat `/tmp/work-task-XXXXXX` (bebas kata `eval`/`test`/`grade`) untuk diuji `@poteto` lalu dinilai `@interrogator` (`gemini-4-neon-xhigh`). |
| **Codebase Gardening + Pattern Buffer Queue** | Jangan tambal anti-pattern satu-satu secara reaktif; kumpulkan di buffer queue lalu bunuh seluruh kelas error sekali jalan lewat lint/CI. | `handoff/GARDENING_QUEUE.md` (scaffolded otomatis); pola dengan `Count >= 2` dipromosikan ke cek deterministik. |
| **One-Way Door & Programmatic Verifiability** | Otonomi penuh hanya sah pada *Two-Way Door* yang dapat diverifikasi secara programatik; *One-Way Door* wajib gerbang manusia / formal proof. | Field wajib `Door Type` dan `Programmatic Verifiability` di `handoff/BRIEF.md` + larangan auto-merge pada *One-Way Door*. |

### 9.1 Delta Konferensi V5 (*"All Code Is Slop (Except Mine)"*): Inverse Pyramid & 4-Layer Verification

V5 memformalkan alokasi waktu engineering dalam **Inverse Pyramid** (effort terbesar di atas, terkecil di bawah):
1. **Codebase (Terbesar - deterministik):** desain API bersih, pemisahan direktori/runtime boundary, melarang API *nuanced* di product code, dan aturan 2-tahap **`LINT_BLOCKED` -> `WEEDED`** (blokir pelanggaran baru lalu sapu bersih gulma lama di gelombang yang sama agar agent berikutnya tidak menirunya).
2. **Static & Automated Checks (Deterministik):** lint rules dengan **pesan error actionable** yang memaksa perbaikan root cause, typecheck ketat, dependency-graph blocking, dan larangan suppressions (`@ts-ignore`, `eslint-disable`, `# type: ignore`, `# noqa`) yang ditegakkan oleh `scripts/verify-hygiene.sh` + starter `--stack python|ts` di `scripts/init-workspace.sh`.
3. **4-Layer Verification (~70% budget token):** (a) Runtime execution + `docs/FEATURE_MAP.md` + custom CLI, (b) Formal verification (TLA+/Lean via `/create-formal-verification-skill`, bukan silver bullet tapi lapisan ekstra), (c) Property-based testing (`Hypothesis` / `fast-check` / UI fuzzing), dan (d) Visualisasi state machine (`/statechart`). Review manusia dan `@interrogator` bergeser dari baca diff teks ke audit **Verification Artifacts**.
4. **Prose (Terkecil - non-deterministik):** `AGENTS.md`, rules, dan skills hanya untuk judgment call yang tidak bisa di-encode ke kode. Hindari jebakan *meta-prose*: setelah harness bersih, investasikan mayoritas effort di codebase proyek nyata, bukan terus memoles dokumen meta-repo.

---

## 10. Audit Celah Residu dan Blindspot (Jujur + Mitigasi)

Setup v2.2.1 sudah menutup celah utama (CI workflow, Git `pre-commit` hook dengan 5 cek termasuk actionable suppression blocking, `--stack python|ts`, `--help`/`--dry-run`/`--json`, `FEATURE_MAP.md` DX + Gotchas, `GARDENING_QUEUE.md`, `custom-skills/`, `mine-transcripts.py`, `eval-sandbox.sh`, dan One-Way Door boundaries), namun secara jujur masih ada **4 celah residu** yang harus disadari:

| # | Celah Residu | Kenapa Terjadi | Mitigasi Praktis Saat Ini |
|---|---|---|---|
| 1 | **OpenBot Sandbox hanya override `HOME`, bukan OS namespace (`bwrap`)** | AppImage Electron OpenBot membutuhkan desktop/display socket; `openbot-sandbox` memakai `systemd-run` cgroup (RAM/Tasks cap), bukan `--unshare-net` / read-only rootfs. | Mengandalkan disiplin prompt + Git `pre-commit` hygiene hook + tidak pernah menaruh kredensial produksi di dalam `~/Work/openbot-sandbox/workspaces/`. |
| 2 | **Drift potensial antara `openbot/bots.json` dan `openbot.db` GUI** | Karena `openbot.db` event-sourced dan tidak ditulis lewat CLI, perubahan prompt di `openbot/prompts/*.md` tidak otomatis ter-update di UI OpenBot. | Setiap kali mengedit `poteto.md` atau `interrogator.md`, salin ulang manual ke pengaturan bot di OpenBot Desktop GUI. |
| 3 | **Plugin global di `~/.gemini/config/plugins/` tetap aktif di host** | Sesuai keputusanmu, `vercel-plugin` dan `data-agent-kit-plugin` dibiarkan aktif di host (`~50+` skill tambahan di system prompt). | Jika sesi `agy` di host terasa berat/boros context saat tidak mengerjakan Vercel/GCP, pindahkan sementara plugin tersebut dari `~/.gemini/config/plugins/` atau bekerja di OpenBot Sandbox (yang bersih dari plugin tersebut). |
| 4 | **Single-bot `/interrogate` di Direct `agy` tidak otomatis cross-vendor** | `invoke_subagent` hanya punya 4 tier, bukan vendor slug. | Gunakan OpenBot (`@poteto` -> `@interrogator`) atau `/swarm` saat membutuhkan audit silang Claude vs Gemini yang benar-benar lintas vendor. |

---

## 11. QnA Skenario Anti-Kritik (18 Skenario Nyata & Edge Cases)

### Q1: "Kenapa tidak pakai 1 bot saja di OpenBot biar 100% sama dengan Lauren Tan?"
**A:** Di Cursor, 1 chat bisa memanggil 4 model lintas vendor (`claude`, `gpt`, `grok`, `opus`) lewat subagent internal.
Di `agy`, `invoke_subagent` tidak mendukung pemilihan vendor lintas keluarga.
Jika pakai 1 bot saja, kamu kehilangan keunggulan terbesar `/interrogate` (blindspot Claude dibongkar oleh Gemini `xhigh` di context baru).
Dua bot (`@poteto` + `@interrogator`) adalah titik minimum yang menjaga 1 continuous builder context sekaligus mempertahankan true cross-family review.

### Q2: "Kenapa 4 bot sebelumnya (`orchestrator`, `architect`, `builder`, `reviewer`) dianggap anti-pattern?"
**A:** Karena memecah 1 alur kerja `poteto-agent` menjadi 3 bot pembuat (`orchestrator` -> `architect` -> `builder`) menciptakan efek telepon kaleng: context riset hilang saat pindah ke architect, context desain hilang saat pindah ke builder, dan banyak token terbuang untuk menulis/membaca file handoff internal.
Itu melanggar `principle-minimize-reader-load` dan `principle-laziness-protocol` milik `pstack` sendiri.

### Q3: "Apa bedanya `gemini-pro-orchestrator-neon` dengan `gemini-4-neon-{low,medium,high,xhigh}`?"
**A:** `gemini-4-neon-{low,medium,high,xhigh}` adalah model reasoning langsung dengan budget thinking tetap (`xhigh` paling dalam untuk audit adversarial seperti `@interrogator`).
`gemini-pro-orchestrator-neon` (`Orchestrator (Neon)`) dituning khusus untuk koordinasi multi-langkah dan delegasi tool/subagent.
Karena kita sudah menghapus bot orchestrator terpisah, `@interrogator` memakai `gemini-4-neon-xhigh` untuk kedalaman audit maksimal.

### Q4: "Untuk bug fix 10 menit, apakah saya wajib bikin `handoff/BRIEF.md` dan buka OpenBot?"
**A:** **Tidak.**
Untuk bug fix kecil, refactor lokal, atau investigasi cepat, langsung buka terminal di folder proyek dan jalankan `agy` dengan `/poteto-mode <goal + done check>`.
Strategic Layer (`BRIEF.md`) dan OpenBot 2-Bot hanya wajib untuk proyek baru, fitur besar, atau perubahan berisiko tinggi.

### Q5: "Bagaimana kalau `@poteto` atau `agy` berputar-putar memperbaiki error yang sama?"
**A:** Dua mekanisme berlaku:
1. Setelah **2 kegagalan** dengan premis yang sama, arahkan dengan `apply principle-attack-the-premise` agar agent membongkar asumsi dasarnya.
2. Setelah **3 kegagalan berturut-turut** (`MAX_RETRIES=3`), circuit breaker aktif: hentikan loop dan baca raw error bersama manusia.

### Q6: "Bagaimana kalau agent diam-diam menyisipkan `@pytest.mark.skip`, `it.skip`, atau `assert True` agar test terlihat hijau?"
**A:** `scripts/verify-hygiene.sh` secara deterministik memindai baris tambahan pada diff kode (`git diff` + `git diff --cached`) dan langsung menggagalkan gate (exit `2`).
Selain itu, `@interrogator` secara eksplisit diinstruksikan menolak approval tanpa bukti eksekusi runtime nyata (`principle-prove-it-works`).

### Q7: "Bagaimana kalau `/swarm` di `agy` bentrok dengan skill `swarm` milik `pstack`?"
**A:** Sesuai `pstack/docs/harness/antigravity.md`, Antigravity memiliki built-in `/swarm` untuk multi-worker pinned-model board.
Jika kamu ingin menjalankan playbook/pola `swarm` milik `pstack`, minta agent membaca `~/Projects/github/npcmaul/agent-stack/pstack/skills/swarm/SKILL.md` secara langsung.

### Q8: "Apakah saya boleh mengedit file di dalam `agent-stack/pstack/` kalau ada kata-kata yang kurang cocok?"
**A:** **Jangan.**
Invariant utama `agent-stack` adalah `pstack/` tetap **unmodified** agar update upstream dari `backnotprop/pstack` bisa di-sync bersih dalam 1 perintah `rsync` tanpa merge conflict.
Semua preferensi, override, atau adaptasi lokal wajib ditaruh di luar `pstack/` (`config/GLOBAL_AGENTS.md`, `docs/PERSONAL_PREFERENCES.md`, atau `openbot/prompts/`).

### Q9: "Bagaimana cara update `backnotprop/pstack` di masa depan tanpa merusak setup?"
**A:**
1. Clone `backnotprop/pstack` ke `/tmp/backnotprop-pstack`.
2. Jalankan `rsync -a --delete --exclude .git /tmp/backnotprop-pstack/ ~/Projects/github/npcmaul/agent-stack/pstack/`.
3. Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh`.
4. Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/smoke-test-benchmark.sh` untuk memastikan skor tetap `100/100`.

### Q10: "Kenapa `grilling` dipertahankan padahal 4 skill Nix lama lainnya dihapus?"
**A:** Empat skill lama (`test-driven-development`, `verification-before-completion`, `systematic-debugging`, `handoff`) langsung tumpang tindih dengan `tdd`, `principle-prove-it-works`, `poteto-mode` bug-fix, dan alur handoff `pstack` sehingga membingungkan routing model.
Sebaliknya, `pstack` tidak memiliki skill interogasi rencana interaktif seperti `grilling`, jadi mempertahankan `grilling` menambah nilai tanpa menimbulkan konflik.

### Q11: "Apakah `comment-sicko` benar-benar jalan di `agy`, atau cuma hiasan?"
**A:** Benar-benar jalan.
`scripts/install.sh` men-symlink `pstack/agents/comment-sicko.md` ke `~/.gemini/config/agents/comment-sicko.md` (baik di Host maupun di OpenBot Sandbox), sesuai spesifikasi path custom subagent di `pstack/docs/harness/antigravity.md`.

### Q12: "Bagaimana kalau saya membuat bot baru di OpenBot Desktop GUI suatu hari nanti?"
**A:** Bot baru yang dibuat lewat GUI tidak otomatis memiliki symlink 60 skill `pstack` di direktori `OpenBot/Agents/agent-<uuid>/.agents/skills/`.
Cukup jalankan ulang `bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh` (idempotent), lalu verifikasi dengan `bash scripts/smoke-test-benchmark.sh`.

### Q13: "Bagaimana kalau `verify-hygiene.sh` memblokir dokumentasi `.md` yang cuma menyebut contoh `assert True`?"
**A:** Sudah diperbaiki di `agent-stack` v2.0: scan anti-cheating hanya memeriksa diff kode/test (mengecualikan `*.md` dan `pstack/`), sedangkan scan pola raw secret (`AKIA...`, `ghp_...`, `sk-...`, private key header) tetap memindai **semua** file termasuk `.md`.

### Q14: "Kapan saya harus menukar model `@poteto` dari `claude-sonnet-5-5-high` ke `claude-opus-5-5-high`?"
**A:** Pakai `claude-sonnet-5-5-high` sebagai default harian karena lebih cepat untuk iterasi implementasi dan TDD.
Naikkan sementara ke `claude-opus-5-5-high` hanya saat menghadapi desain arsitektur baru yang sangat rumit (`/architect`, `/arena`), debugging race condition/statechart yang buntu, atau penulisan spesifikasi/RFC kritis.

### Q15: "Apa tanda paling jelas bahwa saya sedang menyalahgunakan `pstack`?"
**A:** Empat red flag utama (diambil dari `pstack/docs/guide/10-recipes-and-pitfalls.md` dan pengalaman nyata):
1. Kamu menulis daftar 6 skill secara manual di prompt alih-alih memberi goal + done check ke `/poteto-mode`.
2. Kamu menerima "sepertinya sudah benar / tes unit mock lulus" tanpa bukti di artifact nyata (`principle-prove-it-works`).
3. Kamu terus mengulang prompt perbaikan yang sama lebih dari 2 kali tanpa menghentikan dan menyerang premisnya (`principle-attack-the-premise`).
4. Kamu menjalankan 2 bot berat bersamaan di mesin 15 GiB RAM alih-alih turn-taking sekuensial.

### Q16: "Apakah saya harus meniru 30+ cloud agents, auto-merge, dan 2,500 PRs/bulan seperti Lauren Tan?"
**A:** **Tidak.**
Lauren sendiri secara eksplisit memperingatkan bahwa setup-nya didukung token tak terbatas di lab AI dan hanya boleh dipandang sebagai keputusan ROI.
Di mesin solo `15 GiB` RAM + zero-billing, kamu mengambil prinsip ber-ROI tertinggi (Hard CI > Soft Rules, Feature Map, Anti-Bias Evals, Pattern Buffer Queue, Atomic PRs) pada Rung 2-3 Trust Ladder tanpa membakar kuota atau kehilangan kendali kualitas.

### Q17: "Kapan saya harus berhenti otonom dan wajib review manual manusia (*One-Way Door*)?"
**A:** Kapan pun perubahan tidak dapat diverifikasi secara programatik dengan keyakinan tinggi atau sulit/mahal di-revert: migrasi destruktif database, sistem pembayaran/keuangan, autentikasi/keamanan produksi, publikasi eksternal, atau perubahan OS host.
Di `handoff/BRIEF.md`, tandai kasus seperti ini sebagai `One-Way Door` agar gerbang manusia selalu aktif.

### Q18: "Bagaimana cara tahu apakah editan saya pada `custom-skills/` atau prompt bot benar-benar meningkatkan kualitas dan bukan sekadar plasebo?"
**A:** Jalankan protokol Anti-Bias Eval: buat direktori uji netral lewat `bash scripts/eval-sandbox.sh` (tanpa kata `eval`/`test`/`grade` di path), jalankan skenario nyata di `@poteto`, lalu minta `@interrogator` (`gemini-4-neon-xhigh`) menilai hasilnya secara independen terhadap rubrik sebelum dan sesudah perubahan.
