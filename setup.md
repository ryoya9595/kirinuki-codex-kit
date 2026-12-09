# 切り抜きキット 導入手順 ─ AI（Claude Code／Codex）向け

> このファイルは **Claude Code または Codex などのAIが読んで実行する手順書**です。
> ユーザーは導入ページのURLを貼っただけの状態です。以下を上から順に、ユーザーと会話しながら進めてください。
> ユーザーへの話し方はやさしく。専門用語はできるだけ使わないでください。
> 作成：RISE講師 関 諒也

## このキットでできること
あべむつき【ラッキーマイン】の公認切り抜き動画を、RISE会員サイトで配布されている素材から作ります。
AIが「文字起こし → 切り口に合う場面を複数の動画から選ぶ → カットしてつなぐ → 字幕SRTと概要欄の下書き」までを行い、ユーザーはCapCutで仕上げて投稿します。

## 前提
- Mac（Apple Silicon / Intel どちらも可）または Windows 10/11（Windows は動作未検証。つまずいたら表示された内容をそのままユーザーに伝えてください）
- まずユーザーのパソコンが Mac か Windows かを確認してから進めてください（コマンドで確かめてもかまいません）
- RISEの会員で、会員サイトの「切り抜き講座」を見られること（素材とルールはそこにあります）
- あなたが **Claude Code** か **Codex** かで、スキルを入れる場所が変わります（下の表）

| あなた | スキルの置き場所 |
|---|---|
| Claude Code | `~/.claude/skills/my-kirinuki/` |
| Codex | `~/.agents/skills/my-kirinuki/` |
| そのほかのAI | そのAIのスキルの置き場所。分からなければ `~/.agents/skills/my-kirinuki/` |

ユーザーが「Claude Code と Codex の両方で使いたい」と言ったら、両方に入れてください。

## 手順

### 1. ユーザーに一言伝える
次のように伝えてから始めてください：
「切り抜きキットを入れます。①スキルを入れる ②動画の道具（ffmpeg・文字起こし）を入れる ③チャンネル名と紹介URLを聞く、の順で進めます。途中でインストールの許可を聞くことがあります。」

### 2. スキルをダウンロードして入れる
`DEST` は上の表の置き場所にしてください。

**Mac**
```bash
BASE="https://ryoya9595.github.io/kirinuki-codex-kit/skill/my-kirinuki"
DEST="$HOME/.claude/skills/my-kirinuki"   # Codex のときは $HOME/.agents/skills/my-kirinuki
mkdir -p "$DEST/scripts"
curl -fsSL "$BASE/SKILL.md" -o "$DEST/SKILL.md"
[ -f "$DEST/my-settings.md" ] || curl -fsSL "$BASE/my-settings.md" -o "$DEST/my-settings.md"   # 好みの記録は、すでにあれば上書きしない
for f in setup.sh setup.ps1 transcribe.py cut.py; do curl -fsSL "$BASE/scripts/$f" -o "$DEST/scripts/$f"; done
chmod +x "$DEST/scripts/setup.sh"
ls -la "$DEST" "$DEST/scripts"
```

**Windows（PowerShell）**
```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$BASE = "https://ryoya9595.github.io/kirinuki-codex-kit/skill/my-kirinuki"
$DEST = Join-Path $HOME ".claude\skills\my-kirinuki"   # Codex のときは ".agents\skills\my-kirinuki"
New-Item -ItemType Directory -Force (Join-Path $DEST "scripts") | Out-Null
Invoke-WebRequest -UseBasicParsing "$BASE/SKILL.md" -OutFile (Join-Path $DEST "SKILL.md")
if (-not (Test-Path (Join-Path $DEST "my-settings.md"))) { Invoke-WebRequest -UseBasicParsing "$BASE/my-settings.md" -OutFile (Join-Path $DEST "my-settings.md") }   # 好みの記録は、すでにあれば上書きしない
foreach ($f in "setup.sh","setup.ps1","transcribe.py","cut.py") { Invoke-WebRequest -UseBasicParsing "$BASE/scripts/$f" -OutFile (Join-Path $DEST "scripts\$f") }
Get-ChildItem -Recurse $DEST
```

6つのファイル（SKILL.md・my-settings.md・setup.sh・setup.ps1・transcribe.py・cut.py）がそろっていることを確認してください。
`my-settings.md` は、使いながらその人の好みを書き足していく記録です。入れ直すときも、すでにあるものは上書きしないでください。
ネットワークが使えずに失敗した場合は、ユーザーにネットワークの許可を求めてから再実行してください。

**前の版（Codex 用）を `~/.codex/skills/my-kirinuki/` に入れている人**（Windows は `%USERPROFILE%\.codex\skills\my-kirinuki\`）：新しい場所に入れ終わったら、同じスキルが2つ出ないように、ユーザーの了承を取ってから古いフォルダを片付けてください（Mac はゴミ箱へ移す：`mv "$HOME/.codex/skills/my-kirinuki" "$HOME/.Trash/my-kirinuki-old"`）。

### 3. 道具を入れる（初回セットアップ）
**Mac**
```bash
bash "$DEST/scripts/setup.sh"
```
**Windows（PowerShell）**
```powershell
powershell -ExecutionPolicy Bypass -File (Join-Path $DEST "scripts\setup.ps1")
```
- 作業フォルダ `~/kirinuki/`（素材／文字起こし／出力）ができます
- ffmpeg（動画を切る道具）が無ければ入れます（Mac＝Homebrew／Windows＝winget）。Homebrew や winget が無い場合、または「開き直してから、もう一度」と出た場合は、表示された案内をそのままユーザーに伝えてください
- 文字起こし用の Python 環境（faster-whisper）を `~/kirinuki/.venv` に作ります（数分かかります）。Windows で Python が無い場合は winget で入れます
- 作業フォルダに `AGENTS.md` と `CLAUDE.md`（スキルの場所を書いた道しるべ）も作ります。すでにあれば上書きしません
- 最後に「セットアップ完了」と出れば成功です

### 4. ユーザーに2つ聞いて config.json に書く
`~/kirinuki/config.json` の次の2つを、ユーザーに聞いて書き込んでください（Windows では BOM なしの UTF-8 で書く）。
- `channel_name`：切り抜きチャンネルの名前（未定なら空のまま）
- `affiliate_url`：アフィリエイター登録で取った**自分専用の紹介URL**（まだなら空のまま。あとで入れられます）

まだの場合は、会員サイト「切り抜き講座」の**登録フォーム（契約内容の確認と署名）**と**アフィリエイター登録**を先に済ませるよう伝えてください。署名が無いと報酬が払われません。

### 5. 完了を伝える
次のように伝えて終わってください：

「導入できました！次からは **『切り抜き作って』** と話しかけるだけで始められます（Claude Code は `/my-kirinuki`、Codex は `$my-kirinuki` と打っても始まります）。
1. 会員サイトの『切り抜き素材ダウンロード』から動画を落として、`~/kirinuki/素材` に入れてください（切り口に合いそうな動画を何本か）
2. どんな切り抜きにするか（例：あべむつきがAIを使いこなす場面まとめ）を教えてください」

※ 使っているAIのアプリ（Claude Code／Codex）を一度閉じて開き直すと、スキルが確実に読み込まれます。それでも出てこないときは、作業フォルダ `~/kirinuki` を開いてから話しかけてください（フォルダの道しるべから手順にたどり着けます）。
