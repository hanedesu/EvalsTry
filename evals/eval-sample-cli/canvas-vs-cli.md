# GitHub Copilot Evals: Canvas と CLI の比較

確認日: 2026-12-10

## 比較の前提

ここでの Canvas は VS Code の GitHub Copilot Evals 画面、CLI は今回使用した **Vally CLI 0.22.0 の `vally eval`** を指す。Copilot のチャットコマンド `/eval run` と、ターミナルからの `vally eval` は別の実行経路。

Canvas の対応範囲は拡張機能や実行環境のバージョンに依存する。以下では、今回確認できた挙動と公式ドキュメントの記載を区別する。「操作を確認できなかった」は「製品として不可能」を意味しない。

## 比較表

| 観点 | Canvas から実行 | Vally CLI から実行 |
| --- | --- | --- |
| 主な操作 | 画面で eval を選び、実行計画を確認して Run eval。対応環境では Run suite も利用できる。 | ターミナルで `vally eval`。引数をスクリプトに保存して繰り返せる。 |
| 向いている用途 | 対話的に評価を選び、計画や結果を画面で確認する。 | 同じ評価を複数モデルで実行する、条件を明示して反復する、スクリプトに組み込む。 |
| 実行モデル | 今回の Canvas では、同じ定義のモデルを実行時に上書きする操作や、複数モデルをまとめて指定する操作を確認できなかった。 | `--model` で上書き可能。カンマ区切りで複数モデルを指定でき、評価定義を複製せずに済む。 |
| 試行回数 | 公式資料では複数試行は full-engine 実行の対象。対応環境では実際の試行数を計画で確認する。今回の定義を Canvas で実行できるかは未検証。 | `defaults.runs` または `--runs`。今回の定義は各モデル3試行、2モデルで計6試行。 |
| LLM judge | 公式資料では prompt/panel judge も full-engine 実行の対象。今回の2観点の採点は Canvas では未検証。 | 今回は `defaults.judge_model: gpt-6-luna` と1つの prompt grader で2観点を個別採点し、実行済み。 |
| プロンプトの別ファイル管理 | `${...}` を含む定義の対応は、使用する実行経路の準備・検証で確認が必要。今回の構成は Canvas では未検証。 | 対応する `*.eval.params.yaml` から `${...}` を展開。今回の実行用・採点用プロンプトは共通の1ファイル。 |
| 並列数などの指定 | 画面や実行計画が公開する設定の範囲。CLI の全オプションを指定できるとは限らない。 | `--workers`、`--timeout`、`--output-dir` などを明示できる。今回のスクリプトは並列数を上書きしていない。 |
| 認証 | 選択された実行環境の認証設定に依存。VS Code にログイン済みというだけで、別の実行プロセスも認証済みとは限らない。 | 今回は Copilot CLI のログインを利用。スクリプトが実行中だけ `EVALUATE_USE_HOST_COPILOT_HOME=1` を設定し、終了後に元へ戻す。 |
| 実行前の確認 | 公式資料では、実行計画とコスト・ツールなどの影響を確認し、ホストの承認設定に従って実行する。 | ユーザーがターミナルで直接実行する場合、Canvas の計画確認画面は経由しない。今回のスクリプト自体には確認画面や費用上限はない。 |
| 結果の閲覧 | 保存結果の画面で期待結果、実際の出力、チェック結果などを確認する。 | コンソールの概要と、Markdown・JSONL・試行ログを確認する。Vally の `serve` による別の Web ダッシュボード/API もある。 |
| 結果の相互利用 | 外部の Vally CLI 結果がそのまま Canvas の履歴や比較画面に出ることは、今回確認していない。 | ファイルを保存できるが、それだけで Canvas の保存結果形式との互換性を保証しない。 |
| 平均値・中央値 | 表示内容は Canvas とその実行環境に依存。今回、Canvas の集計表示は未検証。 | 今回の Markdown は時間・トークン数・ターン数・ツール呼び出し数の中央値。Results API には平均時間 `meanDurationMs` や grader ごとの平均スコア `meanScore` がある。 |
| 安全性・費用 | GUI だから無条件に隔離されるわけではない。公式資料では full-engine は OS/ネットワークのサンドボックスではなく、総費用も上限保証されない。 | 今回のローカル実行も OS/ネットワークの隔離を保証しない。評価対象と judge の両方が利用枠を消費し得る。 |
| 自動化 | 手動確認に向く。CI 連携は別途設定する。 | スクリプトや CI に組み込みやすい。ただし認証・結果保存・失敗判定を設計する必要がある。 |

## 今回 CLI を選んだ理由

優先したのは次の条件。

1. 評価定義とプロンプトをモデル別に複製しない。
2. GPT-6 Luna と Claude Haiku 5.5 に同じ指示・採点条件を使う。
3. 1回の操作で両モデルを同じ回数実行する。

Vally CLI は `--model 'gpt-6-luna,claude-haiku-5.5'` でこれを満たせた。一方、当時の Canvas では同じモデル指定操作を確認できなかったため、CLI を選択した。**複数試行や LLM judge が Canvas では一律に使えない、という理由ではない。**

現在の構成は以下。

| 設定 | 保存場所 |
| --- | --- |
| 共通の評価・各モデル3試行・judge のモデル | [checklist.eval.yaml](./checklist.eval.yaml) |
| 共通の実行用・採点用プロンプト | [checklist.eval.params.yaml](./checklist.eval.params.yaml) |
| 実行する2モデル・認証用環境変数の一時設定 | [run-checklist-eval.ps1](./run-checklist-eval.ps1) |

## 選び方

- **今回と同じ2モデルの反復評価を続けるなら CLI**。既存スクリプトを使え、条件もファイルで追える。
- **1つのモデル設定を画面で選んで評価・確認したいなら Canvas**。今回の定義を使う場合は、複数試行・judge・パラメータの解決が実行計画に反映されることを確認する。
- CLI で実行し Canvas で閲覧する併用を前提にするなら、先に結果形式と取り込み可否を確認する。Vally の Web ダッシュボードは Canvas とは別物。

CI 化する場合は終了コードにも注意する。Vally の現行公式資料では、通常の採点不合格を終了コード `1` にするには `--require-pass` が必要。今回のスクリプトにはこの指定がないため、終了コードだけを合格判定に使わない。採用時にはインストール済みバージョンの仕様も確認する。

## 情報源と確認範囲

- [GitHub Copilot Evals: Run](https://github.github.io/evals/workflows/run/): Canvas の実行・計画確認・停止。
- [GitHub Copilot Evals: Understand results](https://github.github.io/evals/reference/evidence/): full-engine での複数試行・judge・パラメータ、結果と比較の制約。
- [Vally CLI: eval](https://microsoft.github.io/vally/reference/cli/eval/): 複数モデル、試行回数、並列数、出力、終了コード。
- [Vally Results API](https://microsoft.github.io/vally/reference/results-api/): 平均時間・平均スコア。
- [今回の実行レポート](../../vally-results/2026-12-08T07-20-35-891Z/eval-results.md): モデル別3試行の結果と中央値の表示。

公式サイトは更新されるため、インストール済みバージョンと一致するとは限らない。この比較の作成に伴う評価の再実行や、Canvas での新たな動作検証は行っていない。
