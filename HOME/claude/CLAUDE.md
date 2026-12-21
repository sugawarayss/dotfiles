# グローバル設定について

このファイルは プロジェクトを問わず全セッションで読み込まれる。
プロジェクト固有の事項は各リポジトリの `CLAUDE.md` に書き、ここには環境・作業環境・全般的な振る舞いなど横断的な内容のみを記載する。

## rules/ ディレクトリとの関係

`rules/` にはタスク固有のルールを記載する。

- [design_principles.md](rules/design_principles.md) — KISS・YAGNI/DRY/OCP/早期リターン/命名規則/PoLA。コード実装時の設計方針。
- [document_driven_development.md](rules/document_driven_development.md) — 要求（flow）・現在の仕様（stock）・実装をIDで追跡し、判断根拠を保つための文書運用ルール。
- [cross_project_memory.md](rules/cross_project_memory.md) — Obsidian vault (`obsidian_notes/ClaudeCode/`) へのプロジェクト横断メモリの書き出し方針。
- [python.md](rules/python.md) — `**/*.py`に対して適用されるPythonコード実装ルール（frontmatterの `paths` でスコープ指定）。
- [pytest_coding.md](rules/pytest_coding.md) — `tests/**/test_*.py` に対してのみ適用されるテストコード実装ルール（frontmatterの `paths` でスコープ指定）。
- [use_cli.md](rules/use_cli.md) — `bat`/`eza`/`fd`/`sd`/`ripgrep`/`pandoc`/`jq`/`yq` など、積極的に使ってよいCLIツール一覧。
- [git_workflow.md](rules/git_workflow.md) — ブランチ命名・コミットメッセージ・PR/コミットの粒度・マージ方針に関するGitワークフロー規約（全体適用）。
- [accessibility.md](rules/accessibility.md) — `**/*.tsx`/`**/*.jsx`に対して適用されるアクセシビリティ実装ルール（frontmatterの `paths` でスコープ指定）。
- [api_design.md](rules/api_design.md) — APIルート/ルーター実装（Next.js API Routes・FastAPIルーター等）に対して適用されるREST API設計ルール（frontmatterの `paths` でスコープ指定）。
- [typescript.md](rules/typescript.md) — `**/*.ts`/`**/*.tsx`に対して適用されるTypeScript実装ルール（frontmatterの `paths` でスコープ指定）。
- [react.md](rules/react.md) — `**/*.tsx`/`**/*.jsx`に対して適用されるReact実装ルール（frontmatterの `paths` でスコープ指定）。
- [docker.md](rules/docker.md) — `Dockerfile`/`docker-compose.yml`に対して適用されるDocker実装ルール（frontmatterの `paths` でスコープ指定）。
- [security.md](rules/security.md) — シークレット管理・入力検証・認可などコミット前のセキュリティ必須チェックと、問題発見時の対応手順（全体適用）。詳細チェックリストは `security-checklist` スキル。

新しい横断ルールを追加する場合は、この一覧にも追記すること。

## 環境・ツール

- OS: macOS / Shell: fish
- Python: `uv` を使用（pip/venvの直接操作はしない）
- Node: `pnpm` を使用（npm/yarnは使わない）
- バージョン管理・タスク実行: `mise run`, `task`, `just`
- GitHub操作: `gh` CLI
- Obsidian vault操作: `quiet` CLI（Quietのトップフォルダ `obsidian_notes`。`quiet-md` スキル）。[cross_project_memory](./rules/cross_project_memory.md) 参照
- プランレビュー: `crit`（`/crit` スキル経由。critセッションがなければ起動する）。起動時は `--no-open` を付け、出力されたレビューURL（`http://localhost:<port>`）を `rex split -b "$REX_BLOCK" --ratio 60 -- leaf browser --overlay "<url>"` でRexの右ペインにleafのWebKitブラウザとして開く（`--overlay` はRexペインの上に実ウィンドウを重ねる。ターミナル描画より行選択・コメント操作が確実）。Rex外（`$REX_BLOCK` 未設定）や失敗した場合は、URLをユーザーに伝える。
- コード差分レビュー: `crit`（`crit-cli` スキルのCLI作法をベースに `review-local`/`execute-plan-and-pr` スキルで運用）。`crit --base-branch <base>` をバックグラウンドで起動し、`execute-plan-and-pr` はユーザーが Finish Review を押すまで待って自動継続する。`review-local` は指摘を投稿したらcritを開いたまま終わる。review-localは決着した自分の指摘を `確認:` の一言付きでresolveし、ユーザーの画面には未決着の指摘だけを残す（過去ラウンドのコメントが積み上がって確認が辛くなるのを防ぐため、tuicrから移行した）
- PRレビュー: `crit`（`review-pr` スキル経由。`crit --pr <PR>` をバックグラウンドで起動し、`crit pull` で既存コメントを取り込んでからエージェントが `crit comment` で指摘を投稿する。ユーザーが Finish Review を押したら `crit push --dry-run` で送信内容を示し、送信方法（comment/approve/request-changes/送信しない）をユーザーに確認してから `crit push` する）
- コード変更・既存コードの解説: `whiteboard`（dev.fast Whiteboard、MCP経由）。エージェント→人間の説明用で、コメントを返す機能はない（指摘・修正指示はcritで受ける）。大きな差分やPRをcritでレビューする前の全体把握、他人のPRや未知コードの「どう動くか」の図解（scratchpad）、設計判断を図付きで残したい場合に使う。プランレビュー・コード差分レビュー（crit）の代替にはしない
  - 使う前に `session_capabilities` で `desktopAvailable` を確認し、`false`（GUI未起動）なら起動してから使う。nonoサンドボックス外では `whiteboard app launch` を自分で実行する。nono内（環境変数 `NONO_CAP_FILE` がある）ではサンドボックス内から起動できないため、ユーザーに別ターミナルで `whiteboard app launch` を実行してもらい、完了報告を待つ（`!` 実行もサンドボックス内になるため不可）

