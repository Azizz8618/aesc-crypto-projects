# Stage 2 Sprint 1 Kickoff Plan

## 1. Sprint Overview
- **Sprint**: Stage 2 «Разработка», Sprint 1
- **Duration**: 5 working days (per plan distribution)
- **Start Date**: 30.12.26
- **Goal**: Develop Module S48 skeleton and begin Library Pascal development

## 2. Team Assignment
### 2.1 S48 Module Lead
- **Responsible**: re-bemsh team (autocode expertise)
- **Contact**: Refer to re-bemsh repo contributors
- **Deliverable by Day 5**: S48 module with basic round function, key schedule, substitution boxes

### 2.2 Library Pascal Lead
- **Responsible**: pascal-re team (compiler reconstruction expertise)
- **Contact**: pascal-re repo maintainers
- **Deliverable by Day 5**: Pascal module with GOSTINIT, ENCBLOCK, DECBLOCK, MSGENCIV interfaces

### 2.3 Integration Lead
- **Responsible**: re-dispak team (dispak extension expertise)
- **Contact**: re-dispak repo maintainers
- **Deliverable by Day 5**: --punch-object and --overlay=файл integration with S48 module

## 2.2 Sprint Backlog (Day 1-5)

### Day 1: Environment Setup & S48 Skeleton
- [ ] Set up development environment (BESM6_PATH, dispak paths)
- [ ] Clone/update re-bemsh, besm-crypto, re-dispak repos
- [ ] Create S48 module skeleton (header, round function stub)
- [ ] Set up dispak integration test environment
- **Day 1 Deliverable**: S48 skeleton compiled and loadable in dispak

### Day 2: S48 Round Function Implementation
- [ ] Implement S48 round function (Feistel network, key schedule)
- [ ] Implement key derivation from 12-word master key
- [ ] Implement substitution boxes (based on ДРАКОН scheme)
- [ ] Basic encryption/decryption test vector
- **Day 2 Deliverable**: S48 round function compiles, basic test vector passes

### Day 3: S48 Integration with dispak
- [ ] Implement --punch-object output format (stdarray.out, cosy.out)
- [ ] Integrate S48 module into dispak build pipeline
- [ ] Test S48 module loading in dispak emulator
- [ ] Basic regression test: encrypt/decrypt round passes
- **Day 3 Deliverable**: S48 module integrable with dispak, basic tests pass

### Day 4: Library Pascal Development - Interface
- [ ] Implement GOSTINIT interface (context initialization by key)
- [ ] Implement ENCBLOCK/DECBLOCK block-level operations
- [ ] Implement MSGENCIV array gammaming
- [ ] Implement file encryption interface
- **Day 4 Deliverable**: Library Pascal compiles, basic interface tests pass

### Day 5: Integration & Regression Setup
- [ ] Integrate Library Pascal with S48 module
- [ ] Set up 58-dispak regression test environment
- [ ] Create baseline test results document
- [ ] Schedule bi-weekly Stage 2 sprint reviews
- **Day 5 Deliverable**: Stage 2 Sprint 1 complete, baseline established

## 2. Sprint Success Criteria
### Minimum Viable Sprint (Day 5):
- [ ] S48 module compiles and loads in dispak
- [ ] Library Pascal compiles with GOSTINIT/ENCBLOCK/DECBLOCK interfaces
- [ ] Basic encrypt/decrypt round trip passes
- [ ] 58-dispak regression test environment set up (not necessarily all passing yet)
- [ ] Baseline test results document created

### Extended Viable Sprint (Day 5+):
- [ ] All Day 5 criteria PLUS
- [ ] S48 module passes all 58 dispatch regression test cases
- [ ] Library Pascal passes all interface conformance tests
- [ ] Integration test: full encrypt/decrypt cycle on test volume 2348

## 3. Resources & References
### Stage 1 Deliverables (prerequisites)
- stage_01_project/tz/tz_draft_v1.md: Technical Assignment with all 8 functional requirements
- stage_01_project/requirements/refined_reqs.md: Detailed requirement specifications FR-01..FR-08
- STATUS.md: Updated stage statuses, critical path identified

### Key Repository References
- **S48 methodology**: besm-crypto (ГОСТ 28147-89, S48 cipher description)
- **dispak integration**: re-dispak (--punch-object, --overlay=файл)
- **Pascal interfaces**: pascal-re (GOSTINIT, ENCBLOCK, DECBLOCK)
- **Module sketches**: stage_01_project/tz/tz_draft_v1.md §5 (Module S48, key management, dispak extension)

### Test Environment
- dispak emulator (current build)
- test volumes: 2348, 203
- regression test suite: 58 test cases (from plan-overview.md)
- emulators: dispak, simh (for baseline verification)

## 3. Communication Plan
### Daily Standups (15 min)
- Progress update (what was done, what's blocking)
- Goal for next day
- Issues raised

### Bi-Weekly Sprint Review
- Comprehensive progress assessment
- Regression test results
- Decision on Sprint 2 scope
- Stakeholder demo (if applicable)

### Issue Tracking
- All issues tracked in repository issue tracker
- Label: "stage2-sprint1" for Sprint 1 issues
- Priority: P0 (blocking), P1 (important), P2 (nice-to-have)

## 4. Risks & Mitigations
### Risk 1: S48 module integration delays
- **Mitigation**: Day 1-2 environment setup buffer; re-bemsh team on-call

### Risk 2: Library Pascal interface mismatches
- **Mitigation**: Day 1-2 interface specification review; pascal-re lead review

### Risk 3: Regression test environment issues
- **Mitigation**: Day 1 environment setup; simh baseline before dispak tests

### Risk 4: Scope creep
- **Mitigation**: Adhere to Sprint 1 backlog; deferred items move to Sprint 2

## 4. Exit Criteria
Sprint 1 is complete when:
- [ ] S48 module compiles and loads in dispak
- [ ] Library Pascal compiles with required interfaces
- [ ] Basic encrypt/decrypt round trip passes
- [ ] 58-dispak regression environment set up
- [ ] Baseline test results documented

