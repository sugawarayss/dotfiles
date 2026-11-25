---
name: shottr
description: >
  macOS の Shottr を URL スキーム（`shottr://`）で呼び出してスクリーンショットを撮り、保存された画像を読み取ります。
  人が Shottr のエディタで装飾・編集したい場合は `then=edit`、保存だけでよい場合は `then=save` で撮影します。
  既存の画像ファイルやクリップボードの画像を Shottr のエディタで開いて、人に編集してもらうこともできます。
  ユーザーが「スクショ撮って」「画面を撮影して」「Shottrで撮って」「撮って編集したい」「この画像をShottrで開いて」
  「クリップボードの画像を編集したい」「shottr」「/shottr」と入力した場合や、画面の見た目を確認する必要がある場合に使用します。
allowed-tools: Bash(open "shottr://*) Bash(open -a Shottr:*) Bash(defaults read cc.ffitch.shottr:*) Bash(ls -t:*)
user-invocable: true
argument-hint: "<area|repeat|window|fullscreen|scrolling> [save|edit] | open <path> | clipboard | file"
---

Shottr の URL スキームで撮影し、保存先フォルダに出力された PNG を `Read` で読む。

## 0. 引数

`/shottr <範囲> [モード]` の形で受け取る（例: `/shottr window`、`/shottr fullscreen edit`）。

- 第1引数 `<範囲>`: `area` / `repeat` / `window` / `fullscreen` / `scrolling` / `scrolling-reverse`。指定があれば 2 の確認を省く。
- 第2引数 `[モード]`: `save`（省略時の既定）/ `edit`。
- 第1引数が `open` / `clipboard` / `file` なら撮影ではなく画像の読み込みなので、「5. 既存の画像をエディタで開く」に進む（`open` は第2引数に画像のパスを取る）。
- ユーザーが `/shottr` を引数なしで実行した場合は、撮影せずに次の使い方だけを表示して終わる。
- 言葉での依頼（「スクショ撮って」など）からモデルがこのスキルを呼んだ場合、または引数が上記以外の値の場合は、2 の `AskUserQuestion` で範囲を確認する（モードは 1 のとおり依頼文から判断し、不明なら `save`）。

使い方は次の Markdown をそのまま表示する（コードブロックに入れない）。

> **撮影する** — `/shottr <範囲> [save|edit]`（モードを省略すると `save`）
>
> | 範囲 | 撮るもの |
> | --- | --- |
> | `area` | ドラッグで選んだ範囲 |
> | `repeat` | 前回と同じ位置・大きさ |
> | `window` | 選んだウィンドウ |
> | `fullscreen` | 画面全体 |
> | `scrolling` | スクロールしながら縦に長く |
> | `scrolling-reverse` | 上方向にスクロールしながら |
>
> | モード | 撮影後 |
> |---|---|
> | `save` | そのまま保存する |
> | `edit` | エディタで開く。編集して ⌘S で保存する |
>
> **画像を開いて編集する**
>
> | コマンド | 開くもの |
> | --- | --- |
> | `/shottr open <path>` | 指定した画像ファイル |
> | `/shottr clipboard` | クリップボードの画像 |
> | `/shottr file` | ファイル選択ダイアログで選んだ画像 |
>
> 例: `/shottr window` ／ `/shottr fullscreen edit` ／ `/shottr open ~/SCREENSHOTS/a.png`

公式ドキュメント: https://shottr.cc/kb/urlschemes （Shottr v1.8 以降。2026-11-25 に v1.10.0 で `fullscreen` / `area` / `window` / `repeat` / `scrolling` の `then=save` と、`fullscreen` / `window` の `then=edit`（エディタでの装飾が保存画像に入る）、`open -a Shottr <path>` / `load/file` / `load/clipboard` で画像がエディタに開くことを確認）

## 1. モードを決める

| ユーザーの意図 | `then` | 保存されるタイミング |
| --- | --- | --- |
| 保存だけでよい（既定） | `save` | 撮影直後に自動保存 |
| 人が矢印・文字・モザイクなどで編集したい | `edit` | ユーザーがエディタで保存（⌘S）したとき |

Shottr の装飾は URL から指定できない。エージェントが装飾を自動で描くことはせず、編集は `edit` で人に任せる。

## 2. 撮影範囲をユーザーに確認する

撮影範囲は推測で決めず、**撮影前に必ず `AskUserQuestion` でユーザーに選んでもらう**。引数で範囲が指定された場合と、依頼文で範囲が明示されている場合（例:「全画面で撮って」）だけ確認を省く。

| 選択肢（label）/ 引数 | URL のパス | 範囲 |
| --- | --- | --- |
| `area` | `grab/area` | ユーザーがドラッグで範囲を選ぶ |
| `repeat` | `grab/repeat` | 前回と同じ画面上の位置・大きさで撮り直す（ユーザー操作なしで即保存。area に限らず直前の window 撮影の範囲も繰り返す）。ウィンドウを追いかけるのではなく座標を繰り返すので、その位置に今ある別のウィンドウやダイアログが写る。選択肢には出さず、`area` の description で「前回と同じ範囲なら Other に repeat と入力」と案内する |
| `window` | `grab/window` | ユーザーがウィンドウを選ぶ |
| `fullscreen` | `grab/fullscreen` | 全画面。他のアプリ・チャット・通知など画面に出ているものがすべて写る旨を description に書く |
| `scrolling` | `grab/scrolling` | スクロールキャプチャ |
| `scrolling-reverse` | `grab/scrolling/reverse` | 上方向のスクロールキャプチャ。引数でのみ指定でき、選択肢には出さない |

`AskUserQuestion` の選択肢は 4 つまでなので、上の `area` / `window` / `fullscreen` / `scrolling` を並べる。

## 3. 撮影する

保存先を設定から読み、撮影前の最新ファイルを控えてから呼び出す。URL の `?` を zsh がグロブとして解釈しないよう、必ず `"` で囲む。

```bash
defaults read cc.ffitch.shottr defaultFolder       # 保存先（例: ~/SCREENSHOTS）
ls -t <保存先> | awk 'NR==1'                        # 撮影前の最新ファイル
open "shottr://grab/area?then=save"
```

- 初回は Shottr が deep link を有効にするか確認するダイアログを出す。ユーザーに許可してもらう（設定の Advanced → URL Scheme API でも有効化できる）。
- `open` が権限で拒否された場合は、同じコマンドをユーザーに `! open "shottr://..."` で実行してもらう。settings.json の `deny` に `Bash(open *)` があると、`allow` に `Bash(open "shottr://*)` を足しても deny が優先されて通らない。

## 4. 保存された画像を読む

- `save`: `area`/`window` はユーザーの操作待ちになるため、次のループを Bash の `run_in_background` で実行し、最新ファイルが撮影前と変わるまで待つ（2 分でタイムアウト）。`fd --newer` は日時しか受け付けずファイルを基準にできないので使わない。

  ```bash
  d=<保存先>; before=<撮影前の最新ファイル名>
  for i in $(seq 120); do f=$(ls -t "$d" | awk 'NR==1'); [ "$f" != "$before" ] && { echo "NEW $d/$f"; exit 0; }; sleep 1; done; echo TIMEOUT
  ```

  撮影を中断して撮り直すときは、前の待機ループを `TaskStop` で止めてから次を始める（残っていると次の撮影の画像を拾ってしまう）。

- `edit`: ユーザーが編集して保存するまで終わりが分からない。「保存したら教えてください」と伝え、報告を受けてから確認する。

`scrolling` の画像は縦に非常に長く（例: 1265x16181）、そのまま `Read` すると縮小されて文字が読めない。`sips -g pixelHeight` で高さを確かめ、2000px を超えるなら scratchpad に 2000px ごとに分割してから順に `Read` する（`sips -c` は `--cropOffset` を無視して中央を切り出すので使わない）。追従するサイドバーなどは繋ぎ目ごとに重複して写る。

```bash
uv run -q --with pillow python -I -c '
import sys; from PIL import Image
src, out, h = sys.argv[1], sys.argv[2], 2000
im = Image.open(src)
for i, y in enumerate(range(0, im.height, h)):
    im.crop((0, y, im.width, min(y + h, im.height))).save(f"{out}/chunk-{i:02d}.png"); print(f"{out}/chunk-{i:02d}.png")
' <画像> <scratchpad>
```

新しいファイルを見つけたら `Read` で画像を開き、ファイルの絶対パスとあわせて内容をユーザーに伝える。新しいファイルが無ければ、撮影がキャンセルされたか保存されていないと伝える（勝手に撮り直さない）。

## 5. 既存の画像をエディタで開く

撮影済みの画像を Shottr のエディタで開き、人に編集してもらう。3 と同じく、開く前に保存先の最新ファイルを控えておく。

| 引数 | コマンド | 動作 |
| --- | --- | --- |
| `open <path>` | `open -a Shottr "<path>"` | 指定した画像をエディタで開く。エージェントがファイルを決めるときはこれを使う（Shottr は PNG / JPEG / GIF のエディタとして登録されている） |
| `clipboard` | `open "shottr://load/clipboard"` | クリップボードの画像をエディタで開く |
| `file` | `open "shottr://load/file"` | ファイル選択ダイアログを出し、人が選んだ画像を開く。Shottr はサンドボックス内で動くため URL でパスを渡せない |

- `then` は公式には `/grab/` 系だけのパラメータなので付けない。保存は人がエディタで ⌘S する。4 の `edit` と同じく「保存したら教えてください」と伝え、報告を受けたら保存先の新しいファイルを `Read` する。
- `load/clipboard` は保存時、元の画像とは別に保存先へ新しいファイル（`SCR-...png`）として書き出される。
- クリップボードに画像を入れたいときは `open "shottr://grab/<範囲>?then=copy"` で撮影してコピーできる。ただしユーザーのクリップボードを上書きするので、先に断る。
