# 決定記録: local-ai-setup-implementation

## メタデータ
- 作成日: 2026-10-27
- 範囲: ローカルAIセットアップインストーラーの実装用バージョン固定と事前検査制約。

## 注記
- このファイルは追記専用の議論履歴です。
- 可変の追跡情報（ステータス、残作業、未処理アクション）は追加しません。
- 未解決の質問一覧は残しません。確認が必要な場合はチャットで質問し、解決した事実を追記します。
- 実装を拘束する事実は DECISIONS.yml に昇格します。
- 各記録は可能な限り簡潔にします。
- 根拠や昇格の詳細情報は、明確さを損なわない範囲で省略できます。

記録の境界:
- ひとつの記録は、まとまりのある一つの決定テーマに限定します。独立した質問、コンポーネント、後続作業が生じた場合は、無関係な履歴を継ぎ足さず、新しい `discussion-id` で記録を開始します。前の記録を継続する場合は、新しい記録の `Evidence / references` に記載します。
- レビューしやすさの目安として、記録が約10件または1,000語に達した場合は自然な区切りで閉じ、新しい `discussion-id` の記録へ続けます。これは厳密な制限ではなく、次の同テーマの記録が簡潔でレビュー可能な場合に限り継続します。

追記ルール:
- 末尾にのみ追記し、既存の記述は編集しません。
- ステータスや残作業の追跡情報は追加しません。

## 記録一覧

### 記録 0001 (2026-10-27)
- 今回記録する理由: 初期決定が承認され、実装が依頼されました。コードを変更する前に、現在のベンダー資料とプロジェクト資料に照らして正確なランタイムの固定版とカーネル要件不足時の動作を確定する必要がありました。
- 調査結果 / トレードオフ:
  - 限定した調査では、ホストOS/カーネル/ROCmの境界、5つすべてのアプリとインストール方法、Python管理、既存のインストーラー/テストのスケルトン、プロジェクトのログ要件を確認しました。前段の議論は `records/local-ai-setup-baseline.md` にあります。
  - AMDのROCm 10.1.0互換表では、Ryzen AI Max+ 395（`gfx1151`）はUbuntu 24.04.5のHWEカーネル7.0およびインボックスカーネルドライバーでサポートされています。Ubuntu 24.04のリポジトリには `amdrocm10.1-gfx1151=10.1.0-3` と `amdrocm-core-dev10.1-gfx1151=10.1.0-3` があります。カーネルが要件を満たさない場合は事前検査で停止し、カーネルの導入も再起動もしない方針をユーザーが確認しました。
  - アプリの候補ピンは、llama.cpp v0.7.0（`620d2225cc436ab0b001e3200e590e3b286ef9ab`）、AMDアーカイブのSHA-256 `0e45493c905b781108cdce1986dfcdb629b29c829f326ded12fc4abde1299d8e` を検証するOllama v0.40.11、ComfyUI v0.43.0（`426f5eea52a7ece1dd599fff4cb6cd1f352ddd24`）、SD.Next（`936d0d84b8f72c4467f5b100b3f0970643c0d78d`）です。
  - vLLM v0.32.0のリリースタグはコミット `5df63a7203cdb9328d824a27b682e77c7b9928be` を指し、リリースwheel一覧にはCPython 3.12向けの `vllm-0.32.0+rocm723` があります。対応するROCmビルドにはPyTorch `2.13.0+git733fca1`、Triton `3.8.0+git669b31ac`、torchvision `0.28.0+8fb8771` が用意されています。これはコミット固定のリリースwheelであり、未固定nightlyではないため、現時点ではソースビルドでなくwheelを使う候補です。
  - PythonアプリにはPython 3.12.16を候補とします。ComfyUIとSD.NextはAMDのROCm 7.2.1 wheel（torch `2.9.1+rocm7.2.1.lw.gitff65f5bc`、torchvision `0.24.0+rocm7.2.1.gitb919bd0c`、Triton `3.5.1+rocm7.2.1.gita272dfa8`、torchaudio `2.9.0+rocm7.2.1.gite3c6ee2b`）を使います。このアプリ別ユーザー空間ランタイムは既存のベースラインで許容されており、ホストROCmの固定版は変えません。
  - ユーザーは今回の段階ではルートの `install.sh` 1ファイルに実装をまとめるよう依頼しています。アプリと環境は実行元プロジェクト内でユーザー所有とし、`sudo` はOSとホストROCmの依存関係に限定します。5アプリすべてを対象に保ち、互換性のある既存状態を維持し、`proto` を `mise` より優先し、どちらの管理ツールも自動導入せず、実際のシステム変更なしでテストします。モデルのダウンロードは範囲外です。
