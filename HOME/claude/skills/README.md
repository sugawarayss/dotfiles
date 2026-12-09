# SKILLs

## ユーザ呼び出し

frontmatter に `disable-model-invocation: true` が明記され、モデルからの自発呼び出しが無効化されているスキル。

- [grill-with-docs](./grill-with-docs/SKILL.md) - `grilling` と `domain-modeling` を続けて呼び、計画を質疑で詰めながら `GLOSSARY.md` とADRを書く（[mattpocock/skills](https://github.com/mattpocock/skills) の原文）。
- [improve-codebase-architecture](./improve-codebase-architecture/SKILL.md) - コードベースをスキャンして改善の機会をHTMLレポートで提示し、選択したレポートを検証する。

## モデルからも呼び出し可能

上記以外のスキル。ユーザからのトリガーフレーズに加え、モデルが状況に応じて自発的に呼び出す。

- [audit-review](./audit-review/SKILL.md) - リポジトリ全体を対象に過剰設計を検出し、削除・簡素化が必要な箇所をランク付けする。
- [codebase-design](./codebase-design/SKILL.md) - ディープモジュールを設計するための共通の規律と語彙。
- [diagnosing-bugs](./diagnosing-bugs/SKILL.md) - 深刻なバグやパフォーマンス低下に対する規律ある診断ループ。
- [domain-modeling](./domain-modeling/SKILL.md) - プロジェクトのドメインモデルを構築し、`GLOSSARY.md` とADRに書く（[mattpocock/skills](https://github.com/mattpocock/skills) の原文）。
- [extract-taste](./extract-taste/SKILL.md) - URL・画像・動画などから配色・フォント・タイプスケール・特徴的な要素を計測し、`taste/<slug>/index.html` のキャンバスに再現する（[ibelick/skills](https://github.com/ibelick/skills) から導入、MIT。`open` を使わないよう手順6のみ変更）。
- [find-skills](./find-skills/SKILL.md) - 目的に合ったAgent Skillを検索・インストールする。
- [grilling](./grilling/SKILL.md) - 計画・判断を設計ツリーとしてラウンドごとにまとめて質問し、推奨回答付きで詰める（[mattpocock/skills](https://github.com/mattpocock/skills) の原文）。
- [outdated-report](./outdated-report/SKILL.md) - `brew outdated`/`mise outdated` の更新候補について変更点を調べ、解説とアップグレード推奨度を出力する。
- [review-local](./review-local/SKILL.md) - ローカルブランチとベースブランチのdiffを正確性・バグ観点でレビューし、critにインラインコメントとして投稿する。
- [review-pr](./review-pr/SKILL.md) - プルリクエストの品質・セキュリティ・パフォーマンス・テスト・ドキュメントをレビューする。
- [shottr](./shottr/SKILL.md) - Shottr の URL スキームでスクリーンショットを撮り（保存のみ: `then=save` / 人が編集: `then=edit`）、保存された画像を読む。既存の画像やクリップボードの画像をエディタで開くこともできる。
- [security-checklist](./security-checklist/SKILL.md) - 認証・入力・シークレット・API追加時のセキュリティチェックリストと実装パターン集。
