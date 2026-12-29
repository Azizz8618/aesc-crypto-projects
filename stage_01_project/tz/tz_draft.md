# Technical Assignment (ТЗ) Draft
## Stage 1 "Project" — aesc-crypto-projects
**Date:** Mon Dec 28 2026  
**Standard:** ГОСТ 19.201-78 (implied structure for defense industry software)  
**Based on:** Repository materials analysis (plan-overview.md, stages.md, STATUS.md, materials.md)

---

## Introduction (Заглавие и введение)

### 1.1 Purpose of the Technical Assignment

This Technical Assignment (hereinafter — ТЗ) defines the composition, functional requirements, architecture, and boundaries of the block cipher encryption subsystem for OS ДИСПАК tasks and user tasks on БЭСМ-6 architecture. The subsystem ensures data protection on external carriers from unauthorized access during task exchange and user file operations.

**Reference basis:**
- Plan of block cipher implementation in OS tasks and user tasks (poяснительная записка «СУНЦ.УЭВС.00.00.01 ПЗ», редакция от 12.11.26) — первоисточник всех материалов репозитория aesc-crypto-projects
- ГОСТ 19.102 — stadii razvitiya: project, development, debugging, implementation, testing, operation — basis for etapy vnedreniya
- ГОСТ 19.201 — Tekhicheskoye zadanie — result etapа 1 «Project» (docs/materials.md, §1, table: "ГОСТ 19.201 | Tekhicheskoye zadanie — result etapа 1 «Project»")
- STATUS.md — svodnaya tablicha statusa rabot po planu vnedreniya ( etap 1 «Project»: 10 trudovykh dney, status «ne begun», result: "resheniye o sostave podsystemy")
- docs/stages.md — etap 1 «Project»: "utochnyaetsya trebovaniya, vyborneny tochniye integriatsii, ispolneny Eskizy modulov. Result — resheniye o sostave podsystemy, oformlyaemoye v Tekhicheskoye zadanie по ГОСТ 19.201"
- docs/plan-overview.md —nameneniye, trebovaniya, arkhitektura, algoritmy (sections 2–5)

### 1.2 System Identifier

- **System name:** Блочное шифрование в задачах ОС и пользователя (Block cipher in OS and user tasks)
- **Software:** OS ДИСПАК + эмулятор задачи dispak + Монитор-80 на tome 2348
- **Hardware platform:** БЭСМ-6 (BESM-6)
- **Personal library:** 02570 tomа 2348
- **System volume under protection:** 2053 (sobstvennyy tom soverezha)

### 1.3 References within this Document

| Reference | Source Document | Content |
|---|---|---|
| [plan-overview.md] | docs/plan-overview.md | Nameneniye, trebovaniya, arkhitektura, algoritmy (sections 1–7) |
| [stages.md] | docs/stages.md | Etapy vnedreniya, kontrol' i priyomka, kontrol'nye test-vektory |
| [STATUS.md] | STATUS.md | Svodnaya tablicha, status etapov (etap 1: «ne begun», 10 dney) |
| [materials.md] | docs/materials.md | Spisok normativnykh dokumentov, repozitoriyev, literatury |
| [plan-overview.md §2] | docs/plan-overview.md, §2 | Nameneniye i granitsy rabot |
| [plan-overview.md §3.1] | docs/plan-overview.md, §3.1 | Funktsional'nyye trebovaniya |
| [plan-overview.md §3.2] | docs/plan-overview.md, §3.2 | Trebovaniya k shifru |
| [plan-overview.md §4.1] | docs/plan-overview.md, §4.1 | tochniye integriatsi v OS DISK |
| [plan-overview.md §4.3] | docs/plan-overview.md, §4.3 | Zadacha pol'zovatelya |
| [plan-overview.md §4.6] | docs/plan-overview.md, §4.6 | Zashchita sistemnogo toma 2053 |
| [plan-overview.md §5.1] | docs/plan-overview.md, §5.1 | Blokoviy shifr S48 |
| [STATUS.md checklist] | STATUS.md, lines 44–45 | "Utochnenyye funktsional'nyye trebovaniya (blok, gammamirovanie so schetchikom, imitiwstavka, shifirovanie zon, klyuchevoye khozyaystvo)" |

### 1.4 Terminology and Definitions (Normative references)

Key terms defined per ГОСТ 19.102 and this plan:
- **Шифрование обмена** — protection of data during task exchange via ЭК 070
- **Имитовставка 24 разряда** — checksum for integrity verification
- **Ключевой файл** — storage for cipher keys and round keys
- **База паролей тома 203** — password database for key verification
- **Экстракод 070** — code for task-barragan data exchange
- **Паспорт задачи** — task descriptor containing encryption flag and key number
- **Зона** — contiguous block of words on disk volume
- **Слово** — 48-bit machine word on БЭСМ-6

### 1.5 Document Conventions

- All references to line numbers refer to the repository files as analyzed on Mon Dec 28 2026
- "plan-overview.md §X" refers to section X of docs/plan-overview.md
- "stages.md §X" refers to section X of docs/stages.md
- Checklist items reference STATUS.md line numbers
- Requirements IDs follow the format FR-XX as defined in the refined requirements specification (stage1_refined_reqs.md, under development)

### 1.6 Approval and History

| Date | Version | Author | Changes |
|---|---|---|---|
| 28.12.26 | 0.1 | — | Initial draft based on repository materials analysis |
| 28.12.26 | 0.2 | — | Added references to all source documents |
| 28.12.26 | 0.3 | — | Structured per ГОСТ 19.201 introduction format |

**End of Introduction section.**