- 現時点の結論: 候補となる実装方針は、ホストROCm 10.1.0を固定し、Ubuntu 24.04と稼働カーネル7.0以降を事前条件とすることです。条件を満たさない場合はカーネルを変更せず停止します。5アプリのソース/リリースとアプリ別Python/PyTorch構成を上記のとおり固定し、コミット固定のstable vLLM wheelを使います。実装は `install.sh` にまとめ、実行元プロジェクト以下にローカルアプリを配置し、未対応アプリを黙って省略せず明示的に失敗させます。実装とテストは既存のコンソール/ファイルログ要件も満たします。昇格前にdiscussion-validationで、承認済みスコープ、既存の非破壊制約、ホストROCmとアプリ別ランタイムの区別に適合するか確認します。
- DECISIONS.ymlへの昇格: discussion-validation待ち。候補の更新対象は `platform-002-rocm-version-policy`、`applications-001-supported-ai-stack`、`runtime-001-per-app-python-pytorch`、`runtime-002-vllm-build-fallback`、`installation-001-installer-contract`、`testing-001-install-test` です。
- 根拠 / 参考資料:
  - [前段のベースライン議論](./local-ai-setup-baseline.md)
  - [AMD ROCm互換表](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html) と [Ubuntu向けROCmパッケージリポジトリ](https://stable.repo.amd.com/rocm/core/packages/ubuntu2404/)
  - [AMD Ryzen向けPyTorchインストールとwheel固定版](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html)
  - [vLLM v0.32.0リリース](https://github.com/vllm-project/vllm/releases/tag/v0.32.0)、[タグ参照](https://api.github.com/repos/vllm-project/vllm/git/refs/tags/v0.32.0)、[ROCmリリースwheel一覧](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/)
  - [llama.cpp HIPビルド資料](https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md)、[Ollama v0.40.11リリース](https://github.com/ollama/ollama/releases/tag/v0.40.11)、[ComfyUI v0.43.0リリース](https://github.com/Comfy-Org/ComfyUI/releases/tag/v0.43.0)、[SD.Next固定ソース](https://github.com/vladmandic/automatic/commit/936d0d84b8f72c4467f5b100b3f0970643c0d78d)

## 追記テンプレート（末尾にコピーして追記）

### 記録 {next-sequence} ({timestamp})
- 今回記録する理由:
- 調査結果 / トレードオフ:
- 現時点の結論:
- DECISIONS.ymlへの昇格:
- 根拠 / 参考資料（任意）:

### 記録 0002 (2026-10-27)
- 今回記録する理由: 昇格前監査で、ベンダー資料が各部品の個別対応だけでなく、ホストとアプリ別ランタイムの組み合わせ全体を保証しているか確認しました。
- 調査結果 / トレードオフ: AMD資料は対象APUとUbuntu/カーネルのROCm 10.1対応を示し、Ryzen向けPyTorchガイドは別途ROCm 7.2.1 wheelを公開しています。vLLMのリリース一覧もROCm 7.2.3 wheelを公開しています。これらの資料は、対象マシンにおける全ランタイムの組み合わせを認定するものではありません。そのためインストーラーにはランタイムのスモークテストが必要であり、GPU対応が必要なアプリの検査に失敗した場合は非ゼロで終了します。テスト用モデルはダウンロードしません。ユーザー提供モデルなしではOllamaの実際の推論を証明できず、このインストール時検査の範囲外です。
- 現時点の結論: 5アプリすべてを必須対象として維持し、モデル不要の範囲で各アプリに最も適したランタイム検査を実施し、Ollamaの推論検証ができない制約を明示します。バージョンの静的検査だけをGPU実行の証明として報告してはいけません。この検証要件をテストの有効な決定候補とします。
- DECISIONS.ymlへの昇格: discussion-validation待ち。`testing-001-install-test` にインストーラーのスモークテスト契約を追加します。
- 根拠 / 参考資料（任意）: AMDの[ROCm互換表](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html)、[Ryzen向けPyTorchインストール](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html)、[コミット固定vLLM ROCm wheel一覧](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/)。

### 記録 0003 (2026-10-27)
- 今回記録する理由: 昇格前に、候補方針と新しいランタイム検査要件を当初の目的および現行の決定契約と照合しました。
- 調査結果 / トレードオフ: 広い調査範囲には、ホスト環境とカーネル、ホスト/アプリ別ROCm、5アプリすべて、Python管理ツール、インストール範囲、既存状態の保護、ログ、テスト境界が含まれています。正確な固定版、カーネルの事前検査のみのゲート、stable版vLLMリリースwheel、アプリごとのランタイム検査に焦点を絞ることは、この調査結果に基づいており、依頼されたアプリ範囲を縮小しません。候補方針はUbuntu 24.04 LTS上のRyzen AI Max+ 395、ユーザー所有のローカルアプリ、`proto` / `mise` 方針、モデルをダウンロードしない方針に適合します。ホストROCm 10.1と全アプリ別ランタイムの組み合わせを一つのベンダー互換表が保証しているわけではないため、インストール時のスモークテストで失敗を確実に検出する必要があります。ユーザー提供モデルがない場合、Ollamaの推論は未検証です。プロジェクト固有の制約は `DECISIONS.yml` が所有し、一般的なログ契約は `PRINCIPLES.md` に置きます。
- 現時点の結論: ランタイム検査の制約を明示したうえで、昇格についてPASSです。実装はバージョン検査だけでGPU互換性を主張せず、失敗したアプリを黙って省略せず、カーネルを変更せず、再起動しません。
- DECISIONS.ymlへの昇格: `platform-002-rocm-version-policy`、`applications-001-supported-ai-stack`、`runtime-001-per-app-python-pytorch`、`runtime-002-vllm-build-fallback`、`installation-001-installer-contract`、`testing-001-install-test` を更新し、正確なランタイム固定版、カーネルゲート、単一ファイル範囲、失敗時の動作を含めます。
- 根拠 / 参考資料（任意）: ユーザーが確認したカーネルの事前検査方針、AMDの[ROCm互換表](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html)および[Ryzen向けPyTorch wheel情報](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html)、vLLMの[v0.32.0リリース](https://github.com/vllm-project/vllm/releases/tag/v0.32.0)と[コミット固定ROCm wheel一覧](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/)。

### 記録 0004 (2026-10-27)
- 今回記録する理由: SD.Nextの固定版ランチャーを確認したところ、実行元プロジェクト以下に導入する全アプリに影響するパス制約が見つかりました。
- 調査結果 / トレードオフ: SD.Nextの資料では、隠しディレクトリを含むパスや空白を含むパスは起動を妨げる可能性があるため推奨されていません。シェル引数を引用符で囲むだけでは、5アプリすべてをそのようなパスで確実に動かせるとは限りません。事前検査で拒否すれば、ホスト変更前にユーザーへ修正方法を明示できます。
- 現時点の結論: ローカルインストールに使う実行元プロジェクトのパスには、隠しパス要素と空白を許可せず、システム変更前にSD.Nextの制約を明示します。
- DECISIONS.ymlへの昇格: `installation-001-4-project-install-root` にパス要件を追加します。
- 根拠 / 参考資料（任意）: ユーザー所有で書き込み可能な場所を推奨し、隠し要素/空白を含むパスを避けるよう警告する[SD.Nextインストール資料](https://vladmandic.github.io/sdnext-docs/Installation/)。

### 記録 0005 (2026-10-28)
- 今回記録する理由: 単一ファイルの実装とシステムインストールを行わない挙動テストが完了し、昇格済みの決定と照合しました。
- 調査結果 / トレードオフ:
  - `install.sh` は事前検査、ホスト/アプリ別ランタイムの固定、ローカル配置、ログ、5アプリすべてのモデル不要ランタイム検査を実装しています。`install.test.sh` はCLI、固定版、事前検査失敗、処理順、ログ分離、依存関係解決、CMakeターゲット検証、クリーンアップをsudoやシステムインストールなしで検証します。
  - レビューで、固定制約を保ったPyTorch wheel依存関係の解決、妥当なCMakeキャッシュ型の受け入れ、`local-ai-setup/` 以下へのOllamaモデル保存の案内、スモークテストプロセスの有限時間内クリーンアップを修正しました。
  - `bash -n install.sh install.test.sh` と `bash install.test.sh` は、報告された25件すべてに成功しました。この環境ではShellCheckを利用できません。
- 現時点の結論: インストーラー実装と対象挙動テストは昇格済み契約に一致します。ここではapt導入、上流コンポーネントのダウンロード、対象GPUでのスモークテストを実行していないため、エンドツーエンドのハードウェア互換性を証明するものではありません。ユーザー提供モデルがない場合、Ollama推論も未検証です。
- DECISIONS.ymlへの昇格: 新たな拘束条件は見つかりませんでした。実装詳細は既存の決定契約の範囲内です。
