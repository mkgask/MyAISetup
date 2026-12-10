# 判断記録: local-ai-setup-op-cli

## メタデータ
- 作成日: 2026-12-10
- 範囲: vLLMとOllamaをOpenAI互換APIでサーブするルート運用コマンド。

## 注意事項
- このファイルは追記専用の議論履歴です。
- 可変の追跡項目（ステータス、残作業、未完了のアクション項目）を追加しないでください。
- 未解決事項の一覧を残さないでください。確認が必要な場合はチャットで質問し、解決した内容を追記してください。
- 事実が実装上の拘束条件になる場合は、DECISIONS.ymlに昇格してください。
- 各項目は可能な限り簡潔にしてください。
- 項目だけで明確な場合、根拠や昇格の詳細は省略できます。

## 項目一覧

### 項目 0001 (2026-12-10)
- 今回記録する理由: ユーザーはOpenAI互換APIをサーブするため、`./op.sh serve vllm <model-id>` や `./op.sh serve ollama <model-id>` のようなルートの `op.sh` インターフェースを希望しました。
- 調査結果 / トレードオフ:
  - ルートの `DECISIONS.yml` が正規の判断一覧で、現時点で運用・サーブに関する判断はありません。対応アプリ、インストール、モデル取得、vLLM MPIの判断は実装承認済みです。
  - vLLMのインストール済み環境はプロジェクト内にあり、選択されたMPIランタイムを適用するには `local-ai-setup/activate-vllm.sh` 経由で有効化する必要があります。現在のREADMEは `vllm serve <model> --host 127.0.0.1 --port 8000` を使い、初回利用時にvLLMがHugging FaceのモデルIDをダウンロードする場合があると説明しています。
  - Ollamaはポート11434のdaemonからOpenAI互換エンドポイントを提供します。モデルはdaemon起動時に固定されず、各APIリクエストで選択されます。READMEでは実行時のモデル取得を説明しており、サーブ前に `ollama pull <model>` で指定モデルを利用可能にできます。Ollamaデータは `local-ai-setup/ollama/models` に保持します。
  - `install.sh` はモデルなしでOllama daemonの起動を検証し、プロジェクト内の起動コマンドを表示します。`install.test.sh` はシェルベースのテストスイートです。サーブ機能は実行時の操作とし、インストール動作を変更しないものとします。
  - 対象をルートCLI、モデルの取得・選択方法、ローカルAPIの待受アドレス、プロジェクト内Ollamaモデルディレクトリ、vLLMのMPI有効化、READMEの利用方法、シェルテストに限定します。インストーラーの再設計、他アプリ、外部公開、ランタイムの固定バージョン変更は対象外です。
