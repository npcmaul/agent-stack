# Guidebook Operasional Lengkap `agent-stack` v3.1.1

Dokumen ini adalah panduan operasional end-to-end untuk menjalankan **`agent-stack` v3.1.1** (Hybrid Physical 2-Layer, 4-Bot Dual-Tier Gemini, `33` Curated Skills, `DESIGN.md` Ultra-Taste UI/UX, deterministic Harness & DS gates, `90%` hardware guard) di atas workstation solo Omarchy Linux (`15 GiB` RAM, `16` threads, RTX 2050 `4 GB` VRAM, zero-billing first).
Guidebook ini ditulis secara objektif dan brutally honest: memisahkan fakta hasil benchmark lokal dari asumsi, menjelaskan kapan protokol lengkap wajib dipakai vs kapan harus di-skip, memetakan seluruh `33` skill aktif dan kontraknya, membongkar celah residu yang masih ada, serta menjawab `20` skenario anti-kritik di lapangan.

---

## Daftar Isi

1. [Kebenaran Arsitektur & Bukti Benchmark Lokal](#1-kebenaran-arsitektur--bukti-benchmark-lokal)
2. [Matriks Komparasi 3 Mode Eksekusi (`Direct agy`, `OpenBot 4-Bot`, `Hermes v1.0.2+`)](#2-matriks-komparasi-3-mode-eksekusi-direct-agy-openbot-4-bot-hermes-v102)
3. [Customer Journey End-to-End (Tahap 0 sampai Tahap 7)](#3-customer-journey-end-to-end-tahap-0-sampai-tahap-7)
4. [Katalog Lengkap 33 Curated Skills, 1 Host Extra & `comment-sicko`](#4-katalog-lengkap-33-curated-skills-1-host-extra--comment-sicko)
5. [Steering Cheatsheet: Prinsip Produk, Lauren Tan V1-V5 & Agent Reliability](#5-steering-cheatsheet-prinsip-produk-lauren-tan-v1-v5--agent-reliability)
6. [Panduan `DESIGN.md` & Anti-Slop UI/UX Craft (Cabang `@swe`)](#6-panduan-designmd--anti-slop-uiux-craft-cabang-swe)
7. [Pemetaan Antigravity (`agy`), MCPs & Batas Runtime](#7-pemetaan-antigravity-agy-mcps--batas-runtime)
8. [Protokol Operasional OpenBot 4-Bot, `agent-roles.json` & Hardware Guard `90%`](#8-protokol-operasional-openbot-4-bot-agent-rolesjson--hardware-guard-90)
9. [Roadmap Graduasi ke Hermes Agent `v1.0.2+` (Pasca-`2027-01-09`)](#9-roadmap-graduasi-ke-hermes-agent-v102-pasca-2027-01-09)
10. [Audit Jujur Celah Residu & Blindspot v3.1.1 (Tanpa Gula-Gula)](#10-audit-jujur-celah-residu--blindspot-v311-tanpa-gula-gula)
11. [QnA Skenario Anti-Kritik (20 Kasus Nyata & Edge Cases)](#11-qna-skenario-anti-kritik-20-kasus-nyata--edge-cases)

---

## 1. Kebenaran Arsitektur & Bukti Benchmark Lokal

Sebelum menjalankan satu perintah pun, pahami `5` kebenaran struktural yang membentuk `agent-stack` v3.1.1 agar tidak ada ritual kosong atau salah kaprah:

1. **Direct 1-Hop Menang Telak Melawan Nested 2-Hop:**
   - Pada uji terisolasi `agy` (`12` cek deterministik), eksekusi bertingkat `L1 -> L2 Sub-Orchestrator -> 3x L3 Workers` memang lolos `12/12`, tetapi menghabiskan **`3.82x` total token** (`2,685,972` vs `703,862`), **`4.17x` LLM turns** (`50` vs `12`), berjalan **`68.4%` lebih lambat** (`617.3s` vs `366.6s`), dan terkena `23,991` cold cache-miss token pada Stage 2.
   - Konsekuensinya tegas: tiga cabang Layer 2 (`@swe`, `@harness`, `@ds`) berjalan **langsung dalam satu continuous context (`1-hop`) secara default**.
   - Spawn `<= 2` subagent disjoint hanya diizinkan saat slice melampaui `> 400` LoC, breadth-first sweep, atau parallel eval/hypothesis tree **dan** `scripts/resource-guard.sh` melaporkan RAM `< 80%`.
2. **33 Skill Ringkas Mengalahkan 129 Skill Gemuk (`-74.4%` Pengurangan):**
   - Uji A/B pada model `flash` membuktikan `3` skill ringkas (`~900` token) menaikkan skor perilaku dari **`9/12` (`75%`, menghasilkan UI ungu/`Inter` slop, tanpa `empty`/`Undo`, dan menyisipkan `# noqa`)** menjadi **`12/12` (`100%`, `+25 pp`, `0` suppression)** sambil berjalan **`3.4%` lebih cepat** dan memakai **`9.2%` lebih sedikit token** (`573k` vs `631k`).
   - Karena itu, `core/skills/manifest.json` hanya mengaktifkan `33` skill (`16` verbatim `pstack/skills/` + `17` skill domain `<= 180` baris), sementara `pstack/` tetap utuh `60` skill dengan `0` edit lokal.
   - Selain itu, `24` file `principle-*` terpisah dikonsolidasi ke satu referensi statis [`core/rules/PRINCIPLES.md`](../core/rules/PRINCIPLES.md) agar metadata Turn-1 tidak bengkak.
3. **Isolasi Plugin Global Memangkas `~22.7k` Cold Turn-1 Token:**
   - Audit `transcript.jsonl` membuktikan setiap spawn subagent di host sebelumnya membayar `22.7k-23.5k` cold Turn-1 token akibat `vercel-plugin` (`40` skill / `296` MCP tools) dan `data-agent-kit-plugin` (`22` skill / `148` MCP tools).
   - Flag `--isolate-host-plugins` pada `scripts/install.sh` memindahkan keduanya ke `~/.gemini/config/plugins-disabled/` (opt-in per proyek), menyisakan hanya `second-brain` (`9` tools) dan `graphify` (`12` tools).
4. **Kebenaran Jujur tentang 4-Bot Dual-Tier Gemini:**
   - Layer 1 (`@orchestrator`) memakai **`gemini-4-neon-xhigh`** (`Gemini Neon XHigh`) untuk discovery, strategi, `intent-grill`, arsitektur, routing, dan audit Verification-First di context bersih.
   - Layer 2 (`@swe`, `@harness`, `@ds`) memakai **`gemini-pro-orchestrator`** (`Orchestrator (Carbon)`, dengan alternatif berat `gemini-pro-orchestrator-neon`).
   - Jujur secara epistemik: pada OpenBot 1-thread, `@orchestrator` dan L2 sama-sama keluarga Gemini dan `@orchestrator` masih membawa riwayat perancangan Tahap 2 (hanya terisolasi dari log builder L2, bukan fresh vs perancang). Karena itu, Tahap 6 disebut **L2-Isolated Verification-First Review** untuk Two-Way Door `<= 200` LoC dan wajib naik ke **thread baru** (`> 200` LoC / arsitektur / security-adjacent) atau **cross-vendor CLI read-only** (`One-Way Door`) memakai [`FALSIFICATION_BRIEF_TEMPLATE.md`](../core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md) (lihat [WORKFLOW_STANDARD.md §3.5](WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)).
5. **Satu Core Portabel untuk `agy`/OpenBot Hari Ini & Hermes `v1.0.2+` Besok:**
   - Seluruh aturan, prompt, skill, schema JSON, template kontrak, dan stack starter tinggal di `core/` tanpa coupling ke OpenBot atau Hermes.
   - Adaptor aktif hari ini adalah `adapters/agy-openbot/`; adaptor `adapters/hermes/` sengaja terkunci sampai seluruh `6` gate di [`adapters/hermes/MIGRATION_CHECKLIST.md`](../adapters/hermes/MIGRATION_CHECKLIST.md) lulus setelah `2027-01-09`.

---

## 2. Matriks Komparasi 3 Mode Eksekusi (`Direct agy`, `OpenBot 4-Bot`, `Hermes v1.0.2+`)

| Dimensi | Mode A: Direct `agy` CLI (1 Sesi) | Mode B: OpenBot 4-Bot Dual-Tier Gemini (Aktif) | Mode C: Hermes Agent `v1.0.2+` (Pasca-`2027-01-09`) |
|---|---|---|---|
| **Status Saat Ini** | **AKTIF** (kerja harian cepat) | **AKTIF** (proyek multi-branch & produk utuh) | **PROTOTYPE / GATED** (tunggu 6 gate lulus) |
| **Topologi** | 1 sesi terminal `agy` + `invoke_subagent` | `User <-> @orchestrator` -> `@swe` / `@harness` / `@ds` | 4 profil headless (`dashboard.sessions: gateway`) |
| **Model Roster** | `agy --model gemini-4-neon-xhigh` atau `gemini-pro-orchestrator` | L1 `gemini-4-neon-xhigh`; L2 `gemini-pro-orchestrator` (`Orchestrator Carbon`) | 4 `config.prototype.yaml` (L1 Neon XHigh + L2 Orchestrator Carbon) |
| **Skill Aktif** | `33` curated + `grilling` (`<= 2-3` per fase) | Opsional per-bot `15-20` skill via `agent-roles.json` | `15-20` skill via `cp -a` (`hermes-skills-safe`) |
| **Isolasi & RAM** | Proses lokal + `resource-guard.sh` | `systemd-run` (`MemoryHigh=9G`, `MemoryMax=11G`) | Docker `6144 MB` / `4 CPU` (`--pids-limit=512`) |
| **Kapan Dipakai** | **Bug fix `< 30` menit**, refactor lokal, investigasi cepat | **Produk baru, UI serius (`DESIGN.md`), FDE, Harness/DS pipeline** | Setelah OAuth pilot `2027-01-09` jelas & Hermes lokal naik ke `v1.0.2+` |

---

## 3. Customer Journey End-to-End (Tahap 0 sampai Tahap 7)

Ikuti jalur ini dari ide mentah sampai kode terverifikasi di `main`.
Untuk bug fix kecil `< 30` menit di proyek yang sudah berjalan (Mode A Direct `agy`), **lewati Tahap 1-2** dan langsung eksekusi; jika fix menyentuh boundary/kontrak/bug berulang, perbarui `1` baris di `docs/FEATURE_MAP.md` pasca-commit (tanpa ceremony `BRIEF.md`/`ROADMAP.md`) agar tidak terjadi drift state.

### Tahap 0 - Setup Host, Resource Check & Scaffolding Workspace
1. Sinkronkan core global dan isolasi plugin gemuk (idempotent, jalankan ulang tiap menambah bot di OpenBot GUI):
   ```bash
   bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh --isolate-host-plugins
   ```
2. Verifikasi instalasi (`100/100`) dan cek kapasitas hardware saat ini:
   ```bash
   bash ~/Projects/github/npcmaul/agent-stack/scripts/smoke-test-benchmark.sh
   bash ~/Projects/github/npcmaul/agent-stack/scripts/resource-guard.sh --json
   ```
3. Scaffold proyek baru sesuai stack (`ts-react`, `python-harness`, `python-ds`, atau `hybrid`):
   ```bash
   bash ~/Projects/github/npcmaul/agent-stack/scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project-name> --stack hybrid
   ```
   Perintah ini otomatis membuat `AGENTS.md`, `DESIGN.md`, `handoff/BRIEF.md`, `handoff/FALSIFICATION_BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, stack starters (`eslint.boundaries.mjs`, `pyproject.toml`, `evals/promptfoo.yaml`, `tests/test_leakage_guard.py`), serta Git hooks `pre-commit` dan `pre-push`.

### Tahap 1 - Discovery, Validasi Pasar & Strategi (`@orchestrator`)
- **Wajib untuk produk baru, fitur berbayar, atau proyek FDE klien.**
- `@orchestrator` (`gemini-4-neon-xhigh`) menerapkan prinsip *Start With Pain, Not Solutions* sebelum 1 baris kode ditulis:
  1. **`product-discovery`:** Jalankan **5-Part Problem Filter** (nyeri nyata, pembeli/user terjangkau, workaround manual aktif, willingness to pay, wedge `<= 1` minggu), **B2B Mom Test** (pisahkan buyer vs user, cari insiden nyata terbaru), dan mining ulasan bintang `1-3` kompetitor.
  2. **`strategy-offer`:** Uji posisi unik lewat **Opposites Game** dan **How Cascade**, buang kata klise (*Strip Value Judgments*), paketkan penawaran dengan **4 Offer Levers** (dream outcome, mechanism, speed, guarantee), validasi ekonomi **PRV** (`>= 90%` retensi, rasio CAC:ARR:EV) atau **4 Startup Tests**, dan diagnosis satu kendala utama lewat **RACE / Mosy 6**.
  3. **`fde-deploy` (khusus FDE / operasional bisnis):** Tangkap bahan mentah operasional (PDF, screenshot, spreadsheet berantakan, chat thread) dulu, bangun otomasi deterministik sebelum menambah LLM, terapkan **Shadow Mode** dulu sebelum live, dan hitung ROI berdasarkan **Revenue, Risk, atau Cost**.
  4. **`gtm-growth-loop` (on-demand saat siap rilis):** Jalankan hanya ketika produk/fitur siap distribusi (landing copy, distribusi, loop retensi).

### Tahap 2 - Touchpoint Manusia 1: `intent-grill` & Penguncian Kontrak (`@orchestrator`, `1-2` menit)
1. `@orchestrator` secara diam-diam menjalankan `/reframe` dan `/sharpen` atas ide atau slice `TODO` berikutnya di `docs/ROADMAP.md`.
2. `@orchestrator` menyajikan **1 ronde padat (`2-4` pertanyaan)** dengan format Executive Presence (Headline First, Story Before Specs): setiap opsi layak produksi (zero strawman) dan opsi default memakai referensi terbaik dunia nyata.
3. Aksi manusia super ringan:
   - Balas **`yes`** untuk menyetujui seluruh default dan langsung mengeksekusi.
   - Balas override spesifik (misal `Q2: B, pakai genre data`) atau sisipkan ide baru di `Operator Interrupts`.
4. `@orchestrator` mengunci 3 kontrak ringkas:
   - `handoff/BRIEF.md` (`<= 55` baris, memuat 5-Part Filter, single constraint, dan explicit kill criterion).
   - `DESIGN.md` (`<= 120` baris, wajib untuk semua repo ber-UI).
   - `docs/ROADMAP.md` (`<= 60` baris, memecah milestone menjadi wave/slice `<= 400` net logic LoC).

### Tahap 3 - Staged Routing & Hardware Guard (`scripts/resource-guard.sh`)
- Kebijakan default OpenBot adalah **sekuensial (`1` bot Layer 2 aktif per waktu) + Pola A** (approve & merge Wave 1 ke `main` di Tahap 7 sebelum Wave 2 di-branch dari `main`), sehingga tidak terjadi tabrakan `.git/HEAD`/`.git/index` maupun duplikasi RAM 2x deps (biaya jujurnya: latensi serial `T(S1.1) + T(S1.2)`).
- `scripts/resource-guard.sh --json` melaporkan **kapasitas hardware** (`< 80%` `GREEN` kapasitas `2`; `80-89%` `WARN` throttle ke `1`; `>= 90%` `BLOCKED` exit `3`).
- Eksekusi paralel `2` bot di OpenBot hanyalah **pengecualian manual** dengan `git worktree` terpisah per bot, preflight disjoint penuh (termasuk lockfile/config/port), cek `status --porcelain` bersih di checkout utama + worktree lain, serta tunduk pada kriteria **Suspensi & Graduasi** di [WORKFLOW_STANDARD.md §3.4](WORKFLOW_STANDARD.md#34-concurrency-policy-default-sequential--pola-a-manual-worktree-exception-suspension--graduation).

### Tahap 4 - Eksekusi Otonom Layer 2 (`gemini-pro-orchestrator` / `Orchestrator (Carbon)`)
Setiap cabang bekerja langsung pada branch `feat/<slice>` atau `fix/<slug>` (dilarang di `main`), maksimal `<= 400` net logic LoC per slice, dalam satu continuous context (`1-hop`):

#### A. Alur Cabang `@swe` (`45%` Prioritas - Full-Stack & Ultra-Taste UI/UX)
1. **Fase 1 - Kontrak Desain:** Baca `DESIGN.md` di root repo (Genre, Taste Dials, OKLCH tokens, 6 retention hooks, aturan live-value onboarding).
2. **Fase 2 - Bangun Visual (Pilih SATU, jangan muat keduanya bersamaan):**
   - Muat **`taste-frontend`** untuk landing page, marketing site, hero surface, atau storefront publik.
   - Muat **`impeccable-product`** untuk aplikasi produk kompleks, dashboard, workflow multi-screen, state clarity, dan reversibilitas **Undo**.
3. **Fase 3 - Polish Gerakan (hanya setelah layout bekerja):** Muat **`motion-craft`** (physics springs, ease-out, kapan TIDAK perlu animasi, `prefers-reduced-motion`, `LazyMotion`).
4. **Fase 4 - Verifikasi Live & Break-Testing:** Muat **`browser-verify-cli`** (`agent-browser` CLI dengan compact `@ref` snapshots, `82-93%` lebih hemat dari `playwright-mcp`). Wajib menguji happy path + **Undo**, **empty state**, **error/offline state**, responsive desktop (`1440x900`) & mobile (`375x812`), `0` console error, dan mengambil **1 screenshot final**.
5. **Penutupan SWE:** Jalankan `tsc --noEmit`, `eslint.boundaries`, unit/contract tests, `comment-sicko` (`/no-comments`), dan `/unslop`.

#### B. Alur Cabang `@harness` (`35%` Prioritas - Logic Loops, Memory, Evals & MCP)
1. **Fase 1 - Batas Deterministik:** Muat **`harness-eval-boundary`**; pindahkan semua aturan pasti ke kode/API/schema ketat sebelum memanggil LLM; bangun fallback fail-closed dan injection barrier terhadap input untrusted.
2. **Fase 2 - Reliabilitas Memori:** Muat **`memory-reliability`**; terapkan prioritas konflik berdasarkan source trust & valid time, biarkan fakta yang tidak sebanding tetap *unresolved* (jangan menebak), invalidasi fakta turunan saat fakta hulu berubah, utamakan **Context Reset** daripada lossy compaction, dan sertakan **SHA-256 fact fingerprints** anti-echo.
3. **Fase 3 - Eval Hill-Climbing:** Muat **`eval-hillclimb`**; buat golden dataset lebih dulu, jalankan `Promptfoo` YAML (`evals/promptfoo.yaml`, wajib `pass_rate == 1.0` untuk deterministic/injection/schema suite) dan `Inspect AI` untuk trajektori sandbox multi-turn sambil mengukur varians antar-run.
4. **Fase 4 - Tool & Skill Craft:** Gunakan **`mcp-builder`** (`< 25` active tools, deferred loading, error contract deterministik, zero secret mount di container) dan **`skill-creator`** (`<= 180` baris, diuji A/B di `scripts/eval-sandbox.sh`).
5. **Penutupan Harness:** Jalankan `ruff`, `mypy --strict`, `pytest` + `hypothesis`, `comment-sicko`, dan `/unslop`.

#### C. Alur Cabang `@ds` (`20%` Prioritas - Data Pipelines, EDA & Reproducibility)
1. **Stack Lokal `15 GiB`:** `uv` (locked), DuckDB/Polars (EDA multi-GB in-process), `marimo` (reactive Git-native notebook tanpa hidden state Jupyter), dan MLflow lokal.
2. **Fase 1 - Profiling Heterogen (`ds-experiment-loop` / DS-STAR):** Inspeksi file mentah (CSV/Parquet/JSON/PDF/spreadsheet), catat SHA-256 raw dataset, profil missing/outlier, dan target leakage risk.
3. **Fase 2 - Penjaga Anti-Leakage (`ds-repro-guard`):** Kunci random seed dan **split data LEBIH DULU**; fit seluruh imputer, scaler, encoder, dan outlier cap strictly di train/CV fold.
4. **Fase 3 - Eksplorasi Hipotesis (`ds-experiment-loop` / AIDE Tree-Search):** Bandingkan hipotesis secara bercabang di `marimo`, log parameter/seed/SHA-256/held-out metrics ke MLflow lokal, backtrack dari cabang buntu.
5. **Fase 4 - Produksi & Vetting (`marimo-reactive` + `benchmark-checklist`):** Refaktor pipeline pemenang ke modul `.py` `uv`-locked, buktikan **`2x` eksekusi beruntun menghasilkan report SHA-256 bit-identical**, dan loloskan **counterfactual test-row mutation test** (`tests/test_leakage_guard.py`).

### Tahap 5 - Hygiene Gate & Evidence Bundle (Checklist `branch-handoff.schema.json` Non-Enforced)
Sebelum menyerahkan pekerjaan ke `@orchestrator`, cabang Layer 2 menjalankan:
1. `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh --base origin/main <workspace>` (**gerbang otomatis** yang juga dicegat oleh Git `pre-commit` / `pre-push` hook, sekaligus mencetak telemetri deterministik `AUDIT_TIER: TIER_1_DEFAULT | TIER_2_REQUIRED` dari `net_logic_loc` dan `risk_paths` nyata).
2. Menyusun Evidence Bundle dengan mengikuti [`core/contracts/branch-handoff.schema.json`](../core/contracts/branch-handoff.schema.json) sebagai **checklist kelengkapan opsional (non-enforced)** (`slice_id`, `head_sha`, bukti runtime nyata, trade-off terbuka) lalu `@mention @orchestrator`.

### Tahap 6 - L2-Isolated Verification-First Review & Audit Bertingkat (`@orchestrator` di `gemini-4-neon-xhigh`)
1. `@orchestrator` mengaudit **Verification Artifacts terlebih dahulu** (bukan menebak dari prosa diff): output `verify-hygiene.sh` (termasuk sinyal `audit_tier`), dampak struktural lewat `graphify` (`get_pr_impact`), bukti live (`agent-browser`, `Promptfoo`, atau `2x` SHA-256 + leakage test), dan zero lint/type suppression.
2. Terapkan **audit bertingkat berbasis risiko** ([WORKFLOW_STANDARD.md §3.5](WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)): Two-Way Door `<= 200` LoC cukup same-thread + bukti deterministik + Touchpoint 2 (`30-60` detik); `> 200` LoC / arsitektur / security-adjacent (ditandai deterministik oleh `verify-hygiene.sh --base`) wajib lolos pre-check di **Thread A** dulu lalu diaudit lewat **jalur cepat headless `agy -p` (`0` pindah thread GUI)** atau **GUI Thread B** (`~2-3` menit happy-path; `+2` perpindahan thread / `+1-2` menit per retry `NEEDS_FIX` dengan fix L2 selalu di Thread A & re-audit pakai ulang Thread B pada `git diff <prev_sha>..HEAD` + full gates; Thread C hanya jika redesign `> 200` LoC) memakai pointer zero-prosa `handoff/FALSIFICATION_BRIEF.md` (dari [`FALSIFICATION_BRIEF_TEMPLATE.md`](../core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md), daftar gate deterministik wajib per stack bersifat tetap - auditor boleh menambah, tidak boleh mengurangi; larang `second-brain`, izinkan `graphify` code-only dengan **setiap query dicatat di `handoff/REVIEW.md`**; `invoke_subagent` di OpenBot GUI berstatus `INCONCLUSIVE`); `One-Way Door` wajib **sesi CLI lintas vendor di disposable detached worktree** (`~5-10` menit + 1 kalimat ketakutan terburuk manusia, mis. `agy --model claude-opus-5-5-high`, cetak laporan ke stdout/`/tmp/`, pastikan `git status --porcelain` checkout utama bersih & buang worktree DULU baru salin verdict ke `handoff/REVIEW.md`).
3. `@orchestrator` menulis verdict + **mode audit, slug model, dan setiap query `graphify` Tier 2/3** ke `handoff/REVIEW.md` dengan mengikuti [`core/contracts/review.schema.json`](../core/contracts/review.schema.json) sebagai **checklist panduan (non-enforced, bukan validasi mesin)**:
   - **`NEEDS_FIX`:** Kembalikan ke cabang Layer 2 dengan temuan spesifik + repro command (`MAX_RETRIES=3`; jika gagal `3x`, eskalasi raw error ke manusia).
   - **`PASS`:** Langsung perbarui status slice di `docs/ROADMAP.md` & `docs/FEATURE_MAP.md`, catat pola berulang atau `[HANDOFF_FRICTION]` ke `handoff/GARDENING_QUEUE.md`, dan simpan pelajaran strategis lintas-proyek ke `second-brain`.

### Tahap 7 - Touchpoint Manusia 2: 1-Screen Headline Report, 1-Click Push & Gardening (`30-60s` Tier 1 | `~2-3m` Tier 2 | `~5-10m` Tier 3)
1. `@orchestrator` menampilkan **1-Screen Headline Report**: 1 kalimat hasil, `diff_stat` & `HEAD` SHA, **Top Finding Caught & Fixed**, dan bukti live (atau 1 screenshot final).
2. Setelah manusia memberi persetujuan **1-Click Push**:
   - Push `feat/<slice>` -> buat PR (jika repo-scoped PAT terpasang) -> tunggu CI hijau -> squash-merge ke `main` -> `git pull --ff-only origin main` -> hapus branch lama.
   - Langsung buka ronde `intent-grill` untuk slice `TODO` berikutnya di `docs/ROADMAP.md`.
3. **Evolusi Berkala:** Jalankan `python3 scripts/mine-transcripts.py --limit 20` sebelum `/reflect` atau `/correct`, lalu promosikan setiap pola berulang (`Count >= 2` di `handoff/GARDENING_QUEUE.md`) melalui siklus 2-tahap **`OPEN -> LINT_BLOCKED -> WEEDED`**.

---

## 4. Katalog Lengkap 33 Curated Skills, 1 Host Extra & `comment-sicko`

Seluruh `33` skill dikelola satu pintu di [`core/skills/manifest.json`](../core/skills/manifest.json) (`16` verbatim `pstack/skills/` + `17` skill ringkas `<= 180` baris di `core/skills/`).
Seluruh `17` skill buatan `core/skills/` aktif otomatis di katalog `<skills>` `agy`, sedangkan `16` skill vendored `pstack/` membawa `disable-model-invocation: true` sehingga dimuat on-demand melalui `read_file` pada `~/.agents/skills/<name>/SKILL.md` (tercatat di `config/GLOBAL_AGENTS.md` + prompt peran terkait).

### 4.1 Grup `shared` (`11` Skills - Aktif di Semua Bot)

| # | Skill | Sumber | Fungsi Utama |
|---|---|---|---|
| 1 | `how` | `pstack/skills/how` | Eksplorasi read-only cara kerja subsistem sebelum mengedit kode |
| 2 | `why` | `pstack/skills/why` | Telusuri sejarah desain dan alasan kode lama agar tidak merusak invariant |
| 3 | `tdd` | `pstack/skills/tdd` | Test-driven development berbasis perilaku nyata, bukan mock internal |
| 4 | `correct` | `pstack/skills/correct` | Ubah kesalahan berulang menjadi cek deterministik (lint/test/script) |
| 5 | `no-comments` | `pstack/skills/no-comments` | Panggil `comment-sicko` untuk menghapus komentar narasi & menandai workaround |
| 6 | `unslop` | `pstack/skills/unslop` | Bersihkan gaya bahasa AI di docs, README, commit message, dan PR body |
| 7 | `create-verification-skill` | `pstack/skills/create-verification-skill` | Buat skill verifikasi lokal yang menguji app/CLI/UI sungguhan |
| 8 | `reflect` | `pstack/skills/reflect` | Ekstrak pelajaran terukur pasca-sesi tanpa menambah bloat prosa |
| 9 | `reframe` | `pstack/skills/reframe` | Petakan ide mentah ke istilah & pola industri yang tepat |
| 10 | `sharpen` | `pstack/skills/sharpen` | Tajamkan prompt/spesifikasi ke standar profesional sebelum dieksekusi |
| 11 | `statechart` | `pstack/skills/statechart` | Modelkan transisi state, retry, dan concurrency secara eksplisit |

### 4.2 Grup `l1` (`9` Skills - Khusus `@orchestrator`, Total `20` bersama `shared`)

| # | Skill | Sumber | Fungsi Utama |
|---|---|---|---|
| 12 | `architect` | `pstack/skills/architect` | Tetapkan data shape, tipe, dan batas modul sebelum delegasi L2 |
| 13 | `blast-radius` | `pstack/skills/blast-radius` | Audit dampak perubahan ke seluruh caller & boundary (bersama `graphify`) |
| 14 | `interrogate` | `pstack/skills/interrogate` | Review adversarial sebelum atau sesudah implementasi berisiko tinggi |
| 15 | `no-prose` | `pstack/skills/no-prose` | Output super padat tanpa basa-basi naratif |
| 16 | `intent-grill` | `core/skills/l1/intent-grill` | Pre-polish `/reframe` + `/sharpen` -> 1 ronde `2-4` opsi zero-strawman |
| 17 | `product-discovery` | `core/skills/l1/product-discovery` | 5-Part Problem Filter, B2B Mom Test, mining ulasan bintang 1-3 |
| 18 | `strategy-offer` | `core/skills/l1/strategy-offer` | Opposites Game, How Cascade, 4 Offer Levers, PRV, RACE / Mosy 6 |
| 19 | `fde-deploy` | `core/skills/l1/fde-deploy` | Tangkap workflow kotor nyata -> otomasi deterministik -> Shadow Mode -> ROI |
| 20 | `gtm-growth-loop` | `core/skills/l1/gtm-growth-loop` | Launch messaging, distribusi, dan loop retensi pasca-validasi produk |

### 4.3 Grup `swe` (`4` Skills - Khusus `@swe`, Total `15` bersama `shared`)

| # | Skill | Sumber | Fungsi Utama |
|---|---|---|---|
| 21 | `taste-frontend` | `core/skills/swe/taste-frontend` | Art direction & Taste Dials untuk landing page, marketing, hero, storefront |
| 22 | `impeccable-product` | `core/skills/swe/impeccable-product` | OKLCH, State Clarity, Undo, multi-screen & 6 retention hooks untuk app/dashboard |
| 23 | `motion-craft` | `core/skills/swe/motion-craft` | Physics springs (`motion`), ease-out, `prefers-reduced-motion`, `LazyMotion` |
| 24 | `browser-verify-cli` | `core/skills/swe/browser-verify-cli` | Verifikasi & break-testing via `agent-browser` CLI + 1 screenshot final |

### 4.4 Grup `harness` (`5` Skills - Khusus `@harness`, Total `16` bersama `shared`)

| # | Skill | Sumber | Fungsi Utama |
|---|---|---|---|
| 25 | `harness-eval-boundary` | `core/skills/harness/harness-eval-boundary` | Deterministic-before-LLM, typed I/O, fail-closed fallbacks, injection barriers |
| 26 | `eval-hillclimb` | `core/skills/harness/eval-hillclimb` | Golden dataset dulu, `Promptfoo` YAML CI, `Inspect AI` trajectories, variance scoring |
| 27 | `memory-reliability` | `core/skills/harness/memory-reliability` | Bi-temporal trust, konflik unresolved, dependency invalidation, SHA-256 anti-echo |
| 28 | `mcp-builder` | `core/skills/harness/mcp-builder` | Desain MCP ramping (`<= 25` tools), deferred loading, error contract deterministik |
| 29 | `skill-creator` | `core/skills/harness/skill-creator` | Authoring `SKILL.md <= 180` baris terverifikasi A/B di `eval-sandbox.sh` |

### 4.5 Grup `ds` (`4` Skills - Khusus `@ds`, Total `15` bersama `shared`)

| # | Skill | Sumber | Fungsi Utama |
|---|---|---|---|
| 30 | `benchmark-checklist` | `pstack/skills/benchmark-checklist` | Audit validitas statistik, definisi pembilang/penyebut, dan bias benchmark |
| 31 | `ds-repro-guard` | `core/skills/ds/ds-repro-guard` | Split-first zero leakage, pinned seeds, raw SHA-256, 2x bit-identical, counterfactual test |
| 32 | `ds-experiment-loop` | `core/skills/ds/ds-experiment-loop` | DS-STAR heterogeneous file analysis + AIDE tree-search + local MLflow |
| 33 | `marimo-reactive` | `core/skills/ds/marimo-reactive` | Reactive Git-native `marimo` notebooks + DuckDB/Polars -> modul `.py` `uv`-locked |

### 4.6 Tambahan Global Non-Manifest (`2` Komponen)
- **`grilling` (Host Extra):** Dipertahankan di `~/.agents/skills/grilling` untuk sesi interogasi ide manual interaktif tanpa bentrok dengan `intent-grill`.
- **`comment-sicko` (Global Subagent):** Disync ke `~/.gemini/config/agents/comment-sicko.md` (Host + Sandbox) dari `pstack/agents/comment-sicko.md` untuk memangkas komentar narasi dan menandai workaround.

---

## 5. Steering Cheatsheet: Prinsip Produk, Lauren Tan V1-V5 & Agent Reliability

Gunakan tabel ini saat agent mulai melenceng, overengineering, atau mengambil jalan pintas.
Seluruh pilar di bawah sudah diringkas dalam [`core/rules/PRINCIPLES.md`](../core/rules/PRINCIPLES.md) dan disync otomatis ke `~/.agents/PRINCIPLES.md`.

| Gejala Masalah di Sesi | Prinsip yang Dilanggar | Kalimat Steering Cepat |
|---|---|---|
| Agent langsung mau coding ide yang belum terbukti dibutuhkan pasar | **Start With Pain / 5-Part Filter** | `"Stop coding. Jalankan product-discovery 5-Part Filter + Opposites Game dulu."` |
| Agent mengusulkan LLM untuk aturan validasi/routing yang pasti | **Deterministic Before LLM** | `"Terapkan harness-eval-boundary: pindahkan aturan pasti ke kode/schema, nol LLM."` |
| Agent memperbaiki error yang sama 2x dengan pendekatan identik | **Attack the Premise** | `"Sudah 2x gagal di premis sama. Berhenti menambal, serang dan uji premis dasarnya."` |
| Agent menambah wrapper, flag, atau abstraksi baru di atas kode lama | **Subtract Before You Add** | `"Hapus kode mati dan migrasi caller dulu sebelum menambah apa pun."` |
| Agent membuat UI generik ungu/indigo, font `Inter`, tanpa `empty`/`Undo` | **Evidence Over Surface Polish** | `"Baca ulang DESIGN.md. Hapus slop, perbaiki token OKLCH, dan break-test empty/error/Undo."` |
| Agent bilang "kompilasi lolos & mock test hijau" tanpa jalankan app asli | **Prove It Works / 4-Layer Verification** | `"Bukti mock ditolak. Buktikan di artifact nyata (agent-browser / Promptfoo / 2x SHA-256)."` |
| Agent menyisipkan `# type: ignore`, `# noqa`, `@ts-ignore`, atau `skip` | **Inverse Pyramid / Anti-Cheating** | `"Dilarang suppression atau skip. Perbaiki root cause sampai verify-hygiene.sh PASS."` |
| Agent menulis ulang seluruh riwayat diskusi saat handoff antar-bot | **Anti-Echo & Minimize Reader Load** | `"Gunakan branch-handoff.schema.json + fact_fingerprints_sha256, jangan echo konteks."` |
| Agent melakukan scaling/imputation sebelum train/test split | **Split-First Zero Leakage** | `"Terapkan ds-repro-guard: split dulu dengan seed terkunci, lalu loloskan counterfactual test."` |
| Instruksi teks yang sama sudah kamu ulang 2 kali di sesi berbeda | **Encode Lessons in Structure** | `"Catat ke GARDENING_QUEUE.md lalu ubah menjadi rule lint/test permanen (LINT_BLOCKED -> WEEDED)."` |

### Ringkasan Inverse Pyramid (Lauren Tan V5)
Alokasikan effort secara terbalik dari kebiasaan buruk umum:
1. **Architecture & Codebase (Terbesar):** batas modul bersih, data shape jelas, `DESIGN.md`, larangan API rawan salah pakai.
2. **Static & Automated Checks:** strict types, `eslint.boundaries.mjs`, `ruff`/`mypy --strict`, `verify-hygiene.sh`, Git hooks, CI merah.
3. **4-Layer Live Verification:** runtime proof (`agent-browser`, `Promptfoo`, `2x` SHA-256), formal/statechart, property-based (`hypothesis`), visual sanity.
4. **Prose (Terkecil):** `AGENTS.md <= 60` baris, `SKILL.md <= 180` baris, `BRIEF.md <= 55` baris. Jangan terjebak *meta-work* memoles dokumen terus-menerus ketika belum ada produk nyata yang dikirim.

---

## 6. Panduan `DESIGN.md` & Anti-Slop UI/UX Craft (Cabang `@swe`)

Setiap repositori yang memiliki antarmuka pengguna wajib memiliki `DESIGN.md` di root (`<= 120` baris, disalin dari [`core/contracts/DESIGN_TEMPLATE.md`](../core/contracts/DESIGN_TEMPLATE.md)) yang dikunci oleh `@orchestrator` sebelum `@swe` menulis 1 komponen pun:

1. **5 Design Genres (Pilih 1 sesuai karakter produk):**
   - `quiet` - utilitarian tenang, dokumentasi, fokus baca (Linear, Notion, Stripe Docs).
   - `character` - editorial kuat, tipografi berkarakter, ritme asimetris.
   - `atmosphere` - imersif, pencahayaan/kedalaman halus untuk landing atau pengalaman visual.
   - `data` - kepadatan informasi terukur, tabular numbers, kontrol analitik (Grafana, Jamovi, terminal finansial).
   - `loud` - berani, kontras tinggi untuk kampanye/produk kreatif (hindari untuk dashboard kerja harian).
2. **3 Taste Dials (`1-10`):**
   - `DESIGN_VARIANCE`: tingkat keberanian komposisi layout (`1` = grid konservatif, `10` = editorial asimetris).
   - `MOTION_INTENSITY`: intensitas transisi fisika (`1` = fungsional minimal, `10` = koreografi kaya; selalu hormati `prefers-reduced-motion`).
   - `VISUAL_DENSITY`: kepadatan elemen per layar (`1` = lega untuk landing, `8-9` = padat terstruktur untuk power-user tool).
3. **Aturan Mutlak Anti-Slop (Langsung Ditolak Saat Audit):**
   - Dilarang palet default ungu/indigo AI generik atau gradien neon tanpa dasar `DESIGN.md` (wajib token OKLCH dengan kontras WCAG AA `>= 4.5:1`).
   - Dilarang raw `Inter` polos tanpa pasangan tipografi sadar atau `tabular-nums` pada angka/tabel.
   - Dilarang `div` yang bisa diklik sebagai pengganti `<button>`/`<a>`, atau tanpa `<main>`/`aria-live`.
   - Dilarang mengirim layar yang hanya berfungsi di happy path: **wajib** memiliki `loading`, `empty` (copy manusia + tombol aksi nyata), `error`/offline (pesan diagnostik + Retry), dan **Undo** yang benar-benar memulihkan state.
   - Dilarang memuat `taste-frontend` dan `impeccable-product` bersamaan pada layar yang sama; pilih tepat satu lalu lanjutkan `motion-craft` -> `browser-verify-cli`.

---

## 7. Pemetaan Antigravity (`agy`), MCPs & Batas Runtime

Referensi upstream berada di [`pstack/docs/harness/antigravity.md`](../pstack/docs/harness/antigravity.md).

### 7.1 Pemetaan Tool & Model Tier
- `Task` -> `invoke_subagent` (`Model` **hanya menerima** `inherit`, `flash_lite`, `flash`, `pro`; dilarang menaruh slug raw vendor di `config/pstack-models.md`).
- `AskQuestion` -> `ask_question`; Todolist -> `update_steps`; `/loop` -> `schedule`.
- Slug raw `agy models` resmi yang dipakai pada OpenBot GUI dan `adapters/agy-openbot/bots.json`:
  - `gemini-4-neon-xhigh` -> `Gemini Neon (XHigh)` (`@orchestrator`)
  - `gemini-pro-orchestrator` -> `Orchestrator (Carbon)` (`@swe`, `@harness`, `@ds`)
  - `gemini-pro-orchestrator-neon` -> `Orchestrator (Neon)` (opsional heavy alt untuk Layer 2)

### 7.2 Batas Memori & MCP (`<= 25` Tools Aktif)
- **`second-brain` MCP (`9` tools):** Hanya untuk memori strategis pra-kode, keputusan arsitektur lintas-proyek, dan konteks bisnis.
- **`graphify` MCP (`12` tools):** Untuk peta dependensi struktural dan blast-radius (`get_pr_impact`, `affected`, `query_graph`).
- **Codebase sebagai Technical SSoT:** `docs/FEATURE_MAP.md`, `DESIGN.md`, types, lints, dan tests adalah satu-satunya kebenaran teknis.
- **Total aktif: `21` tools (`~15.7 KB` schema)**, jauh di bawah ambang batas degradasi tool selection (`25` tools).
- **Plugin Terisolasi:** `vercel-plugin` dan `data-agent-kit-plugin` tinggal di `~/.gemini/config/plugins-disabled/`; aktifkan hanya secara lokal per-proyek bila benar-benar mengerjakan Vercel/GCP.

### 7.3 Fitur Cursor-Only yang Di-Skip Jujur di `agy`
- Cursor Automations, Cursor Bugbot runner (komentar PR Bugbot tetap dapat ditriase via `gh`), Cursor cloud dashboard, dan built-in Cursor PR tool (diganti `gh pr create`).
- Jika prosedur menyentuh fitur tersebut, agent mencatat `Skipped in Antigravity: <step>. <reason>.` dan melanjutkan eksekusi tanpa berhenti.

---

## 8. Protokol Operasional OpenBot 4-Bot, `agent-roles.json` & Hardware Guard `90%`

### 8.1 Batas GUI vs CLI di OpenBot
- **OpenBot Desktop GUI (manual via UI, jangan edit SQLite `openbot.db` langsung):**
  - Membuat/mengubah `4` bot (`@orchestrator`, `@swe`, `@harness`, `@ds`), menetapkan slug model (`gemini-4-neon-xhigh` untuk L1; `gemini-pro-orchestrator` untuk L2), dan menempelkan isi `core/prompts/{orchestrator,swe,harness,ds}.md` (semuanya valid YAML `<= 2000` karakter).
- **CLI (`bash scripts/install.sh --isolate-host-plugins`):**
  - Men-symlink `GLOBAL_AGENTS.md`, `PRINCIPLES.md`, `comment-sicko.md`, `pstack-models.md`, `skills.json`, dan `33` skill ke Host, OpenBot Sandbox, dan seluruh `OpenBot/Agents/agent-*/.agents/skills/`.

### 8.2 Scoping Ketat Per-Bot (`agent-roles.json`, Utang Soft-Enforcement Ditunda)
Saat ini `agent-roles.json` **sengaja ditunda** sehingga keempat bot OpenBot berjalan dengan `profile=all` (`33` manifest + `3` built-in OpenBot = `36` skill, profil per-role belum ter-enforce di GUI).
Trigger penyelesaian: aktifkan file di bawah pada insiden salah-panggil skill lintas cabang / tekanan konteks pertama (catat `[SKILL_SCOPE_DRIFT]` di `handoff/GARDENING_QUEUE.md`) atau saat sentuhan setup GUI OpenBot berikutnya:
```json
{
  "agent-<uuid-orchestrator>": "orchestrator",
  "agent-<uuid-swe>": "swe",
  "agent-<uuid-harness>": "harness",
  "agent-<uuid-ds>": "ds"
}
```
Jalankan ulang `bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh` agar `@orchestrator` hanya melihat `20` skill, `@swe` `15` skill, `@harness` `16` skill, dan `@ds` `15` skill.

### 8.3 Hardware Guard `90%` (`scripts/resource-guard.sh`) & Sandbox Launcher
- Luncurkan OpenBot lewat `bash ~/Projects/github/npcmaul/agent-stack/adapters/agy-openbot/openbot-sandbox` (`systemd-run` dengan `MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768`, plus cek `resource-guard.sh --check-spawn` otomatis saat boot; `@mention` di GUI OpenBot tidak bisa dicegat oleh hook).
- Ambang batas resmi pada workstation `15 GiB` RAM / `16` threads:
  - **`< 80%` RAM (`GREEN`):** Maksimal `2` job disjoint paralel.
  - **`80-89%` RAM (`WARN`):** Tampilkan peringatan dan turunkan ke `1` job.
  - **`>= 90%` RAM atau swap `>= 60%` (`BLOCKED`, exit `3`):** Blokir spawn berat sampai RAM turun.
- Untuk push seamless di dalam sandbox, login 1-repo fine-grained PAT (`Contents` + `Pull requests` RW, **`Workflows` OFF**) ke `HOME=~/Work/openbot-sandbox/home` melalui `gh auth login --with-token` (jangan pernah symlink `~/.config/gh` atau `~/.ssh` host ke dalam sandbox).

---

## 9. Roadmap Graduasi ke Hermes Agent `v1.0.2+` (Pasca-`2027-01-09`)

`agent-stack` v3.1.1 sudah menyiapkan adaptor siap pakai di [`adapters/hermes/`](../adapters/hermes/) (`4` profil YAML, Docker `6144 MB` / `4` CPU, `cp -a` non-symlink skills, `dashboard.sessions: gateway`, `prompt_caching.cache_ttl: auto`), namun **dilarang digunakan untuk kerja harian sebelum seluruh `6` gate lulus**:

1. **Verdict Permanensi & Privasi OAuth Pasca-`2027-01-09`:** Google AI Ultra Hermes OAuth saat ini berstatus `PILOT` dengan **Unpaid Services terms** (dilarang keras mengirim repo privat/klien). Pastikan permanensi, kuota, dan syarat privasinya jelas.
2. **Upgrade Binary Hermes Lokal:** Naikkan `/usr/local/bin` / `~/.local/bin/hermes` dari `v0.23.6` ke `v1.0.2+` (Olympus) dan verifikasi `dashboard.sessions: gateway` tanpa RAM Electron GUI.
3. **Audit `/context` Empiris (`<= 15k` Turn-1 Tokens):** Jalankan `bash adapters/hermes/install.sh --dry-run` lalu uji profil provisioning `cp -a` dengan cache hit aktif.
4. **Hardened `6 GiB` Docker + Host MCP Interop:** Pastikan container `nousresearch/hermes-sandbox:desktop` lolos `hermes-skills-safe` dan dapat mengakses `second-brain` & `graphify` tanpa mount kredensial.
5. **Bukti E2E 12-Invariant:** Jalankan suite benchmark lokal secara native di Hermes untuk menguji `verify-hygiene.sh`, `resource-guard.sh`, dan alur handoff/review (atau Opsi 3 machine-generated evidence bila sudah diaktifkan).
6. **Net Subtraction Switchover:** Baru setelah 5 gate di atas hijau, jalankan `bash adapters/hermes/install.sh --force-graduate`, bekukan `adapters/agy-openbot/`, dan arsipkan repo legacy `hermes-stack` sehingga stack aktif tetap tepat **`1`**.

**Garis Merah Kepatuhan:** Dilarang mengekstrak token OAuth `agy` untuk di-proxy ke Hermes, dilarang membungkus `agy` di dalam Hermes, dan dilarang menjalankan consumer OAuth pada `hermes cron` tanpa pengawasan.

---

## 10. Audit Jujur Celah Residu & Blindspot v3.1.1 (Tanpa Gula-Gula)

Meskipun skor smoke benchmark `100/100` dan hygiene gate `6/6 PASS`, tetap ada **`8` celah residu nyata** yang wajib disadari (termasuk trade-off yang sengaja diterima di mode `Alternatif` sebelum naik ke `Opsi 3`; lihat jalur & trigger kanonik di [WORKFLOW_STANDARD.md](WORKFLOW_STANDARD.md#3-enforcement-reality-accepted-trade-offs--evolution-path-alternatif---opsi-3)):

| # | Celah Residu Nyata | Penyebab Struktural | Mitigasi Operasional |
|---|---|---|---|
| 1 | **Handoff & Review Belum Divalidasi Mesin (`NON-ENFORCED`)** | `branch-handoff.schema.json` dan `review.schema.json` adalah checklist panduan LLM, bukan gate otomatis; L2 juga berbagi UID workspace dengan `@orchestrator`, dan `init-workspace.sh` belum men-scaffold CI workflow ke repo target. | Andalkan gerbang keras yang nyata (cgroup `9G`/`11G`/`TasksMax=768`, `pre-commit`/`pre-push` -> `verify-hygiene.sh`) + **Touchpoint 2 live smoke** (`30-60s` Tier 1, `2-3m` Tier 2, `5-10m` Tier 3). Catat setiap gesekan sebagai `[HANDOFF_FRICTION]` di `handoff/GARDENING_QUEUE.md` untuk memicu graduasi ke **Opsi 3** (lihat [WORKFLOW_STANDARD.md](WORKFLOW_STANDARD.md#3-enforcement-reality-accepted-trade-offs--evolution-path-alternatif---opsi-3)). |
| 2 | **Same-Family & Same-Thread Bias (Gemini vs Gemini)** | L1 dan L2 sama-sama keluarga Gemini, dan di OpenBot 1-thread `@orchestrator` membawa riwayat perancangan Tahap 2 (hanya terisolasi dari log L2, bukan fresh vs perancang). | Jalankan audit bertingkat ([WORKFLOW_STANDARD.md §3.5](WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)): bukti deterministik + Touchpoint 2 (`30-60s`) untuk `<= 200` LoC; ikuti sinyal deterministik `audit_tier` dari `verify-hygiene.sh --base` lalu jalankan **headless `agy -p` (`0` switch GUI)** atau **GUI Thread B** (`~2-3m` happy-path) dengan pointer zero-prosa `FALSIFICATION_BRIEF_TEMPLATE.md` (gate wajib per stack tetap, aditif saja; larang `second-brain`; log semua query `graphify` code-only di `REVIEW.md`) untuk `> 200` LoC / arsitektur / security-adjacent; wajib **cross-vendor CLI read-only** (`~5-10m` + 1 kalimat ketakutan manusia) untuk `One-Way Door`. Catat temuan di `GARDENING_QUEUE.md` sebagai `[AUDIT_FRICTION]`. |
| 3 | **Potensi Drift `core/prompts/*.md` vs `openbot.db` GUI** | `openbot.db` adalah event-sourced SQLite milik GUI dan sengaja tidak dimutasi lewat CLI. | Setiap kali `core/prompts/*.md` atau `bots.json` berubah, salin ulang manual ke OpenBot Desktop GUI. |
| 4 | **Utang Soft-Enforcement `agent-roles.json` (`profile=all`)** | Pemetaan `agent-<uuid>` -> role ada di OpenBot GUI (`openbot.db`) sehingga `agent-roles.json` belum dibuat dan profil per-role di `manifest.json` belum ter-enforce di GUI (`36` skill/bot). | Terima sementara sebagai utang terukur; selesaikan saat trigger pertama menyala: `>= 1` salah-panggil skill lintas cabang / tekanan konteks Turn-1 (catat `[SKILL_SCOPE_DRIFT]` di `handoff/GARDENING_QUEUE.md`) atau pada sentuhan konfigurasi OpenBot GUI berikutnya. |
| 5 | **OpenBot Sandbox Bukan Full OS Namespace (`bwrap`) & Tanpa Hook `@mention`** | AppImage Electron membutuhkan display socket dan tidak menyediakan pre-mention hook; `openbot-sandbox` membatasi RAM/Tasks lewat `systemd-run` (`MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768`). | Jangan menaruh kredensial produksi atau `.env` sensitif di dalam `~/Work/openbot-sandbox/workspaces/`; andalkan repo-scoped PAT (`Workflows` OFF), Git hooks, dan wrapper `resource-guard.sh` pada script test/build. |
| 6 | **Cache Plugin Pada Sesi `agy` Lama** | Memindahkan `vercel-plugin` dan `data-agent-kit-plugin` ke `plugins-disabled/` baru terasa setelah memulai sesi `agy` baru. | Selalu buka sesi `agy` fresh setelah menjalankan `scripts/install.sh --isolate-host-plugins`. |
| 7 | **Ketidakpastian Pasca-`2027-01-09` pada Hermes OAuth** | Hermes lokal masih `v0.23.6` dan syarat OAuth pilot bersifat `UNKNOWN` setelah `2027-01-09`. | Tetap produksi harian di `adapters/agy-openbot/`; biarkan `adapters/hermes/` terisolasi di balik safety gate. |
| 8 | **Jebakan *Meta-Work* Harness** | Sangat menggoda untuk terus menambah skill, dokumentasi, atau tuning workflow alih-alih membangun produk yang menghasilkan nilai nyata. | Setelah `smoke-test-benchmark.sh` = `100/100`, bekukan modifikasi `agent-stack` kecuali ada kegagalan nyata (`[HANDOFF_FRICTION]` / `Count >= 2` dari `mine-transcripts.py`) atau sebelum `One-Way Door` pertama. |

### 10.1 Ringkasan Audit Theory of Constraints (ToC): Hard vs Soft, Biaya Hibrida & Bottleneck Utama

Pemetaan kanonik lengkap ada di [WORKFLOW_STANDARD.md §3.6](WORKFLOW_STANDARD.md#36-end-to-end-theory-of-constraints-toc-performance-audit). Ringkasan operasional harian:

- **Batas Hard vs Soft Control:** Yang benar-benar ditegakkan mesin hari ini hanya cgroup `9G`/`11G`/`TasksMax=768`, `resource-guard.sh` saat boot (`>= 90%` RAM / `>= 60%` swap), Git `pre-commit` (`--staged-only`) & `pre-push` -> `verify-hygiene.sh` (`6` cek + telemetri deterministik `audit_tier` / `net_logic_loc` / `risk_paths` pada `--base`). Sementara itu, kepatuhan `DESIGN.md`, `branch-handoff.schema.json`/`review.schema.json`, `agent-roles.json` (`profile=all`), sinkronisasi pasca-Mode A, dan `4` tag friksi manual di `GARDENING_QUEUE.md` masih bergantung pada disiplin LLM/manusia (suplemenkan dengan `mine-transcripts.py`).
- **Biaya Nyata Skenario Hibrida (`Wave 1 Tier 2 kena 1x NEEDS_FIX -> Merge Pola A -> Wave 2 Tier 1`):** Total wall-clock **`~32-51` menit** (Wave 1 `~22-35m` memblokir Wave 2 di bawah Pola A + Wave 2 `~10-16m`), **`~7-9` menit waktu aktif manusia di `6` titik interaksi**, **`4` perpindahan thread GUI** bila memakai Thread B (`0` switch bila memakai jalur cepat headless `agy -p`), puncak RAM Wave 2 `@swe` **`~8-11 GiB` (`55-73%`)**, dan risiko konteks menumpuk di Thread A lintas-wave.
- **Single Biggest Bottleneck & Intervensi Ramping:** Bottleneck #1 adalah **celah kurir-manusia + self-reporting di Tahap 5-6** (biaya `2-6` perpindahan thread GUI mendorong silent Tier downgrade, sementara tag friksi manual memicu *trigger blindness*). Solusi teramping tanpa script/birokrasi baru: (1) telemetri `audit_tier` deterministik langsung di `verify-hygiene.sh --base`, (2) jalur cepat headless `agy -p` (`0` GUI switch) sebagai opsi resmi Tier 2, dan (3) aturan ringan `1` baris update `docs/FEATURE_MAP.md` pasca-Mode A hanya jika kontrak/boundary berubah.

---

## 11. QnA Skenario Anti-Kritik (20 Kasus Nyata & Edge Cases)

### Q1: "Untuk bug fix 15 menit, apakah saya harus lewat `@orchestrator`, `product-discovery`, dan `intent-grill`?"
**A:** **Tidak.**
Untuk bug fix lokal `< 30` menit atau refactor kecil (Mode A Direct `agy`), langsung eksekusi, repro dulu, perbaiki, buktikan di artifact nyata, dan loloskan `verify-hygiene.sh`; cukup tambahkan `1` baris catatan di `docs/FEATURE_MAP.md` jika fix mengubah boundary/kontrak/gotcha berulang.
Discovery, `BRIEF.md`, dan `intent-grill` hanya untuk produk baru, fitur besar, atau perubahan lintas-cabang.

### Q2: "Kenapa Layer 2 (`@swe`/`@harness`/`@ds`) memakai `gemini-pro-orchestrator` (`Orchestrator (Carbon)`) sementara Layer 1 memakai `gemini-4-neon-xhigh`?"
**A:** `gemini-4-neon-xhigh` adalah model reasoning terdalam dengan thinking budget maksimal, ideal untuk discovery, strategi, arsitektur, dan audit adversarial `@orchestrator`.
`gemini-pro-orchestrator` (`Orchestrator (Carbon)`) dioptimalkan untuk eksekusi tool multi-langkah yang cepat dan stabil di cabang builder, sementara `gemini-pro-orchestrator-neon` tersedia sebagai opsi naik kelas sementara jika sebuah slice sangat rumit.

### Q3: "Kalau L1 dan L2 sama-sama Gemini, apakah audit `@orchestrator` masih berguna?"
**A:** Berguna sebagai **L2-Isolated Verification-First Review** karena terpisah dari riwayat trial-and-error builder L2 dan memprioritaskan bukti eksekusi deterministik (`verify-hygiene.sh`, `graphify`, `agent-browser`, `Promptfoo`, `test_leakage_guard.py`).
Namun secara jujur, pada OpenBot 1-thread ia masih membawa bias perancang Tahap 2 dan keluarga model yang sama; karena itu slice `> 200` LoC / arsitektur / security-adjacent (ditandai otomatis oleh `verify-hygiene.sh --base`) wajib naik ke **headless `agy -p` (`0` switch GUI)** atau **GUI Thread B** memakai `FALSIFICATION_BRIEF_TEMPLATE.md`, dan `One-Way Door` wajib memakai **cross-vendor CLI read-only** (`agy --model claude-opus-5-5-high` atau `claude-sonnet-5-5-high`).

### Q4: "Kenapa tidak memakai nested sub-orchestrator (Layer 2 selalu spawn 3 Layer 3 workers) biar terlihat rapi?"
**A:** Karena benchmark lokal membuktikan itu boros murni tanpa kenaikan kualitas: pass rate sama-sama `12/12`, tetapi nested membakar **`3.82x` token** (`2.69M` vs `704k`), **`4.17x` turns**, dan **`68.4%` lebih lambat**.
Default `1-hop` langsung di Layer 2 adalah arsitektur dengan ROI tertinggi.

### Q5: "Kapan cabang Layer 2 boleh men-spawn subagent sendiri?"
**A:** Hanya jika memenuhi **dua syarat sekaligus**: (1) pekerjaan memang butuh pemecahan (`> 400` LoC frontend/backend terpisah, breadth-first sweep read-only, atau matriks eval/hipotesis paralel) **dan** (2) `scripts/resource-guard.sh` melaporkan RAM `< 80%`.
Jumlahnya dibatasi maksimal `2` subagent disjoint.

### Q6: "Kenapa cuma 33 skill yang aktif padahal `pstack/` punya 60 skill?"
**A:** Karena 44 skill `pstack` sisanya adalah `24` file prinsip individual (sudah digabung bersih ke `core/rules/PRINCIPLES.md`) serta skill Cursor-only atau ber-ROI rendah (`ketchup-video`, `make-bot-ui`, `bro`, dll.).
`pstack/` tetap disimpan utuh `60` skill tanpa diedit agar sinkronisasi upstream tetap 1 perintah `rsync`, sementara `manifest.json` hanya mengaktifkan `16` skill terbaiknya bersama `17` skill domain v3.1.

### Q7: "Kenapa `@swe` dilarang memuat `taste-frontend` dan `impeccable-product` secara bersamaan?"
**A:** Keduanya punya prioritas visual yang berbeda: `taste-frontend` mengejar daya tarik editorial/konversi untuk landing page dan storefront, sedangkan `impeccable-product` mengejar kejelasan state, kepadatan informasi, dan reversibilitas untuk aplikasi kompleks/dashboard.
Memuat keduanya sekaligus menciptakan instruksi tarik-menarik dan menambah token tanpa meningkatkan mutu.

### Q8: "Kenapa `browser-verify-cli` melarang keras `playwright-mcp`?"
**A:** `playwright-mcp` menyuntikkan `13.7k-17k` token tool schema dan membuang dump DOM `~15k` token per interaksi sehingga cepat menghabiskan context window.
`agent-browser` CLI memakai compact `@ref` accessibility snapshots (`~200-400` token per halaman, `82-93%` lebih hemat) dan hanya mengambil `1` screenshot final setelah semua cek lolos.

### Q9: "Kenapa batas RAM dilonggarkan sampai `90%` padahal sebelumnya ketat di `5-6 GiB`?"
**A:** Sesuai keputusan eksplisit untuk memaksimalkan workstation `15 GiB` demi kualitas outcome selama ada peringatan jelas.
`scripts/resource-guard.sh` memberi zona hijau (`< 80%`: `2` job paralel), zona peringatan (`80-89%`: warn + turunkan ke `1` job), dan rem keras (`>= 90%`: blokir spawn berat) agar Omarchy/Hyprland tetap aman tanpa mencekik produktivitas.

### Q10: "Apa yang terjadi kalau agent berputar-putar pada bug atau gate yang sama?"
**A:** Berlaku aturan dua tahap: gagal `2x` dengan premis sama -> wajib `attack-the-premise` (bongkar asumsi dasar); gagal `3x` berturut-turut di gate sama -> **Circuit Breaker (`MAX_RETRIES=3`)** menghentikan eksekusi dan mengeskalasi raw error ke `@orchestrator`/manusia.

### Q11: "Bagaimana kalau agent diam-diam menyisipkan `@pytest.mark.skip`, `it.skip`, `assert True`, `# type: ignore`, atau `# noqa`?"
**A:** `scripts/verify-hygiene.sh` dan Git `pre-commit` / `pre-push` hooks yang dipasang oleh `scripts/init-workspace.sh` secara deterministik memindai seluruh diff kode dan langsung memblokir commit maupun push (exit `2`) dengan pesan `Actionable fix:`.

### Q12: "Bagaimana mencegah agent mencuri data test-set ke dalam preprocessing di cabang `@ds`?"
**A:** Dua lapis deterministik: (1) skill `ds-repro-guard` mewajibkan split ber-seed sebelum fit imputer/scaler/encoder, dan (2) `tests/test_leakage_guard.py` (di-scaffold otomatis pada `--stack python-ds|hybrid`) menjalankan **counterfactual test-row mutation test** yang mengubah baris test secara ekstrem dan memverifikasi parameter hasil fit train tetap bit-identical.

### Q13: "Apa gunanya `fact_fingerprints_sha256` di `branch-handoff.schema.json`?"
**A:** Pada alur multi-agent, agent sering mengulang seluruh latar belakang cerita (*echoing*) atau menimpa fakta lama dengan keyakinan semu.
Fingerprint SHA-256 memastikan setiap fakta lintas-lapisan terdeduplikasi, dapat dilacak asalnya, dan mencegah *echo chamber* memori.

### Q14: "Kapan saya harus memakai `One-Way Door` dan menahan merge manual?"
**A:** Setiap kali perubahan sulit/mahal dibatalkan atau tidak dapat dibuktikan penuh secara programatik: migrasi skema database destruktif, alur pembayaran, autentikasi/keamanan produksi, publikasi ke user berbayar, atau perubahan sistem host.
Ubah `Execution Mode` di `handoff/BRIEF.md` menjadi `Team / Paid Production Mode` agar PR eksternal dan review manual boundary files wajib berjalan.

### Q15: "Bagaimana cara tahu apakah editan pada sebuah `SKILL.md` benar-benar menaikkan kualitas dan bukan plasebo?"
**A:** Gunakan protokol Anti-Bias Eval: jalankan `bash scripts/eval-sandbox.sh` untuk membuat repositori netral `/tmp/work-task-XXXXXX` (bebas kata `eval`/`test`/`grade` agar tidak memicu *eval awareness*), jalankan tugas nyata sebelum dan sesudah edit skill, lalu nilai outputnya terhadap rubrik deterministik.

### Q16: "Bagaimana cara update upstream `backnotprop/pstack` tanpa konflik?"
**A:** Karena `pstack/` tidak pernah diedit lokal (`0` diff), update cukup `4` langkah:
1. Clone `backnotprop/pstack` ke `/tmp/backnotprop-pstack`.
2. Jalankan `rsync -a --delete --exclude .git /tmp/backnotprop-pstack/ ~/Projects/github/npcmaul/agent-stack/pstack/`.
3. Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh`.
4. Jalankan `bash ~/Projects/github/npcmaul/agent-stack/scripts/smoke-test-benchmark.sh` (wajib tetap `100/100`).

### Q17: "Bagaimana cara memanfaatkan `scripts/mine-transcripts.py` tanpa membocorkan secret?"
**A:** Jalankan `python3 ~/Projects/github/npcmaul/agent-stack/scripts/mine-transcripts.py --limit 20` (read-only).
Script otomatis menyensor pola token (`AKIA...`, `ghp_...`, `sk-...`, `Bearer ...`, private key header) dan merangkum kegagalan gate, non-zero exit, serta koreksi user agar dapat dimasukkan ke `handoff/GARDENING_QUEUE.md`.

### Q18: "Bagaimana kalau saya butuh kembali memakai `vercel-plugin` atau `data-agent-kit-plugin` di satu proyek tertentu?"
**A:** Jangan kembalikan ke global `~/.gemini/config/plugins/` agar sesi lain tidak kembali membayar pajak `22.7k` Turn-1 token.
Cukup tautkan secara opt-in hanya di proyek yang membutuhkannya (misal di direktori `.agents/` lokal proyek) atau aktifkan sementara lalu isolasi lagi dengan `bash scripts/install.sh --isolate-host-plugins`.

### Q19: "Kenapa repo `hermes-stack` yang lama tidak langsung dihapus hari ini?"
**A:** Karena migrasi Hermes belum lulus `6` gate pasca-`2027-01-09` dan Hermes lokal masih `v0.23.6`.
Selama masa tunggu, `hermes-stack` dibiarkan beku sebagai referensi historis, seluruh konfigurasi baru sudah menyatu di `agent-stack/adapters/hermes/`, dan `hermes-stack` akan diarsipkan tepat pada Gate 6 graduasi.

### Q20: "Apa 4 red flag terbesar yang menandakan saya sedang menyalahgunakan `agent-stack` v3.1.1?"
**A:**
1. Menulis kode produk baru berhari-hari tanpa melewati `product-discovery` (5-Part Filter) dan `DESIGN.md`.
2. Mengabaikan bukti runtime nyata (`agent-browser`, `Promptfoo`, `2x` SHA-256) lalu meloloskan slice hanya karena diff terlihat rapi.
3. Membiarkan cabang Layer 2 men-spawn subagent berlapis-lapis untuk tugas `< 400` LoC atau saat RAM di atas `80%`.
4. Terus menghabiskan waktu berjam-jam memoles prompt/skill/guidebook alih-alih membangun dan menguji produk nyata di tangan pengguna.
