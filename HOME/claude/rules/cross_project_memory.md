# プロジェクト横断メモリ（Obsidian vault）

プロジェクトごとの内部メモリ（`~/.claude/projects/<project-hash>/memory/`）とは別に、プロジェクトを横断して残す価値がある知見は Obsidian vault にも書き出します。

保存先: `/Users/sugawarayss/PROJECTS/sugawarayss/obsidian_notes/ClaudeCode/`

## 使い方

- vault のディレクトリ構成・各カテゴリの説明・書式は `ClaudeCode/index.md` と各フォルダの `index.md` を参照する。作業前に一度読むこと。
- 新規ノートは `templates/claudecode-*.md`（`claudecode-feedback` / `claudecode-project` / `claudecode-reference` / `claudecode-knowledge`）のテンプレートを元に作成する。
- カテゴリ（User / Feedback / Projects / Reference / Knowledge）の判断基準は内部メモリと同じ考え方を使う。

## quiet CLI で読み書きする

vault は Quiet アプリでもトップフォルダ `obsidian_notes` として開いてあり、`quiet` コマンドで読み書きする（使い方の全体は `quiet-md` スキルと `quiet skill`）。生ファイルを直接編集しない。`quiet` はリンクの書き換え・版の保存・同時編集の検知をしてくれるため。パスは `obsidian_notes/ClaudeCode/...` の形で渡す（拡張子は省略可）。

- 重複確認: 新規作成前に `quiet find <keyword> --in obsidian_notes/ClaudeCode` や `quiet links <note>`（被リンク）で既存ノートの有無・関連ノートを確認する。
- 新規作成: `quiet new <name> --template claudecode-feedback --in obsidian_notes/ClaudeCode/Feedback` でテンプレートから作る（`.md` のまま作られる）。quiet 0.2.15 では frontmatter 内の `{{date}}` が埋まらず、`{{title}}` がテンプレート名になるため、続けて `quiet props <note> --set created=$(date +%F)` と `quiet set <note> '#1' --text <name>` で直す。`--md` に frontmatter を含めて渡すと崩れるので、frontmatter はテンプレートか `quiet props` で書く。
- 追記: `quiet outline <note>` で見出しを確かめ、`quiet insert <note> --end-of '<見出し>' --md '...'`（末尾なら `--end`）で追記する。上書き（`replace`）はしない。
- frontmatter 操作: `quiet props <note> --set <key>=<value>` / `--add tags=<tag>`。
  - タイトルを直すまでの間、そのノートの見出しはテンプレート名（例: `claudecode-feedback`）のままになる。この間に別のノートを保存すると、その中の `[[claudecode-feedback]]` が作りかけのノートへのリンクに書き換わることがある。作成直後に必ず直す。
- 既存の行の書き換え: 行内コード（`` ` ``）を含む文は `replace-text` だと `` \` `` とエスケープされる。`quiet blocks <note> --grep '<語>'` でrefを調べ、`quiet replace <note>#<ref> --md '...'` で段落ごと置き換える。書き換えた後は vault の `git diff` で意図しない変更がないか確かめる。
- 書き込みは `saved … rev OLD → NEW` が出て完了。`stale_ref` / `stale_rev` が出たら読み直してやり直す。

## いつ書くか

- 内部メモリに保存する基準を満たし、かつ他のプロジェクトでも参照する価値がある場合。
- ユーザーから明示的に「vault に残しておいて」等の指示があった場合。

## 何を書かないか

- 特定プロジェクトの実装詳細やコードから読み取れること（プロジェクト固有の内部メモリ、または当該リポジトリ内のドキュメントに任せる）。
- 一時的な作業状況や、内部メモリに書くほどでもない些細な内容。

## 事前確認

- 対象の vault ディレクトリ（`ClaudeCode/User`, `ClaudeCode/Feedback` など）が存在するか、参照するノートが実在するかを事前に確認してから書き込む。過去にこの指示が書かれた時点の構成から変わっている可能性がある。
