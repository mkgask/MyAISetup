# 決定記録: local-ai-setup-image-rocm-library-path

## メタデータ
- 作成日: 2026-11-01
- 範囲: ComfyUIとSD.NextにおけるホストROCmライブラリの可視性。

## 注記
- このファイルは追記専用の議論履歴です。
- 状態、残作業、未完了アクションなどの可変な追跡項目は追加しません。
- 未解決事項の一覧は残しません。確認が必要な場合はチャットで確認し、解決した事実を追記します。
- 事実が実装上の拘束条件になった場合は、正本であるDECISIONS.ymlへ昇格します。
- 各記録は可能な限り簡潔にします。
- 記録を明瞭に保てる場合、根拠や昇格の詳細は省略できます。

記録の境界:
- 1つの記録は一貫した決定テーマに限定します。独立した質問、コンポーネント、フォローアップが出た場合は、新しいdiscussion-idの記録を開始し、関連する場合は以前の記録を根拠として参照します。
- レビューしやすさの目安として、約10エントリまたは1,000語に達したら自然な区切りで閉じ、新しい記録を開始します。これは厳密な規則ではありません。

追記ルール:
- 既存部分を編集せず、常にファイル末尾へ追記します。
- 状態追跡や残作業の項目は追加しません。

## 記録一覧

### 記録 0001 (2026-11-01)
- 今回記録する理由: SD.Nextのインストールログでは固定版PyTorchとアプリ要件の導入は成功していますが、インストール後の `torch` import が `libroctx64.so.4` 不在で失敗しています。
- 調査結果 / トレードオフ:
  - 導入済みの `amdrocm-profiler-base10.1` パッケージは、ホストROCmの有効なライブラリディレクトリに `libroctx64.so.4` を提供します。動的リンカのキャッシュには登録されていないため、ROCmライブラリパスを受け取らないプロセスからはロードできません。
  - 既存の `wse_run_with_rocm` ヘルパーは、グローバルなシェル状態を変えずに選択済みホストROCmの `lib` ディレクトリを先頭に追加します。ROCm検出とllama.cppでは使われていますが、ComfyUIとSD.Nextのエントリポイント/GPUスモークテストでは、アプリ内Pythonやランチャーをその環境なしで実行しています。
  - 既存のSD.Next環境では `LD_LIBRARY_PATH=/opt/rocm/lib` を指定すると `torch` をimportでき、提示されたtracebackの不足ライブラリとも一致します。
  - ComfyUIとSD.Nextは固定AMD ROCm 7.2.1 PyTorch構成を共有します。vLLMは別のROCm wheel/ランタイムを使うため、今回の修正でホストROCmパスを適用すべきではありません。
  - 既存状態の契約では、導入済みSD.Next環境を維持し、再インストールや修復ではなくスモークテストを再試行します。グローバルなリンカ設定やパッケージ状態の変更は不要です。
- 現時点の結論: 検証候補は、検出したホストROCmの `lib` ディレクトリを `LD_LIBRARY_PATH` の先頭に追加し、既存値を保持したうえで、ComfyUI/SD.Nextのエントリポイント、ランチャー、GPUスモークテストを実行することです。ユーザー向け起動コマンドにも同じパスを含めます。PyTorch pin、グローバルなリンカ設定、別ランタイムのvLLMは変更しません。discussion-validationでは、対象が画像生成ランタイムに限定され、既存導入を維持する契約にも合致することを確認します。
- DECISIONS.ymlへの昇格: discussion-validation待ち。候補決定 `runtime-001-4-image-rocm-library-path` を `runtime-001-per-app-python-pytorch` の下に追加します。
- 根拠 / 参考資料（任意）: 2026-11-01付のユーザー提供SD.Nextログ、`dpkg -S libroctx64.so.4`、`ldconfig -p`、`LD_LIBRARY_PATH=/opt/rocm/lib <SD.Next venv>/bin/python -c 'import torch'`、`install.sh` 内の `wse_run_with_rocm`、`wse_smoke_image_application`、`wse_smoke_sdnext_launcher`、`wse_report_success`、`runtime-001-2-image-pytorch-pins`、`installation-001-2-existing-state`。

## 追記テンプレート（末尾にコピーして追記）

### 記録 {next-sequence} ({timestamp})
- 今回記録する理由:
- 調査結果 / トレードオフ:
- 現時点の結論:
- DECISIONS.ymlへの昇格:
- 根拠 / 参考資料（任意）:

