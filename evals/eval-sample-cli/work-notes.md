# 作業メモ

## 目的

作業メモからチェックリストを作るサンプルスキルを用意し、GitHub Copilot Evals を試す。

## 決定事項

- スキルは入力ファイルを読み、別の Markdown ファイルにチェックリストを作る。明記された担当者と優先度は保持し、未記載の情報は推測しない。
- 評価用に4項目のメモと正解チェックリストを用意する。言い換えは許容し、項目の分割・統合や追加は不一致とする。
- スキルの自動起動とチェックボックスの形式を機械的に判定し、1つの LLM judge で項目の対応と担当者・優先度の保持を別々に2値採点する。各試行は全チェックが合格した場合のみ合格とする。
- GPT-6 Luna と Claude Haiku 5.5 を同じ eval でそれぞれ3試行し、judge は GPT-6 Luna を使用する。実行モデルは Vally CLI で指定する。
- 実行用・採点用プロンプトは評価定義の隣に置いた [`checklist.eval.params.yaml`](./checklist.eval.params.yaml) の `params` で管理する。eval は `${EXECUTOR_PROMPT}` と `${JUDGE_PROMPT}` を参照し、モデル別のファイルは置かない。

## 今回の作業

- `.github/skills/eval-sample/SKILL.md` を作成した。
- [正解チェックリスト](./golden-checklist.md) を作成し、プロンプトパラメータはこの eval 専用のファイルに集約した。
- [評価定義](./checklist.eval.yaml)と[入力メモ](./fixtures/checklist/memo.md)を作成した。正解は採点時にのみ `.vally-grading/golden-checklist.md` として配置し、生成結果 `checklist.md` とともに judge の証拠に含める。
- Vally 0.22.0 で静的検証に通過した。各モデル2試行で実行したときは全4試行が合格した。各モデル3試行への変更後は静的検証のみ行った。

## CLI で実行

リポジトリのルートから [実行スクリプト](./run-checklist-eval.ps1) を呼び出す。スクリプトは `PATH` 上の Vally CLI を使う。`runs: 3` は評価定義に含まれているので、2モデルで合計6試行となる。実行には Copilot の利用枠を消費する可能性がある。3試行が完了すると、所要時間の中央値は短い順に並べた2番目の値になる。

スクリプトは実行中だけ `EVALUATE_USE_HOST_COPILOT_HOME=1` を設定し、Copilot CLI のログイン情報と保存済み設定を利用する。未ログインの場合は、先に `copilot` を起動して `/login` でサインインする。

```powershell
.\evals\eval-sample-cli\run-checklist-eval.ps1
```

## CLI 実行で生成されるファイル

**Vally CLI が保存するもの:** 既定では `vally-results/<実行日時>/` に保存する。以下は[各モデル2試行で実行した結果](../../vally-results/2026-12-08T07-12-40-081Z/)で確認した構成。

| ファイル・フォルダ | 内容 |
| --- | --- |
| `eval-results.md` | モデル別の合否、採点項目の結果、所要時間の中央値などをまとめたレポート。 |
| `results.jsonl` | 試行ごとの詳細結果と、実行全体のサマリー。 |
| `otel-spans.jsonl` | OpenTelemetry 形式の診断ログ。処理のタイミングやステータスを追うために使う。 |
| `checklist-skill/work-memo-to-checklist/<モデル>/<試行番号>/` | 各試行のログ。試行番号は `0` から始まる。 |

各試行フォルダには、Copilot セッションのイベントを記録した `events.jsonl`、モデル名・試行番号・実行状態などを記録した `metadata.json`、作業領域の差分を保存した `workspace.patch` がある。`checklist.md` を作ったのは評価対象の Copilot で、Vally はその変更を `workspace.patch` に保存した。この実行では `checklist.md` 単体は結果フォルダに保存されていない。

**PowerShell スクリプトが直接生成するもの:** なし。スクリプトは作業ディレクトリと環境変数を一時的に設定して、2モデルを指定して `vally eval` を呼び出す。終了後は元の設定に戻し、Vally の終了コードを返す。結果フォルダやファイルを書き出すのは Vally 側。

## 参考

- [Vally のパラメータ解決仕様](https://microsoft.github.io/vally/reference/cli/eval/#parameter-resolution)
- [パラメータファイルの記述例](https://jeffrey-groneberg.github.io/agent-evals-workshop/reference/vally-cheatsheet/#params)