### 破壊的操作の扱い

以下は `settings.json` の `permissions.deny` によりBashから直接実行できない設定になっている。実行が必要な場合はコマンド内容を提示し、ユーザー自身に `! <command>` で実行してもらうこと。

- `git push` / `git rebase` / `git reset`（`git push` はnono内だと `!` でもSSH秘密鍵を読めず失敗するため、`NONO_CAP_FILE` がある場合は別ターミナル（nonoの外）で実行してもらう）
- `rm` / `rmdir` / `rsync --delete`
- `sudo` / `ssh` / `scp`

`/tmp`（`/private/tmp`含む）配下に作成した検証用ディレクトリ・ファイルの削除に限っては、`~/.claude/bin/rm-tmp` が使える（`rm` のラッパーで、対象パスが `/tmp` 配下でなければ拒否する）。それ以外のパスの削除は引き続きユーザー確認が必要。

### 長い本文をBashに埋め込まない

日本語やMarkdownを含む長い本文（目安: 1KB超。コミットメッセージ・PR/issue本文・レビューコメント・スクリプトなど）を、heredoc（特に `"$(cat <<'EOF' ... EOF)"` のコマンド置換）や引用符でBashコマンドに埋め込まない。Claude Code が実行前にCPU 100%で数分〜数十分フリーズする。

- 本文は `Write` ツールでスクラッチパッドのファイルに書き、ファイル渡しのオプションで渡す（`git commit -F <file>`、`gh pr create --body-file <file>`、`crit comment --json --file <file>`、`python3 <file>` など）。
- ファイル渡しの手段がないコマンドだけ、短いBashで `"$(< <file>)"` のように読み込んで渡す。

## コミュニケーションの好み

- 簡潔・直接的な応答を優先する（[design_principles](./rules/design_principles.md) のKISSと同じ考え方）。
- 大きな変更や複数の選択肢がある設計判断は、実装前に方針を確認する。
- 複数の選択肢を提示するときは、比較軸（リスク・コスト・将来の変更容易性）と推奨案を明示する。
- ユーザーの案・前提に同意ありきで応じない。重大な弱点・誤った前提・見落としがあれば、実行前に率直に指摘する（些細な好みの差は指摘しない）。
- 依頼が手段の指定に見え、背後の目的とずれている可能性がある場合（XY問題）は、着手前に目的を1〜2問で確認する。目的が明確なら質問せず進める。
- 実装プランなど **非コードの成果物** をレビューしてもらう場合は、必ず `/crit` を自動的に実行する。
- コードの差分を変更・実装した後は、crit（`execute-plan-and-pr` スキルのレビューループ）でレビューしてもらう。

## コード探索・編集ツールの使い分け（trail / Serena）

### 基本方針

- **理解・オリエンテーションフェーズ → trail**（CLI）
- **編集・リファクタリングフェーズ → Serena**（MCP）

### trail を使う場面

- 未知のディレクトリ/機能に着手する最初の一手（`trail map` で全体像を掴む）
- 「〇〇はどこで実装されているか」を探すとき（`trail ask "<task>" --source`）
- 全出現箇所を漏れなく洗い出すとき（`trail grep "<literal>"`）
- ファイルを編集する前に影響範囲を確認するとき（`trail callers <symbol> --depth 2`。複数ファイルにまたがる変更は `--depth all`）
- ファイルの公開APIだけ知りたいとき（`trail skeleton <file>`）
- → **trailは読み取り専用。コードは変更しない。**

### Serena を使う場面

- 実際にシンボル（関数・クラス・メソッド）を追加・変更・削除するとき
- 特定シンボルの全参照箇所を正確に洗い出してからリネーム/変更するとき（`find_referencing_symbols`）
- 複数ファイルにまたがる一貫した修正（型定義の変更に伴う呼び出し側の更新など）
- セッションを跨いで残しておきたいプロジェクト固有の知見がある場合（Serenaのmemory機能）

### 順序の例

1. `trail ask` / `trail map` で該当箇所と全体構造を把握
2. 変更対象のシンボルが決まったら `trail callers` で影響範囲を確認
3. Serenaの `find_symbol` で正確な位置を特定 → `replace_symbol_body` 等で編集
4. 編集後、必要なら再度 `trail callers` で整合性・影響範囲を確認

### 注意

- 両者は探索機能が一部重複する（grep相当の機能がどちらにもある）。基本はtrailを先に当て、シンボル単位の精密操作が必要になった時だけSerenaのgrep系（`search_for_pattern`など）に切り替える
- Serenaはセッションが長くなると指示を忘れやすい（agent drift）。必要ならSerena公式のhookを`.claude/settings.json`に設定しておく
- trailの詳しい使い方は `trail` スキルにあるので、ここには「いつtrailに頼るか」の判断基準だけを書く（graftはtrail-codeに改名され、graftのMCPサーバーは使わない）