### 記録 0002 (2026-11-01)
- 今回記録する理由: 昇格前に、提案するランタイムライブラリの扱いをインストーラーの目的と有効な決定に照らして検証します。
- 調査結果 / トレードオフ:
  - 対象を限定した広範な調査では、失敗したimport、導入済みROCmライブラリとリンカキャッシュ、既存のROCmコマンド用ヘルパー、ComfyUI/SD.Nextの起動・スモークテスト経路、ユーザー向け起動案内、vLLMの別ランタイムを確認しました。
  - 候補方針は既存のコマンド単位ROCm環境ヘルパーを再利用します。グローバルなリンカ設定やパッケージ変更を避け、既存SD.Next環境を維持したまま、再実行時は必要なホストライブラリパスでスモークテストを行います。
  - ホストROCmパスをvLLMに適用すると、別wheel/ランタイムとの境界を越えるため、vLLMは明示的に対象外とします。
- 現時点の結論: 昇格対象としてPASSです。`runtime-001-per-app-python-pytorch` の下に `runtime-001-4-image-rocm-library-path` を追加します。対象は固定画像生成PyTorch構成を使うComfyUIとSD.Nextに限定し、インストーラーのスモークテストとユーザー起動コマンドでは、検出したホストROCmの `lib` ディレクトリを `LD_LIBRARY_PATH` の先頭に追加して既存値を保持します。PyTorch pin、グローバルリンカ設定、vLLMは変更しません。
- DECISIONS.ymlへの昇格: `runtime-001-4-image-rocm-library-path` を昇格対象として検証済みです。変更しない `runtime-001-2-image-pytorch-pins` は `✅️Implementation Approved` に戻します。
- 根拠 / 参考資料（任意）: ユーザーログ、`dpkg -S libroctx64.so.4`、`ldconfig -p`、`LD_LIBRARY_PATH=/opt/rocm/lib` を指定した `torch` import、`install.sh`、`install.test.sh`、`installation-001-2-existing-state`、`runtime-002-1-vllm-stable-wheel`。

### 記録 0003 (2026-11-01)
- 今回記録する理由: 実装と実行可能な検証結果を、実装完了時の検証前に記録します。
- 調査結果 / トレードオフ:
  - ComfyUIのCLI/GPUスモークテストとSD.Nextのランチャー/GPUスモークテストは `wse_run_with_rocm` 経由で実行します。ユーザー向け起動コマンドも検出済みROCmライブラリパスを先頭に加え、既存 `LD_LIBRARY_PATH` を保持します。
  - 呼び出し元の `LD_LIBRARY_PATH` が未設定の場合に、空要素を追加しないようROCmヘルパーを修正しました。画像アプリ向けホストパスをvLLMに適用しないこともテストで確認します。
  - `bash -n install.sh install.test.sh` と `bash ./install.test.sh` が成功しました。既存SD.Next venvの `torch` importもヘルパー経由で成功しました。SD.Next UI起動や実GPU処理は実行していません。
- 現時点の結論: PyTorch pin、グローバルなリンカ設定、ユーザーのアプリ環境を変更せず、昇格済みのライブラリパス制約を実装しました。動作テスト一式と実環境でのimportは成功し、GPU実行は未検証です。
- DECISIONS.ymlへの昇格: `runtime-001-4-image-rocm-library-path` は有効な実装決定です。追加の拘束条件は見つかっていません。
- 根拠 / 参考資料（任意）: `bash -n install.sh install.test.sh`、`bash ./install.test.sh`、既存SD.Next venvに対する `wse_run_with_rocm` 経由の `torch` import、`install.sh`、`install.test.sh`。

### 記録 0004 (2026-11-01)
- 今回記録する理由: 昇格したROCmライブラリパス決定のimplementation-validationを完了します。
- 調査結果 / トレードオフ:
  - シェル構文検証、インストーラー動作テスト一式、英語/日本語両方の決定YAML解析が成功しました。
  - 有効な `/opt/rocm` prefixを使い、既存SD.Next venvの `torch` を `wse_run_with_rocm` 経由でimportできました。ComfyUI/SD.Nextへの環境適用、既存パス保持、空パス処理、ユーザー向け起動コマンド、vLLM分離もテストで確認しました。
  - システムのリンカ設定、パッケージ、アプリ環境は変更していません。実GPU処理とSD.Next UI全体の起動は未実施です。
- 現時点の結論: implementation-validation PASSです。コード、テスト、ユーザー向け案内、決定契約、日本語記録は整合しています。`runtime-001-4-image-rocm-library-path` を `✅️Implementation Approved` にします。残る不確実性はユーザー環境での実GPU/UI動作のみです。
- DECISIONS.ymlへの昇格: `runtime-001-4-image-rocm-library-path` を `✅️Implementation Approved` に確定します。
- 根拠 / 参考資料（任意）: `bash -n install.sh install.test.sh`、`bash ./install.test.sh`、決定YAML解析、`wse_run_with_rocm` 経由の実 `torch` import、`install.sh`、`install.test.sh`。
