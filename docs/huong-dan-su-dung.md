---
layout: default
title: "Hướng dẫn sử dụng"
description: "Hướng dẫn tiếng Việt: cài đặt và sử dụng BMAD Planning & Orchestrator cùng hai plugin đi kèm bmad-cq-gate và pixi-env."
keywords: "BMAD, hướng dẫn sử dụng, Claude Code plugin, lập kế hoạch, bàn giao story"
---

# Hướng dẫn sử dụng

Marketplace `bmad-method-harness` gồm ba plugin:

| Plugin | Dùng khi | Việc chính |
|--------|----------|------------|
| `bmad-planning-orchestrator` | Lập kế hoạch | Từ ý tưởng đến story `ready-for-dev` và file bàn giao. **Không viết code.** |
| `bmad-cq-gate` *(tùy chọn)* | Lúc code | Buộc chốt các câu hỏi còn mở trước khi sửa code |
| `pixi-env` *(tùy chọn)* | Lúc code | Giữ mọi runtime và công cụ trong [pixi](https://pixi.sh) |

---

## 1. Cài đặt

**Yêu cầu:** Claude Code và `bash` (trên Windows dùng Git Bash). `bmad-parallel-plan` cần thêm Python 3.

Chạy trong Claude Code:

```text
/plugin marketplace add odoowallet/claude-code-bmad-skills
/plugin install bmad-planning-orchestrator@bmad-method-harness
/reload-plugins
```

Hai plugin đi kèm, chỉ cài nếu cần:

```text
/plugin install bmad-cq-gate@bmad-method-harness
/plugin install pixi-env@bmad-method-harness
/reload-plugins
```

Chạy thử từ mã nguồn mà không cài (đứng ở thư mục gốc của repo):

```bash
claude --plugin-dir ./bmad-planning-orchestrator
```

Khi bật plugin, bạn có thể đặt ba tùy chọn:

| Tùy chọn | Mặc định | Ý nghĩa |
|----------|----------|---------|
| `outputFolder` | `bmad-output` | Thư mục chứa tài liệu kế hoạch |
| `defaultTrack` | để trống | `quick-flow`, `bmad-method` hoặc `enterprise` |
| `maxParallel` | `3` | Số story tối đa trong một đợt chạy song song |

---

## 2. Cách ra lệnh

Có hai cách:

- **Nói tự nhiên**, ví dụ "Khởi tạo BMAD cho dự án này" hoặc "Bước tiếp theo là gì?". Claude tự chọn skill.
- **Gọi đích danh** khi Claude không tự chọn đúng: `/bmad-planning-orchestrator:<tên-skill>`.

Cụm từ kích hoạt trong các skill chủ yếu là tiếng Anh (`bmad-devops` và `bmad-cq` có thêm một số cụm tiếng Việt). Nếu câu tiếng Việt không kích hoạt đúng skill, hãy gọi đích danh.

> **Chỉ cần nhớ một lệnh:** `/bmad-planning-orchestrator:bmad-help`.
> Lệnh này đọc trạng thái dự án và đề xuất **một** bước tiếp theo.

---

## 3. Bắt đầu một dự án

```text
/bmad-planning-orchestrator:bmad-init
```

Claude hỏi sơ bộ về quy mô, số nhóm làm việc và yêu cầu tuân thủ, sau đó đề xuất một **track**. Bạn là người xác nhận.

| Track | Quy mô tham khảo | Tài liệu cần có |
|-------|------------------|-----------------|
| **Quick Flow** | 1–15 story | tech-spec |
| **BMad Method** | 10–50+ story | PRD + kiến trúc (UX nếu có giao diện) |
| **Enterprise** | 30+ story | PRD + kiến trúc + bảo mật + kế hoạch DevOps |

Kết quả:

```text
bmad-output/
├── config.yaml          # tên dự án, track, đường dẫn, ngôn ngữ
├── project-context.md   # bối cảnh dự án, mọi skill sau đều đọc
├── decision-log.md      # nhật ký quyết định
├── cq-log.md            # câu hỏi cần làm rõ (CQ)
└── stories/             # nơi chứa story
```

**Nên làm ngay:**

1. Điền `project-context.md`: mục tiêu, người dùng chính, ràng buộc, những việc **không** làm. File này càng rõ thì các bước sau càng ít phải đoán.
2. Muốn nhận tài liệu tiếng Việt, sửa `config.yaml`:

   ```yaml
   languages:
     communication: "Vietnamese"
     document_output: "Vietnamese"
   ```

> **Lưu ý:** chạy lại script khởi tạo của `bmad-init` **giữ nguyên** `config.yaml`, chỉ cập nhật tên dự án và track. `project-context.md`, `decision-log.md` và `cq-log.md` đã có nội dung cũng được giữ nguyên. Nếu thư mục đích có file không do BMAD tạo, script dừng lại và không ghi gì.

Với **dự án đã có code hoặc tài liệu**, làm theo mục dưới đây.

### Áp dụng vào dự án có sẵn

Nguyên tắc: **phần mới làm theo BMAD**. Phần đã có (code và cách tổ chức spec, plan, task) **giữ nguyên**, việc làm tiếp trên phần đó cũng ghi theo cách cũ.

| Công việc | Cách tổ chức |
|-----------|--------------|
| Tính năng, module mới | BMAD, ghi trong thư mục kết quả (mặc định `bmad-output/`) |
| Sửa lỗi hoặc mở rộng phần cũ | Spec, plan, task theo mẫu cũ, đặt đúng chỗ cũ |
| Tính năng mới có nối vào phần cũ | Lập kế hoạch bằng BMAD; thay đổi ở phía cũ theo quy ước cũ và ghi vào Legacy Touchpoints |

**Các bước:**

1. Commit trước, để còn khôi phục được.
2. Chạy `bmad-document-project`. Skill này chỉ đọc code, ghi lại hiện trạng và quy ước của spec, plan, task (mục *Existing Artifact Conventions*), rồi **đề xuất** các vùng. Hãy kiểm tra lại phần này vì các bước sau dựa vào nó.
3. Chạy `bmad-init` với thư mục kết quả **không trùng** thư mục tài liệu cũ.
4. Xác nhận các vùng. Chúng được ghi vào `config.yaml` (sửa đường dẫn cho đúng dự án):

   ```yaml
   brownfield:
     enabled: true
     legacy_code: ["src/**"]
     legacy_docs: ["specs/**", "plans/**", "tasks/**"]
     new_code: ["src/modules/billing-v2/**"]   # vùng mới, được ưu tiên hơn vùng cũ
   ```

   Mỗi đường dẫn là một file hoặc thư mục, có thể kết thúc bằng `/**`.
5. Điền mục *Existing Project Constraints* trong `project-context.md`.
6. Nên thêm dòng sau vào `CLAUDE.md` của dự án, để quy tắc vẫn được nạp khi bạn không chạy skill BMAD, kể cả lúc code:

   ```text
   Trước khi lập kế hoạch hoặc sửa code, đọc và tuân theo mục
   "Existing Project Constraints" trong bmad-output/project-context.md.
   ```

**Sửa file thuộc vùng cũ từ một story:** ghi một CQ nêu đúng từng đường dẫn, tự bạn chốt (chốt tạm cũng được), rồi liệt kê file đó trong cả *Owned File/Module Scope* lẫn *Legacy Touchpoints*:

```markdown
## Legacy Touchpoints

- `src/app/router.ts` — CQ-004 — đăng ký route mới
```

Kiểm tra (thường do skill tự chạy; `bmad-readiness-check` báo **FAIL** nếu có vi phạm):

```bash
sh "${CLAUDE_PLUGIN_ROOT}/scripts/brownfield-check.sh" bmad-output
```

**Giới hạn:**

- Script chỉ đọc phạm vi file mà story khai báo. Đường dẫn không thuộc vùng nào sẽ **không** bị báo.
- Các quy tắc còn lại (không di chuyển, không đổi tên, viết theo mẫu cũ) là chỉ dẫn cho Claude, không phải cơ chế chặn. Không có gì ngăn công cụ dev sửa file lúc code. Hãy xem `git status` và `git diff` sau mỗi bước.
- Task ghi theo kiểu cũ không được `bmad-sprint-planning`, `bmad-parallel-plan` và `bmad-handoff` theo dõi.
- Nếu `config.yaml` được tạo bằng phiên bản cũ của plugin, hãy tự thêm khối `brownfield:`.

---

## 4. Quy trình theo từng track

### Quick Flow: tính năng nhỏ

```text
bmad-init → bmad-tech-spec → bmad-epics-and-stories → bmad-sprint-planning → bmad-handoff
```

### BMad Method: sản phẩm hoặc tính năng lớn

```text
bmad-init
  → (tùy chọn) bmad-brainstorm / bmad-research / bmad-product-brief
  → bmad-prd
  → bmad-ux                  (chỉ khi có giao diện)
  → bmad-architecture
  → bmad-devops              (nên làm nếu có triển khai)
  → bmad-epics-and-stories
  → bmad-readiness-check     (cổng kiểm tra)
  → bmad-sprint-planning
  → bmad-parallel-plan       (khi nhiều agent code cùng lúc)
  → bmad-handoff
```

### Enterprise

Giống BMad Method, nhưng `bmad-devops` và `bmad-threat-model` (mô hình mối đe dọa STRIDE/DREAD) là **bắt buộc**, chạy sau `bmad-architecture` và trước khi chia story.

---

## 5. Các bước chính

Mỗi skill tạo tài liệu thường có ba chế độ: **Create** (tạo mới), **Update** (cập nhật) và **Validate** (kiểm tra). Một số skill có thêm hoặc bớt chế độ. Hãy nói rõ bạn muốn gì, ví dụ "Kiểm tra lại PRD".

| Bước | Skill | Bạn nói | Kết quả trong `bmad-output/` |
|------|-------|---------|------------------------------|
| Tóm tắt sản phẩm | `bmad-product-brief` | "Tạo product brief" | `product-brief.md` |
| Yêu cầu | `bmad-prd` | "Tạo PRD" | `prd.md`, `addendum.md` |
| Đặc tả gọn | `bmad-tech-spec` | "Viết tech spec" | `tech-spec.md` |
| Trải nghiệm người dùng | `bmad-ux` | "Thiết kế UX" | `DESIGN.md`, `EXPERIENCE.md` |
| Kiến trúc | `bmad-architecture` | "Thiết kế kiến trúc" | `architecture.md` kèm ADR |
| Triển khai | `bmad-devops` | "Lập kế hoạch triển khai" | `devops-plan.md` |
| Bảo mật | `bmad-threat-model` | "Lập mô hình mối đe dọa" | `threat-model.md` |
| Story | `bmad-epics-and-stories` | "Chia epic và story" | `epics.md`, `stories/*.story.md` |
| Cổng kiểm tra | `bmad-readiness-check` | "Đã sẵn sàng để code chưa?" | báo cáo `readiness-report-*.md` |
| Sắp thứ tự | `bmad-sprint-planning` | "Lập sprint plan" | `sprint-status.yaml` |
| Chạy song song | `bmad-parallel-plan` | "Story nào làm song song được?" | `parallelization-plan.md` |
| Bàn giao | `bmad-handoff` | "Tạo file bàn giao" | `handoff-manifest.json` |

### Cấu trúc một story

Tên file: `{epic}.{story}.{slug}.story.md`, ví dụ `2.1.stripe-integration.story.md`.

- **Acceptance Criteria, Dev Notes, Testing** bị **khóa**: công cụ dev làm theo, không được sửa.
- **Owned File/Module Scope** liệt kê những file story được phép đụng tới. Hai story trùng phạm vi sẽ không được xếp cùng một đợt.
- Mỗi story đủ nhỏ cho một phiên làm việc của agent (khoảng 2–8 giờ). Lớn hơn thì tách. Không dùng story point.
- Vòng đời: `backlog → ready-for-dev → in-progress → review → done`.

### Đọc kết quả cổng kiểm tra

| Kết quả | Việc cần làm |
|---------|--------------|
| **PASS** | Sang bước sắp thứ tự và bàn giao |
| **CONCERNS** | Có thể đi tiếp, nhưng ghi các điểm còn mở vào Dev Notes của story |
| **FAIL** | Sửa ở tài liệu nguồn rồi chạy lại |

---

## 6. Câu hỏi cần làm rõ (CQ)

Dùng khi yêu cầu mơ hồ, thiếu, mâu thuẫn, hoặc có nhiều phương án khác nhau đáng kể, mà dự án không có Lead hay BA để trả lời. **Chỉ bạn được quyết định.** Claude phân tích và đề xuất.

```text
Open ──chốt──▶ Provisional (chốt tạm) ──review──▶ Confirmed
  │                   └──đảo ngược──▶ Reversed ─▶ quyết định mới
  └──chốt hẳn──▶ Confirmed
```

| Bạn nói | Claude làm |
|---------|------------|
| "Raise a CQ về cách tính phí" | Ghi câu hỏi, 2–3 phương án, chi phí đảo ngược và đề xuất |
| "Chốt CQ-003" | Hỏi lựa chọn, giả định, chốt tạm hay chốt hẳn |
| "Review provisional CQs" | Rà các quyết định tạm: xác nhận, đảo ngược hoặc gia hạn |
| "Reverse CQ-003" | Đảo quyết định và liệt kê tài liệu, story bị ảnh hưởng |
| "CQ status" | Thống kê và liệt kê story đang bị chặn |

Quy tắc cần nhớ:

- Story còn CQ **Open** thì **không** được chuyển sang `ready-for-dev`.
- **Chốt tạm** là đủ để story đi tiếp. Mỗi quyết định tạm cần một giả định và một **điều kiện xem lại** cụ thể, ví dụ "trước khi release bản 1.0".

---

## 6b. Các công cụ dùng xuyên suốt

| Skill / quy ước | Dùng khi | Kết quả |
|---|---|---|
| **D-ID** (`decision-log.md`) | Mọi quyết định đều có mã `D-NNN`. Quyết định *chiến lược* do bạn chốt (ghi đầy đủ lý do và phạm vi ảnh hưởng); quyết định *chiến thuật* do skill tự chọn (ghi một dòng). PRD, ADR và story trích lại mã này. | Truy được "vì sao" của từng yêu cầu |
| `bmad-advisory` | Claude thấy một cách tốt hơn yêu cầu hoặc quyết định đã ghi. Mỗi đề xuất (`R-NNN`) chỉ được nêu một lần; nếu bạn từ chối, nó chỉ được nêu lại khi điều kiện mở lại xảy ra. Đề xuất đi ngược một D-ID đã chốt thì không bao giờ được âm thầm áp dụng. | `advisory-log.md` |
| `bmad-elicit` | Một phần tài liệu còn mơ hồ hoặc mỏng: "làm rõ phần NFR", "đào sâu phần này" | Bản viết lại (trước/sau) để bạn duyệt |
| `bmad-retrospective` | Mọi story của một epic đã `done` | `retrospectives/epic-N-retro.md`, `lessons-learned.md` (`L-NNN`) |
| Claims (`C-NNN`) | Các sự thật mà kế hoạch dựa vào, kèm trạng thái `checked / cited / attested / assumed`. `scripts/claims-lint.sh <file> --decay` báo claim đã cũ khi file mã liên quan thay đổi. | Bảng `## Claims` cuối tài liệu |
| `project-brain.md` | Tệp ngắn mà phiên mới (hoặc sau khi nén ngữ cảnh) đọc đầu tiên. Hook PreCompact giữ nó cập nhật. | Claude tóm tắt lại hiểu biết trong ≤6 dòng để bạn sửa |
| Điểm rủi ro story | Mỗi story có `**Risk:**` 5–15. Mức critical (12–15) cần bạn duyệt trước khi chuyển sang `ready-for-dev`. | Trường `risk` trong `handoff-manifest.json` (schema 1.1) |

## 6c. Chạy đêm (`bmad-night`)

Cho Claude **tiếp tục lập kế hoạch** khi bạn vắng mặt (qua đêm, giờ nghỉ trưa…), và sáng ra bạn nhận một danh sách việc cần quyết, đã xếp hạng. Ban đêm Claude chỉ được viết tài liệu kế hoạch. Không code, không test, không chuyển story sang `ready-for-dev`, và không quyết thay bạn.

1. Bật trong `bmad-output/config.yaml`:
   ```yaml
   night:
     enabled: true
     initiative: "queue-only"   # hoặc "planning": hết việc thì tự chọn việc kế hoạch hữu ích
   ```
2. Mở Claude Code ở chế độ cho phép sửa file (accept edits), rồi nói: *"Chạy đêm đến 7h sáng: viết story epic 3, kiểm tra readiness, làm rõ NFR trong PRD."*
3. Claude mở *charter* (`bmad-output/night/charter-<ngày>.md`) và một hook rào chặn được kích hoạt:
   - Chỉ được sửa file trong `bmad-output/`.
   - Không được git commit/push, xóa file, cài gói, build, test, deploy.
   - Không được chuyển story sang `ready-for-dev` và không được tạo file bàn giao.
4. Gặp quyết định, Claude làm theo "thang ban đêm":
   - Lựa chọn đảo ngược được: viết **cả hai phương án** (`night/forks/`).
   - Lựa chọn một chiều nhưng rủi ro thấp: chọn phương án đề xuất và ghi `D-NNN` ở trạng thái **proposed**.
   - Lựa chọn rủi ro cao hoặc đi ngược quyết định đã chốt: **mở CQ và gác lại** (`night/parked/`), rồi chuyển sang việc khác.
5. Sáng ra, chỉ cần gõ bất kỳ tin nhắn nào. Hook sẽ mở khóa, Claude đóng charter và trình bày `night/morning-report-<ngày>.md` theo thứ tự:
   1. Cần trả lời
   2. Chọn một phương án
   3. Duyệt
   4. Đề xuất
   5. Bị gác lại
   6. Nhật ký đêm, gồm cả các lệnh đã bị chặn

Lưu ý:
- Terminal phải để mở thì phiên mới chạy được.
- Chạy đêm dùng chung hạn mức sử dụng với ban ngày.
- Hook rào chặn là lớp bảo vệ chống vượt rào trực tiếp, không phải sandbox tuyệt đối.

## 7. Bàn giao và bắt đầu code

`bmad-handoff` gom mọi story `ready-for-dev` vào `handoff-manifest.json`. File này gồm đường dẫn story, phạm vi file, đợt chạy (wave) và các phụ thuộc. Đây là sản phẩm cuối của plugin lập kế hoạch.

Sau đó bạn đưa story cho công cụ dev. Ví dụ ngay trong Claude Code:

```text
Làm story 2.1 trong bmad-output/stories. Chỉ sửa file trong Owned File/Module Scope.
Không sửa Acceptance Criteria, Dev Notes, Testing.
```

Khi chạy song song theo `parallelization-plan.md`:

1. Mỗi story dùng một git worktree, nhánh `story/{epic}.{story}-{slug}`.
2. Merge lần lượt theo ID tăng dần vào `integration/wave-{N}`.
3. Kiểm tra tích hợp, rồi mở một PR vào `main`.
4. Đợt tiếp theo tách nhánh từ `main` đã merge.

Plugin chỉ **lập kế hoạch** cho các bước này. Nó không tạo worktree và không chạy lệnh `git`.

---

## 8. Xử lý tình huống thường gặp

| Tình huống | Skill |
|------------|-------|
| Yêu cầu hoặc phạm vi thay đổi giữa chừng | `bmad-correct-course` (chỉ lập lại kế hoạch) |
| Gặp lỗi, chưa rõ nguyên nhân | `bmad-investigate` (ghi bằng chứng, tạo story sửa lỗi, không sửa code) |
| Có ghi chú lộn xộn cần cô đọng | `bmad-spec` |
| Muốn thử thách ý tưởng trước khi làm | `bmad-prfaq` |
| Muốn tạo skill lập kế hoạch riêng | `bmad-builder` |
| Muốn đổi track | `bmad-init` ở chế độ Update: sửa `config.yaml` và ghi lý do vào `decision-log.md` |

---

## 9. Plugin `bmad-cq-gate`

Plugin này đưa quy tắc CQ sang giai đoạn code.

- Khi mở phiên: liệt kê CQ Open đang chặn story hiện tại.
- Khi bạn yêu cầu code ("làm story 2.1", "code tiếp", "implement 2.1"): Claude phải cùng bạn chốt CQ **trước**.
- Khi còn CQ Open gây chặn: việc sửa code qua công cụ Edit/Write bị từ chối. File kế hoạch (`bmad-output/`, `docs/`, `.claude/`, `*.md`) vẫn sửa được.

Story hiện tại là story có trạng thái `in-progress` hoặc `review`.

Cột **Affected stories** trong bảng tổng quan của `cq-log.md` quyết định phạm vi chặn:

| Giá trị | Phạm vi |
|---------|---------|
| `2.1, 2.3` | Chỉ các story đó |
| để trống, `all`, `global` | Mọi story |
| `none` | Không chặn story nào (trừ chế độ `strict`) |

| Muốn | Cách làm |
|------|----------|
| Chặn khi có bất kỳ CQ Open nào | `cq.gate_mode: strict` trong `config.yaml`, hoặc biến môi trường `CQ_GATE_MODE=strict` |
| Tắt cho một dự án | Tạo file `.claude/cq-gate.off`, hoặc đặt `CQ_GATE=off` |

---

## 10. Plugin `pixi-env`

Chỉ có tác dụng trong dự án có cấu hình pixi.

- Chặn `pip`, `uv`, `poetry`, `pipx`, `conda`, `nvm`, `pyenv`, `npm/pnpm/yarn -g`, việc cài python hay node ở cấp hệ điều hành, và lệnh `python`/`node`/`npm`/`npx`/`pytest` chạy ngoài `pixi run`.
- Cách đúng: `pixi add <gói>` để thêm thư viện, `pixi run <lệnh>` để chạy.
- Skill `pixi-env` hỗ trợ tạo mới, chuyển đổi từ `requirements.txt`, poetry, uv hoặc nvm, và cấu hình CI.

| Muốn | Cách làm |
|------|----------|
| Tắt cho một dự án | Tạo file `.claude/pixi-guard.off`, hoặc đặt `PIXI_GUARD=off` |
| Cho chạy runtime trực tiếp nhưng vẫn chặn lệnh cài đặt | `PIXI_GUARD_BARE=allow` |

Nếu dùng cùng plugin lập kế hoạch, hãy đặt `environment.manager: pixi` trong `bmad-output/config.yaml` để kiến trúc và story được lập theo pixi.

---

## 11. Khắc phục sự cố

| Hiện tượng | Cách xử lý |
|------------|------------|
| Cài xong không thấy skill | `/reload-plugins`, nếu chưa được thì khởi động lại Claude Code |
| Claude không tự chọn skill | Gọi đích danh `/bmad-planning-orchestrator:<skill>` |
| Báo thiếu `project-context.md` | Chạy `bmad-init` |
| `bmad-init` báo `STOP` | Thư mục đích có file không do BMAD tạo. Chọn thư mục khác. Chỉ dùng `--adopt` khi bạn chắc những file đó được phép dùng làm workspace |
| `bmad-help` vẫn đề xuất `bmad-ux` | Xem ghi chú bên dưới |
| Gợi ý cuối lượt đòi tạo product brief | Bước Analysis là tùy chọn, có thể bỏ qua gợi ý này |
| `bmad-handoff` không tạo file | Cần ít nhất một story có `**Status:** ready-for-dev` |
| Story không được xếp vào đợt nào | Kiểm tra mục Owned File/Module Scope, không được để trống |
| Sửa code bị `bmad-cq-gate` chặn | Chốt CQ Open liên quan (mục 6) |
| Lệnh bị `pixi-env` chặn | Viết lại bằng `pixi run` hoặc `pixi add` |

**Ghi chú về `bmad-ux`:** hiện `bmad-help` chỉ nhận ra UX qua file `ux-design*.md`, trong khi `bmad-ux` tạo `DESIGN.md` và `EXPERIENCE.md`. Vì vậy ở track BMad Method và Enterprise, `bmad-help` có thể đề xuất `bmad-ux` dù bạn đã làm xong, hoặc dự án không có giao diện. Trong trường hợp đó, hãy chạy thẳng bước kế tiếp, thường là `bmad-architecture`.

Cập nhật plugin:

```text
/plugin marketplace update bmad-method-harness
/plugin update bmad-planning-orchestrator@bmad-method-harness
/reload-plugins
```

---

## Ghi nhận bản quyền

**BMAD Method™** do **[BMAD Code Organization](https://github.com/bmad-code-org/BMAD-METHOD)** tạo ra và duy trì. Đây là bản tích hợp độc lập cho Claude Code, không phải sản phẩm chính thức của BMAD. Mọi công lao về phương pháp thuộc về BMAD Code Organization.