- 現時点の結論: 候補方針は `op.sh serve <vllm|ollama> <model-id>` を追加することです。vLLMではMPI対応ヘルパーを使い、ポート8000でループバック向けOpenAI APIを起動します。Ollamaでは標準のpull機能で指定モデルを取得し、プロジェクト内モデルディレクトリを使ってdaemonを起動します。daemon起動時にモデルは固定されないため、APIクライアントも `http://127.0.0.1:11434/v1` に対する各リクエストで同じモデルIDを指定することを説明します。引数不足・未対応の引数ではusageを表示して失敗し、フォアグラウンド実行とCtrl+Cによる終了を維持します。discussion-validationでは、実行時ダウンロードが既存のモデル範囲の判断に適合するか、Ollamaがdaemon起動時にモデルを固定しない意味を明示しているか、ループバック既定値と引数仕様が対応スタックの範囲を広げず依頼を満たすかを確認します。
- DECISIONS.ymlへの昇格: discussion-validation待ち。
- 根拠 / 参照（任意）: [`DECISIONS.yml`](../../../DECISIONS.yml); [`README.md`](../../../README.md); [`install.sh`](../../../install.sh); [`install.test.sh`](../../../install.test.sh); [`activate-vllm.sh`](../../../local-ai-setup/activate-vllm.sh); [Ollama OpenAI互換性](https://docs.ollama.com/api/openai-compatibility); [`local-ai-setup-readme-usage.md`](../../../records/local-ai-setup-readme-usage.md).

## 追記テンプレート（末尾にコピーして追加）

### 項目 {次の連番} ({日時})
- 今回記録する理由:
- 調査結果 / トレードオフ:
- 現時点の結論:
- DECISIONS.ymlへの昇格:
- 根拠 / 参照（任意）:

### 項目 0002 (2026-12-10)
- 今回記録する理由: 項目0001の案にあるように、Ollamaのdaemon起動前にモデルを取得できるか確認します。
- 調査結果 / トレードオフ: インストール済みの固定版Ollama CLIは0.40.11です。`pull` コマンドはdaemonのクライアントであり、サーバーが起動していない場合は警告を出します。`serve` は `OLLAMA_HOST` と `OLLAMA_MODELS` 環境変数を受け取りますが、モデル引数はありません。単一の `serve ollama <model-id>` コマンドには、プロジェクト内daemonの起動、ローカルversionエンドポイントの準備完了待ち、そのdaemon経由での指定モデル取得、その後のdaemon維持が必要です。起動・pull・準備確認に失敗した場合は子プロセスを停止し、通常のフォアグラウンド実行ではCtrl+Cによる終了を維持します。既存のルートCLIはvLLMとOllamaに限定します。
- 現時点の結論: 候補を修正します。Ollamaサーブは `ollama serve` の単純な `exec` ではなく、daemonのライフサイクルを監督します。コマンドがAPI利用可能を報告する前に、指定モデルをプロジェクト内のストアへ明示的にpullします。OpenAI互換APIの各リクエストでもモデルを選択します。discussion-validationでは、追加されるプロセス管理とクリーンアップ要件、およびモデル取得の解釈がREADMEのユーザー操作による実行時ダウンロード例と有効なアプリ範囲に適合するかを評価します。
- DECISIONS.ymlへの昇格: discussion-validation待ち。
- 根拠 / 参照（任意）: 固定版ローカルCLIの `ollama --version`、`ollama pull --help`、`ollama serve --help`; [`README.md`](../../../README.md); [Ollama OpenAI互換性](https://docs.ollama.com/api/openai-compatibility).

### 項目 0003 (2026-12-10)
- 今回記録する理由: 元の依頼と有効な契約に対する昇格前の必須検証を完了します。
- 調査結果 / トレードオフ: 範囲を限定した調査では、プロジェクトレベルの判断一覧とスコープ解決ルール、アプリ・モデル・ランタイムの判断、関連するREADMEとモデル利用/vLLM MPI記録、ルートインストーラーの起動・スモーク動作、既存テスト、vLLM有効化ヘルパー、固定版Ollama CLIの仕様を確認しました。依頼されたインターフェースに沿って、ルートのサーブコマンドと利用説明・テストに焦点を当てます。現在のアプリ判断にある「モデルダウンロード対象外」という表現は、READMEにあるユーザー操作による実行時取得の例より広いため、新コマンドとの暗黙の矛盾を避けるよう適用範囲を明確にします。インストーラーとインストーラーのスモークテストは引き続きモデルを取得しません。サーブ操作は引数で明示されたモデルだけ取得できます。Ollama daemonは起動時にモデルを固定しないため、OpenAIクライアントは各リクエストでモデルを指定します。固定版Ollamaの `pull` はサーバーを必要とするため、監督対象のdaemonライフサイクルが必要です。ループバック待受はローカル利用を維持し、外部サーブ方針を新たに導入しません。
- 現時点の結論: 昇格可と判定します。`applications-001-supported-ai-stack` のモデル取得範囲を子判断に分離し、インストーラー/セットアップのスモークテストではモデルを取得せず、ユーザーが明示的に呼び出す操作ではアプリ標準の方法で要求モデルだけ取得できるようにします。`Operations` に `op.sh serve <vllm|ollama> <model-id>` の判断を追加し、プロジェクトルート基準のパス、ループバック既定値（vLLMはポート8000、Ollamaは11434）、MPI対応vLLM有効化、Ollamaのプロジェクト内ストレージとdaemonの起動・準備確認・pull・クリーンアップ、APIエンドポイントとモデル選択の説明、usage/エラー動作を規定します。既存のアプリ固定版、インストールフロー、スモークテスト、対応アプリ一覧は変更しません。方向性に未解決点はありません。
- DECISIONS.ymlへの昇格: 昇格検証済み -> `applications-001-supported-ai-stack`、新規子判断 `applications-001-3-user-directed-model-downloads`、新規 `operations-001-openai-api-serving`。
- 根拠 / 参照（任意）: [`DECISIONS.yml`](../../../DECISIONS.yml); [`README.md`](../../../README.md); [`install.sh`](../../../install.sh); [`install.test.sh`](../../../install.test.sh); [`activate-vllm.sh`](../../../local-ai-setup/activate-vllm.sh); 固定版Ollama CLIのhelp出力; [Ollama OpenAI互換性](https://docs.ollama.com/api/openai-compatibility); [`local-ai-setup-readme-usage.md`](../../../records/local-ai-setup-readme-usage.md); [`local-ai-setup-vllm-mpi-runtime.md`](../../../records/local-ai-setup-vllm-mpi-runtime.md).

### 項目 0004 (2026-12-10)
- 今回記録する理由: 昇格済みのサーブ契約に対する実装と決定的な検証結果を記録します。
- 調査結果 / トレードオフ: ルートの `op.sh` は自身の配置場所からアプリパスを解決し、MPI対応vLLMヘルパーを使ってループバック限定APIを起動します。また、プロジェクト内Ollama daemonの準備確認、要求モデルのpull、フォアグラウンド実行、終了処理を監督します。`op.test.sh` は隔離したstubを使い、引数エラー、vLLMの有効化/引数、Ollamaのモデル保存先とpull対象、中断時の終了、準備確認/pull失敗時の終了を検証します。READMEには両エンドポイントとOllamaのリクエストごとのモデル指定を記載しました。`bash -n op.sh op.test.sh` と `bash op.test.sh` は成功しました。実モデルのダウンロードと推論は行っていません。環境にShellCheckはありません。
- 現時点の結論: 変更した成果物は昇格済み契約に一致しています。`applications-001-supported-ai-stack`、`applications-001-3-user-directed-model-downloads`、`operations-001-openai-api-serving` を `✅️Implementation Approved` にします。実装上のブロッカーはありません。実機・実モデルでの推論は未検証であり、このCLI契約テストの範囲外です。
- DECISIONS.ymlへの昇格: 影響する3つの判断を実装承認済みとして確定します。
- 根拠 / 参照（任意）: [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh); [`README.md`](../../../README.md); `bash -n op.sh op.test.sh`; `bash op.test.sh`.

### 項目 0005 (2026-12-10)
- 今回記録する理由: 最終レビューでモデルpull前のローカルdaemon競合リスクを発見しました。
- 調査結果 / トレードオフ: 別のOllama APIがすでに `127.0.0.1:11434` で応答していると、クライアント側の `ollama pull` がプロジェクト内プロセスやモデルストアではなく、管理対象外のdaemonに接続する可能性があります。ランチャーはプロジェクト内モデルデータを作成したりpullを実行したりする前に、この操作を拒否する必要があります。これは承認済みのローカル限定サーブ動作の明確化であり、範囲の拡張ではありません。
- 現時点の結論: `operations-001-openai-api-serving` に応答中の既存Ollama APIを拒否する条件を加え、新しい回帰テストと最終検査が通るまで影響する判断を `⚠️Implementing` のままとします。
- DECISIONS.ymlへの昇格: 既存判断を更新 -> `operations-001-openai-api-serving`。
- 根拠 / 参照（任意）: 固定版Ollama CLIの接続先選択動作; [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh).

### 項目 0006 (2026-12-10)
- 今回記録する理由: daemon競合ガードを検証し、回帰テストの成功後に実装を完了します。
- 調査結果 / トレードオフ: ランチャーはプロジェクト内モデルディレクトリの作成やdaemon起動より前に、ループバックのOllama versionエンドポイントを確認します。新しいテストで、既存APIが拒否されpullを受けないことを確認しました。`bash -n op.sh op.test.sh`、`bash op.test.sh` 全体、両方の判断YAML解析、VS Code診断、`git diff --check` は成功しました。ShellCheckは利用できず、実モデル推論は実行していません。
- 現時点の結論: 実装は更新後のサーブ契約を満たします。`applications-001-3-user-directed-model-downloads` と `operations-001-openai-api-serving` を `✅️Implementation Approved` にします。親の対応スタック判断も実装承認済みのままです。対象範囲にブロッカーはありません。
- DECISIONS.ymlへの昇格: 影響する子判断と運用判断を実装承認済みとして確定します。
- 根拠 / 参照（任意）: [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh); `bash -n op.sh op.test.sh`; `bash op.test.sh`; RubyによるYAML解析; `git diff --check`.

### 項目 0007 (2026-12-11)
- 今回記録する理由: ユーザーはルート運用コマンドのメッセージを視覚的に分類しつつ、ログレベルやログ機構は追加しないよう依頼しました。
- 調査結果 / トレードオフ: 現在の `op.sh` の `printf` は開始/進捗/成功を装飾なしで表示し、失敗は `Error:` と表示します。出力先はすでに失敗がstderr、通常の進捗がstdoutに分かれています。対象はランチャーのメッセージとシェルテストのみです。`.docs/PRINCIPLES.md` にはプロジェクトのログ動作が定義されていますが、今回の依頼はログに関するものではないため、その方針を変更せず、ログファイルやログ抽象化を追加しません。現状、非致命的な警告条件はないため、警告表示のためだけに条件を新設しません。
- 現時点の結論: 候補となる表示契約は、stderrに赤色の `❌️ERROR` と黄色の `⚠️WARNING`、stdoutに緑色の `✅️SUCCESS` と、絵文字も色も付けない `INFO` を表示することです。ANSI色は端末への出力時のみ使い、リダイレクト時は装飾しません。メッセージの意味とstdout/stderrの振り分けは維持し、ログ概念や新しい警告条件を追加しません。discussion-validationでは表示だけの変更に収まっていること、端末の色付き出力とリダイレクト時のプレーン出力をテストすることを確認します。
- DECISIONS.ymlへの昇格: discussion-validation待ち -> `operations-001-openai-api-serving` のみ更新。
- 根拠 / 参照（任意）: ユーザー依頼; [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh); [`.docs/PRINCIPLES.md`](../../../.docs/PRINCIPLES.md).

### 項目 0008 (2026-12-11)
- 今回記録する理由: 昇格前に、提案された出力変更をユーザー依頼と有効な運用契約に照らして検証します。
- 調査結果 / トレードオフ: 調査対象として `op.sh` のユーザー向け `printf` 全件、専用テスト、現在の `operations-001-openai-api-serving` 契約、リポジトリのログ方針を確認しました。他の動作や出力面は依頼されていないため、メッセージラベル、ANSI色の選択、stdout/stderr維持に対象を絞ることは妥当です。リダイレクト先でANSI色を無効にするとスクリプト向け出力が安定し、`NO_COLOR` の尊重は端末利用者の設定も維持できます。ログ方針は変更せず、既存の警告条件もありません。
- 現時点の結論: PASS。`operations-001-openai-api-serving` のみ更新し、stderrには赤色の `❌️ERROR` と黄色の `⚠️WARNING`、stdoutには緑色の `✅️SUCCESS` と装飾なしの `INFO` を表示します。色は端末出力時のみ使い、`NO_COLOR` 設定時は抑止します。メッセージの意味と出力先を維持します。ログ機構、ログレベル、ログファイル、警告条件は追加しません。受け入れ確認では、TTY上のANSI色、リダイレクト時のプレーンラベル、出力先の維持をシェルテストで確認します。
- DECISIONS.ymlへの昇格: 昇格検証済み -> `operations-001-openai-api-serving` のみ。
- 根拠 / 参照（任意）: ユーザー依頼; 有効な [`DECISIONS.yml`](../../../DECISIONS.yml); [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh); [`.docs/PRINCIPLES.md`](../../../.docs/PRINCIPLES.md).

### 項目 0009 (2026-12-11)
- 今回記録する理由: 承認済みの表示専用出力契約に対する実装結果を記録します。
- 調査結果 / トレードオフ: `op.sh` はERROR/WARNING/SUCCESSに指定ラベルを付け、`NO_COLOR` 未設定時でもTTY出力に限って赤/黄/緑のANSI色を使います。INFOは絵文字も色もないプレーンテキストです。既存のstdout/stderr振り分けとメッセージの意味を維持し、新しい警告条件やログ機構は追加していません。`op.test.sh` はリダイレクト出力と疑似TTYで4種類の表示、`NO_COLOR`、vLLM/Ollamaの実際の進捗・準備完了・pull失敗経路を検証します。`bash -n op.sh op.test.sh` と `bash op.test.sh` は成功しました。
- 現時点の結論: 実装は表示契約に一致しています。`operations-001-openai-api-serving` を `✅️Implementation Approved` にします。依頼された表示変更の範囲に残るリスクはありません。
- DECISIONS.ymlへの昇格: `operations-001-openai-api-serving` を実装承認済みとして確定します。
- 根拠 / 参照（任意）: [`op.sh`](../../../op.sh); [`op.test.sh`](../../../op.test.sh); `bash -n op.sh op.test.sh`; `bash op.test.sh`.
