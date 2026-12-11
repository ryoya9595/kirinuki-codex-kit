# 切り抜きキット（Claude Code・Codex 対応）

あべむつき【ラッキーマイン】の公認切り抜き動画を、RISE会員サイトの配布素材から作るためのスキルです。Claude Code でも Codex でも使えます。

- 導入ページ：https://kirinuki-kit-r6t9.pages.dev/
- AI 向け手順書：[setup.md](setup.md)
- スキル本体：[skill/my-kirinuki/](skill/my-kirinuki/)（置き場所：Claude Code＝`~/.claude/skills/my-kirinuki/`／Codex＝`~/.agents/skills/my-kirinuki/`）

制作：関 諒也（RISE講師）

## 公開（Cloudflare Pages・wranglerで直接アップロード）

```
rm -rf <scratchpad>/kirinuki && mkdir -p <scratchpad>/kirinuki && git archive HEAD | tar -x -C <scratchpad>/kirinuki
npx --yes wrangler@4.45.0 pages deploy <scratchpad>/kirinuki --project-name kirinuki-kit-r6t9 --branch main --commit-dirty=true
```

※ 直したら commit → 上のコマンドで毎回デプロイ（push だけでは Cloudflare に反映されない）。旧URL（GitHub Pages）は 2026-12-11 に移転。
