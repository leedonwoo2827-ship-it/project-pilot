# project-pilot

사업·프로젝트 계획서를 **체크리스트 HTML**로 만들고, 진행 결과를 모아 **결과보고서(Markdown·Word)** 로 정리하는 Cowork 플러그인.

## 흐름 한눈에

```
[계획서 (HWP/Word/Excel/텍스트)]
        │
        ▼  "체크리스트 만들어줘"
┌─────────────────────────┐
│ skill: plan-to-checklist │ ──> 체크리스트.html (단일 파일, PC/폰 어디서나 열림)
└─────────────────────────┘
        │
        │  사용자가 진행하며 체크/메모/정량값/첨부 입력
        │  (localStorage + IndexedDB로 자동 저장)
        ▼  "📝 보고서 데이터(MD) 저장" 버튼
[*-data.md 또는 *-state.json]
        │
        ▼  "결과보고서 만들어줘"
┌─────────────────────────┐
│ skill: generate-report  │ ──> 결과보고서.md → (요청시) 결과보고서.docx
└─────────────────────────┘
```

## 설치 방법

### Claude Code (CLI / VSCode)

```
/plugin marketplace add leedonwoo2827-ship-it/project-pilot
/plugin install project-pilot@bizmgmt
```

설치 후 새 대화에서 `"체크리스트 만들어줘"` 또는 계획서 파일 첨부와 함께 트리거 문구를 입력.

### Cowork (Claude Desktop)

[Releases](https://github.com/leedonwoo2827-ship-it/project-pilot/releases) 에서 `.plugin` 파일을 다운로드한 뒤 Cowork 창에 드래그앤드롭. 직접 빌드하려면:

```powershell
Compress-Archive -Path * -DestinationPath project-pilot.zip
Rename-Item project-pilot.zip project-pilot.plugin
```

## 스킬

### 1. plan-to-checklist
계획서(HWP·Word·Excel·텍스트·자유 텍스트) → 체크리스트 HTML 생성.

**예시 호출**
- "이 사업계획 체크리스트로 만들어줘" + HWP 첨부
- "5월에 ××사업 킥오프, 6월 중간점검, 7월 산출물 제출. 체크리스트 만들어"
- "프로젝트 트래커 HTML로 만들어줘"

**산출물**: `{사업명}-체크리스트.html` — 단일 파일, 모바일·PC 모두 동작. 첨부 사진/파일은 IndexedDB에 저장돼 새로고침해도 유지.

### 2. generate-report
체크리스트에서 내보낸 데이터로 결과보고서 작성.

**예시 호출**
- "이거 결과보고서로 정리해줘" + `*-data.md` 첨부
- "워드로 결과보고서 뽑아줘"

**산출물**: 1차 `결과보고서.md`, 요청 시 `결과보고서.docx` (HWPX는 안정화 후 추가 예정)

## 체크리스트 HTML 사용법

1. **상태 토글**: 카드 왼쪽 ⬜ 눌러 계획→진행→완료→보류 순환. 또는 작은 버튼 묶음에서 직접 선택.
2. **상세 입력**: 카드의 "상세 입력" 펼치기 → 결과 메모, 계획값/실적값, 담당자, 완료일, 특이사항, 증빙 첨부.
3. **첨부**: 사진은 자동 1600px 압축 + JPEG 변환. PDF/Word 등 일반 파일도 첨부 가능.
4. **저장**: 모든 입력은 자동으로 브라우저에 저장. 새로고침/재방문해도 유지.
5. **내보내기**:
   - **📝 보고서 데이터(MD)**: 보고서 작성용 raw 데이터. Claude에 던지면 보고서로 다듬어짐.
   - **💾 JSON**: 첨부까지 포함한 완전 백업. 다른 PC/폰에서 "📂 JSON 불러오기"로 복원.
6. **공유**: HTML 파일 자체를 카톡·이메일로 보내면 받은 사람이 바로 열 수 있음. (단, 첨부 파일을 같이 보내려면 JSON 백업 필요)

## 데이터 저장 위치

- **체크리스트 입력값(상태·메모·정량값·담당자·완료일·특이사항)**: 브라우저 `localStorage`
- **첨부 파일(이미지·문서)**: 브라우저 `IndexedDB`
- **계획 정보(과제 목록·기간·주관)**: HTML 파일 안에 박혀 있음 (`<script id="plan-data">`)

→ 브라우저 캐시를 비우면 입력값이 사라지므로, 중요한 시점마다 **JSON 저장**으로 백업해 두는 것을 권장.

## 향후 계획

- [ ] HWPX writer 안정화 후 hwpx 출력 추가
- [ ] 진척률·일정 도식(간트차트) 자동 생성
- [ ] 정기보고용 다운로드 형식 (월간/분기) 분리

## 라이선스

MIT — 자세한 내용은 [LICENSE](LICENSE) 참조.
