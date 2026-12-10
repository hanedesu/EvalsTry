# Copilot CLI ローカルサンドボックスの検証メモ

## 検討のきっかけ

[Vally CLI の評価定義](../eval-sample-cli/checklist.eval.yaml)には課題と採点基準が同じ YAML にある。評価対象の Copilot が採点基準や正解まで参照すると、課題と入力メモだけで解けたかを判断できない。そこで、まず試行時に何が渡るかを確認した。

## 評価対象の Copilot に渡る情報

今回の Vally ローカル実行では、**試行ごとに元リポジトリとは別の一時フォルダ**が作業ディレクトリになる。[保存済みの試行ログ](../../vally-results/2026-12-08T07-20-35-891Z/checklist-skill/work-memo-to-checklist/gpt-6-luna/0/events.jsonl)の `session.start` では `cwd` が `vally-eval-trial-*` の一時フォルダを指し、`user.message` には「メモを読んでチェックリストを保存する」という課題だけが記録されている。

| 情報 | 今回の評価対象への渡り方 |
| --- | --- |
| `stimuli[].prompt` | `${EXECUTOR_PROMPT}` を展開した作業指示がユーザーメッセージとして渡る。 |
| `agent_environment` の入力メモとスキル | 試行用フォルダに配置され、評価対象が読み取れる。 |
| 評価定義 YAML 全体、`rubric`、`graders`、`${JUDGE_PROMPT}` | Vally が評価の実行・採点に使う。評価対象への課題メッセージや配置ファイルとしては渡さない。 |
| `grading_environment` の正解チェックリスト | 評価対象の実行後、採点用に作った作業フォルダのコピーにだけ追加される。 |

同じ YAML に `stimuli` と採点設定があっても、**通常の受け渡しで評価対象が採点基準や正解を直接参照する可能性は低い**。ただし、別フォルダで動くこと自体はアクセス制限ではない。評価対象のツールから元リポジトリや過去の結果を読める環境なら、別経路で参照できる余地がある。上記ログは作業場所と課題メッセージの証拠であり、その別経路が遮断されていた証拠ではない。

根拠: [今回の評価定義](../eval-sample-cli/checklist.eval.yaml)と [Vally の `grading_environment` 仕様](https://microsoft.github.io/vally/reference/eval-spec/#grading_environment)。

## 今回の検討と確認結果

通常の受け渡しでは採点情報が渡らない一方、元リポジトリを別経路で読める可能性は残る。そこで、試行用フォルダの入力は読めるまま、元リポジトリの採点基準・正解・過去の結果へのアクセスを制限する方法を検討した。

| 方式 | 確認できたこと・判断 |
| --- | --- |
| Vally の Docker バックエンド | Vally 0.22.0 は対応しており、評価対象と採点を別々のコンテナで動かせる。現 PC では Docker が見つからず、インストールも禁止されているため、今回は採用しない。 |
| Copilot CLI のローカルサンドボックス | 現 PC は Windows 11 23H2（ビルド 22631）で、公式の対応要件を満たさない。対応する別 PC での検証候補。Vally 経由で有効になることは未確認。 |

次の検証では、対応する別 PC で **Vally → Copilot SDK → 評価対象の Copilot** という経路にもサンドボックスポリシーが適用されるかを確認する。

## 別 PC での確認手順

1. **OS とツールを確認する。** [公式の対応要件](https://docs.github.com/copilot/how-tos/cloud-and-local-sandboxes/using-local-sandboxing)に合うことを確認し、OS ビルド・Copilot CLI・Vally のバージョンを控える。調査時点の Windows 要件は、対応する ProcessContainer を備えた Windows 11 25H2（KB5124010 以降）または 26H1（KB5124006 以降）。
2. **対話型の Copilot CLI でポリシーを確認する。** `/sandbox enable` で有効化し、`/sandbox` のポリシー表示を確認する。[設定手順](https://docs.github.com/en/copilot/how-tos/cloud-and-local-sandboxes/configuring-local-sandbox-settings)を参照し、試行用フォルダの読み書きは許可しつつ、元リポジトリや過去の結果の読み取りを遮断する。検証中はサンドボックスを迂回する承認を行わない。
3. **Vally 経由でも確認する。** [既存の起動スクリプト](../eval-sample-cli/run-checklist-eval.ps1)は `EVALUATE_USE_HOST_COPILOT_HOME=1` でホスト側のログインと保存設定を利用する。ただし、対話型 CLI で有効でも、Vally が起動する SDK セッションで同じポリシーが適用されるとは限らない。無害な確認用ファイルを試行内と元リポジトリ側に置き、Vally 経由で、試行内では読み書きができ、元リポジトリ側では読み取りが拒否されることを確認する。シェルと組み込みのファイル読み取りツールは両方確認する。組み込みツールは OS のサンドボックスではなく、ツール自身がポリシーを確認するため。
4. **隔離を確認できたら、既存の評価を実行する。** 共通の評価定義と採点条件は変更せず、GPT-6 Luna と Claude Haiku 5.5 を各3試行、judge は GPT-6 Luna とする。評価合否と隔離の確認結果は別々に記録する。確認用ファイルを読めた場合や、読み取りが拒否された証拠が取れなかった場合は、評価が合格しても隔離済みとは扱わない。

## 結果の保存先

このフォルダをサンドボックス検証の記録用とする。別 PC で実行するときは、リポジトリルートを基準に Vally CLI の `--output-dir .\evals\eval-sample-cli-sandbox\results` を指定すると、配下に実行日時別の結果を保存できる。既存の PowerShell スクリプトはこのオプションを転送しないので、保存先を指定する場合は Vally CLI に直接渡す。

結果と一緒に、OS・ツールのバージョン、実効ポリシー、シェルと組み込みツールそれぞれの確認結果を記録する。生ログには会話やローカルパスが含まれ得るため、共有・コミット前に内容を確認する。

現時点では、別 PC での動作検証・評価実行はまだ行っていない。
