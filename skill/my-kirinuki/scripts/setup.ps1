# 切り抜きキットの初回セットアップ（Windows）
# - 作業フォルダ %USERPROFILE%\kirinuki を作る
# - ffmpeg / Python が無ければ winget で入れる
# - 文字起こし用の Python 環境（faster-whisper）を %USERPROFILE%\kirinuki\.venv に作る
# 外部コマンドの失敗は PowerShell では止まらないので、毎回 $LASTEXITCODE で確かめる
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

function Fail($msg) { Write-Host "NG: $msg"; exit 1 }
function Refresh-Path {
  $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
              [System.Environment]::GetEnvironmentVariable("Path", "User")
}

$WORK = Join-Path $HOME "kirinuki"
foreach ($d in @("素材", "文字起こし", "出力")) {
  New-Item -ItemType Directory -Force -Path (Join-Path $WORK $d) | Out-Null
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  $needWinget = $true
} else { $needWinget = $false }

Write-Host "== ffmpeg =="
$wingetFfmpeg = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\ffmpeg.exe"
if ((Get-Command ffmpeg -ErrorAction SilentlyContinue) -or (Test-Path $wingetFfmpeg)) {
  Write-Host "OK: ffmpeg あり"
} else {
  if ($needWinget) { Fail "winget が見つかりません。Microsoft Store で「アプリ インストーラー」を入れてから、もう一度実行してください。" }
  winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
  Refresh-Path
  if (-not ((Get-Command ffmpeg -ErrorAction SilentlyContinue) -or (Test-Path $wingetFfmpeg))) {
    Fail "ffmpeg を入れられませんでした。表示されたメッセージを確認してください。"
  }
  Write-Host "OK: ffmpeg を入れました"
}

Write-Host "== Python =="
# 使える Python（3.10〜3.12・64bit）の実体パスを探す。
# ※ Python が無くても「python」と打つと Microsoft Store が開く見せかけのコマンドがあるので、実際に動くかで確かめる
function Find-Python {
  $cands = @(
    @{ exe = "py"; a = @("-3.12") },
    @{ exe = "py"; a = @("-3.11") },
    @{ exe = "py"; a = @("-3.10") },
    @{ exe = (Join-Path $env:LOCALAPPDATA "Programs\Python\Python312\python.exe"); a = @() },
    @{ exe = "python"; a = @() }
  )
  foreach ($c in $cands) {
    $exe = $c.exe; $args2 = $c.a
    if (-not ((Get-Command $exe -ErrorAction SilentlyContinue) -or (Test-Path $exe))) { continue }
    try {
      $out = & $exe @args2 -c "import sys,struct;print(sys.executable);print(sys.version_info[0]*100+sys.version_info[1]);print(struct.calcsize('P')*8)" 2>$null
      if ($LASTEXITCODE -eq 0 -and $out.Count -ge 3) {
        $ver = [int]$out[1]; $bits = [int]$out[2]
        if ($ver -ge 310 -and $ver -le 312 -and $bits -eq 64) { return $out[0] }
      }
    } catch {}
  }
  return $null
}
$PYEXE = Find-Python
if (-not $PYEXE) {
  if ($needWinget) { Fail "winget が見つかりません。Microsoft Store で「アプリ インストーラー」を入れてから、もう一度実行してください。" }
  winget install --id Python.Python.3.12 -e --scope user --accept-source-agreements --accept-package-agreements
  Refresh-Path
  $PYEXE = Find-Python
  if (-not $PYEXE) { Fail "Python 3.12 を入れられませんでした。使っているAIのアプリを一度閉じて開き直してから、もう一度このスクリプトを実行してください。" }
}
Write-Host "OK: $PYEXE"

Write-Host "== 文字起こし環境（faster-whisper）=="
$VPY = Join-Path $WORK ".venv\Scripts\python.exe"
if (-not (Test-Path $VPY)) {
  & $PYEXE -m venv (Join-Path $WORK ".venv")
  if ($LASTEXITCODE -ne 0) { Fail "Python の専用環境を作れませんでした。" }
}
& $VPY -m pip install --quiet --upgrade pip
& $VPY -m pip install --quiet faster-whisper
if ($LASTEXITCODE -ne 0) { Fail "faster-whisper を入れられませんでした。ネットにつながっているか確認してください。" }
& $VPY -c "import faster_whisper; print('OK: faster-whisper', faster_whisper.__version__)"
if ($LASTEXITCODE -ne 0) {
  # DLL の読み込みエラーは Visual C++ ランタイムが無いときに起きる
  Write-Host "Visual C++ ランタイムを入れて、もう一度確かめます"
  winget install --id Microsoft.VCRedist.2015+.x64 -e --accept-source-agreements --accept-package-agreements
  & $VPY -c "import faster_whisper; print('OK: faster-whisper', faster_whisper.__version__)"
  if ($LASTEXITCODE -ne 0) { Fail "faster-whisper が読み込めません。表示されたエラーを確認してください。" }
}

$CFG = Join-Path $WORK "config.json"
if (-not (Test-Path $CFG)) {
  $json = "{`n  ""channel_name"": """",`n  ""affiliate_url"": """",`n  ""credit"": ""あべむつき【ラッキーマイン】""`n}`n"
  [System.IO.File]::WriteAllText($CFG, $json, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "config.json を作りました（チャンネル名と紹介URLは、AIが最初に聞いて書き込みます）"
}

# 作業フォルダの道しるべ（スキルがうまく読み込まれないときの保険。すでにあれば上書きしない）
# AGENTS.md＝Codex など AGENTS.md を読むAI用／CLAUDE.md＝Claude Code 用（AGENTS.md を読み込むだけ）
$AGM = Join-Path $WORK "AGENTS.md"
if (-not (Test-Path $AGM)) {
  $agents = @(
    "# 切り抜きキットの作業フォルダ",
    "",
    "このフォルダは、あべむつき【ラッキーマイン】の公認切り抜き動画を作る「切り抜きキット」の作業フォルダです。",
    "切り抜き動画を頼まれたら、次のうち、あるものの SKILL.md を読んで、その手順どおりに進めてください。",
    "",
    "- ~/.claude/skills/my-kirinuki/SKILL.md（Claude Code）",
    "- ~/.agents/skills/my-kirinuki/SKILL.md（Codex など）",
    "- ~/.codex/skills/my-kirinuki/SKILL.md（前の版で入れた人）",
    "",
    "Windows では ~ を %USERPROFILE% に読みかえてください。"
  ) -join "`n"
  [System.IO.File]::WriteAllText($AGM, $agents + "`n", (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "AGENTS.md を作りました"
}
$CLM = Join-Path $WORK "CLAUDE.md"
if (-not (Test-Path $CLM)) {
  [System.IO.File]::WriteAllText($CLM, "@AGENTS.md`n", (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "CLAUDE.md を作りました"
}

Write-Host ""
Write-Host "セットアップ完了：$WORK"
