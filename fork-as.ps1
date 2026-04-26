# ============================================================
# project-pilot 복제 도우미 (PowerShell)
# 사용법:
#   1) Documents\tra 폴더에서 PowerShell 열기
#      (탐색기 주소창에 "powershell" 입력 → Enter)
#   2) 아래 명령 실행 (새 이름은 kebab-case 권장):
#        .\project-pilot\fork-as.ps1 -NewName "marketing-tracker"
#   3) tra\marketing-tracker\ 폴더가 새로 생기고
#      그 안의 plugin.json 의 name 이 자동으로 바뀐다.
#   4) 새 폴더 안에서 README.md 등을 수정해서 용도 맞게 커스터마이즈.
# ============================================================

param(
  [Parameter(Mandatory=$true)]
  [string]$NewName,

  [string]$DisplayName = ""
)

# kebab-case 검증
if ($NewName -notmatch '^[a-z][a-z0-9-]*$') {
  Write-Error "이름은 소문자/숫자/하이픈만 사용 가능합니다 (kebab-case). 예: marketing-tracker"
  exit 1
}

$src = $PSScriptRoot
$dst = Join-Path (Split-Path $src -Parent) $NewName

if (Test-Path $dst) {
  Write-Error "이미 존재합니다: $dst"
  exit 1
}

Write-Host "복제 중: $src → $dst"
Copy-Item -Path $src -Destination $dst -Recurse -Exclude @(".git", "*.plugin")

# plugin.json 업데이트
$pluginJsonPath = Join-Path $dst ".claude-plugin\plugin.json"
$json = Get-Content $pluginJsonPath -Raw | ConvertFrom-Json
$json.name = $NewName
if ($DisplayName) {
  $json.description = $DisplayName
}
$json | ConvertTo-Json -Depth 10 | Set-Content $pluginJsonPath -Encoding UTF8

# README의 첫 줄(타이틀) 업데이트
$readmePath = Join-Path $dst "README.md"
if (Test-Path $readmePath) {
  $content = Get-Content $readmePath -Raw
  $content = $content -replace '^# project-pilot', "# $NewName"
  Set-Content $readmePath $content -Encoding UTF8
}

# fork-as.ps1 자체는 새 폴더에 남기지 않음 (혼란 방지)
Remove-Item (Join-Path $dst "fork-as.ps1") -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "✓ 완료" -ForegroundColor Green
Write-Host "  새 플러그인 폴더: $dst"
Write-Host "  plugin.json name: $NewName"
Write-Host ""
Write-Host "다음 단계:"
Write-Host "  1) cd `"$dst`""
Write-Host "  2) README.md 내용 수정 (목적/용도)"
Write-Host "  3) skills/*/SKILL.md 의 트리거 문구 수정 (필요 시)"
Write-Host "  4) zip 으로 묶어서 .plugin 만들기:"
Write-Host "       Compress-Archive -Path * -DestinationPath ..\$NewName.zip"
Write-Host "       Rename-Item ..\$NewName.zip ..\$NewName.plugin"
Write-Host "  5) Cowork 에 드래그앤드롭으로 설치"
