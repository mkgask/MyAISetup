# 決定記録: local-ai-setup-ubuntu-2604-support

## メタデータ
- 作成日: 2026-10-31
- 範囲: Ryzen AI Max+ 395向けローカルAIセットアップのUbuntu 26.04 LTSおよび後続LTS対応。

## 注記
- このファイルは追記専用の議論履歴です。
- 可変の追跡情報（ステータス、残作業、未処理アクション）は追加しません。
- 未解決の質問一覧は残しません。確認が必要な場合はチャットで質問し、解決した事実を追記します。
- 実装を拘束する事実は DECISIONS.yml に昇格します。
- 各記録は可能な限り簡潔にします。
- 明確さを損なわない範囲で、根拠や昇格の詳細情報は省略できます。

記録の境界:
- ひとつの記録は、まとまりのある一つの決定テーマに限定します。独立した質問、コンポーネント、後続作業が生じた場合は、新しい `discussion-id` で記録を開始し、無関係な履歴を継ぎ足しません。前の記録を継続する場合は、新しい記録の `Evidence / references` に記載します。
- レビューしやすさの目安として、記録が約10件または1,000語に達した場合は自然な区切りで閉じ、新しい `discussion-id` の記録へ続けます。これは厳密な制限ではなく、次の同テーマの記録が簡潔でレビュー可能な場合に限り継続します。

追記ルール:
- 末尾にのみ追記し、既存の記述は編集しません。
- ステータスや残作業の追跡情報は追加しません。

## 記録一覧

### 記録 0001 (2026-10-31)
- 今回記録する理由: Ubuntu 26.04.1でのインストールが拒否されました。ユーザーはUbuntu 24.04に代えてUbuntu 26.04 LTSおよび後続LTSを対象にし、後続LTSは個別に検証してから追加する方針を選択しました。
- 調査結果 / トレードオフ:
  - ホストの値は `ID=ubuntu`、`VERSION_ID=26.04`、`PRETTY_NAME="Ubuntu 26.04.1 LTS"` です。インストーラーは `ID` と `VERSION_ID` を読むため、エラー表示はOS情報と一致しており、パース誤りではありません。
  - 現行決定 `platform-001-supported-host` と `platform-002-1-compatibility-gate` はUbuntu 24.04を要求します。インストーラーのAMD ROCmリポジトリURLは `ubuntu2404` に固定され、OSテストもUbuntu 24.04のみを許可します。
  - AMD ROCm 10.1.0の互換表にはRyzen AI Max+ 395（`gfx1151`）、Ubuntu 26.04.1、GAカーネル7.0およびinboxカーネルドライバーが記載されています。署名済みAMD `ubuntu2604` パッケージ索引には、固定対象の `amdrocm10.1-gfx1151` と `amdrocm-core-dev10.1-gfx1151` が `10.1.0-3` で掲載されています。これはホストROCmの経路を裏付けますが、アプリケーションスタック全体の互換性を示すものではありません。
  - 現行固定構成に対するアプリ資料の根拠は不均一です。OllamaはRyzen AI Max+ 395を掲載し、LinuxではROCm v7を要求しますが、Ubuntuリリースを指定していません。vLLMはLinuxとRyzen AI Max向けROCm 7.0.2以降を説明していますが、stable wheel表はROCm 7.0と7.2.1です。llama.cppは汎用HIPビルド手順を説明しています。SD.NextのAMD資料はUbuntu 24.04/22.04を列挙し、AMDのComfyUI ROCm資料もUbuntu 24.04/22.04とInstinct GPUを列挙しています。これらの資料だけでは、固定した `gfx1151` 構成全体のUbuntu 26.04対応は確認できません。
  - Ubuntu 26.04のGAカーネルは既存の最小要件7.0を満たしますが、各アプリの固定インストール経路とランタイムスモークテストを対象OS上で検証する必要があります。
- 現時点の結論: まだ拘束力のない候補方針です。Ubuntu 24.04ではなくUbuntu 26.04 LTSを対象とし、中間リリースは対象外にします。将来のLTSはリリースごとの互換性検証後にのみ追加します。Ryzen AI Max+ 395と5アプリの範囲は維持します。対象リリースを有効化する前に、Ubuntu 26.04のホストリポジトリ、OS依存関係、固定アプリランタイム、ランタイムスモークテストを検証します。`>=26.04` の任意のバージョンを許可したり、将来リリースの互換性を推定したりしません。
- DECISIONS.ymlへの昇格: なし
- 根拠 / 参考資料:
  - [AMD ROCm 10.1.0互換表](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html)
  - [AMD Ubuntu 26.04 ROCmパッケージ索引](https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/dists/stable/main/binary-amd64/Packages.gz) と [署名済みInRelease](https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/dists/stable/InRelease)
  - [Ollama GPU対応](https://docs.ollama.com/gpu)、[vLLM stable GPUインストール](https://docs.vllm.ai/en/stable/getting_started/installation/gpu/)、[llama.cppビルドガイド](https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md)
  - [SD.Next AMD ROCmガイド](https://vladmandic.github.io/sdnext-docs/AMD-ROCm/) と [AMD ComfyUI ROCmインストール](https://rocm.docs.amd.com/projects/comfyui/en/docs-26.04/install/comfyui-install.html)
  - ユーザー提供の `/etc/os-release`、`install.sh`、`install.test.sh`、現行のプロジェクト決定。

## 追記テンプレート（末尾にコピーして追記）

### 記録 {next-sequence} ({timestamp})
- 今回記録する理由:
- 調査結果 / トレードオフ:
- 現時点の結論:
- DECISIONS.ymlへの昇格:
- 根拠 / 参考資料（任意）:

### 記録 0002 (2026-10-31)
- 今回記録する理由: 昇格前の監査として、OS対象の変更がプロジェクト目的と既存インストーラー契約に適合するか確認しました。
- 調査結果 / トレードオフ:
  - OS検出とユーザー向け説明、Ryzen APU、カーネルとホストドライバー要件、AMD ROCmリポジトリとパッケージ固定、アプリ別Python/PyTorch環境、5アプリ、テストを広く確認しました。OS判定だけに絞った議論ではありません。
  - ユーザーが選択した範囲は、最初の対象をUbuntu 26.04 LTSとし、Ubuntu 24.04と中間リリースは対象外にするものです。後続LTSは個別検証して明示的に追加するまでインストーラーに許可させません。
  - AMD ROCm 10.1.0互換表と対応する署名済み `ubuntu2604` パッケージ索引は、ホストROCm経路を裏付けます。一方、アプリ資料は現行固定ランタイムすべての対応を保証していないため、既存のアプリ別互換性ゲートとランタイムスモークテストを維持します。
  - インストーラーはシステム変更前に未対応リリースを拒否します。`>=26.04` の数値比較で互換性を推定したり、アプリを黙って省略したり、承認済み固定版を変更したり、アプリランタイムに合わせるためにホストROCmをダウングレードしたりしません。
- 現時点の結論: 上記の正確なリリース境界を条件として、この方向は決定昇格に適合します。CPU、5アプリ、インストール範囲、非破壊動作、ランタイム検査は維持します。対応ホストOS方針、リリース別互換性ゲート、対応するROCmリポジトリ要件を昇格し、実装検証でUbuntu 26.04の経路とテストを確認します。
- DECISIONS.ymlへの昇格: 保留 -> platform-001-supported-host、platform-002-1-compatibility-gate、platform-002-3-host-rocm-pin
- 根拠 / 参考資料（任意）: 記録0001の資料とローカル成果物、ユーザーが選択したリリース範囲。

### 記録 0003 (2026-11-01)
- 今回記録する理由: 対象ホストで読み取り専用preflightを行ったところ、更新済みOS判定を通過した後にCPU識別で失敗しました。
- 調査結果 / トレードオフ: ホストのCPU名は `AMD RYZEN AI MAX+ 395 w/ Radeon 8060S` です。既存の大文字小文字を区別する部分一致は、対象CPUを誤って拒否します。`Ryzen AI Max+ 395` のSKUを維持したまま大文字小文字を区別せず照合すれば、他SKUを許可せずに誤検出を修正できます。
- 現時点の結論: Ryzen AI Max+ 395という正確なハードウェア範囲を保ち、モデル名の照合だけを大文字小文字非依存にします。`install.test.sh` で実ホストの文字列と近接する非対象SKUを検証します。
- DECISIONS.ymlへの昇格: 昇格済み -> platform-001-supported-host
- 根拠 / 参考資料（任意）: 読み取り専用の `lscpu` とインストーラーpreflight出力、照合変更前に失敗した大文字CPU名の回帰テスト。

### 記録 0004 (2026-11-01)
- 今回記録する理由: 承認済みUbuntu 26.04対象に対する実装とクローズ確認が完了しました。
- 調査結果 / トレードオフ:
  - `install.sh` はUbuntu 26.04のポイントリリースのみを受け入れ、AMDの `ubuntu2604` リポジトリを使います。Ubuntu 24.04、中間リリース、未検証の後続LTSはシステム変更前に拒否します。CPU判定は大文字小文字の違いを許容しつつ、近接する非対象SKUを拒否します。
  - `bash -n install.sh install.test.sh` と `bash install.test.sh` は成功しました。対象ホスト上の読み取り専用preflightも、カーネル `7.0.0-38-generic`、Ryzen AI Max+ 395のモデル名、GPUデバイスアクセスを確認して成功しました。AMDの署名済み26.04パッケージ情報には、固定対象のROCmパッケージ両方が `10.1.0-3` で掲載されています。
  - 引数なしインストーラーとアプリの実GPUスモークテストは、システム/アプリ状態を変更するため実行していません。インストーラーは導入時に必要なスモークテストを引き続き実行します。このホストでのアプリスタック全体の動作は、実インストールを行うまで未検証です。
- 現時点の結論: OSゲート、対応ROCmリポジトリ、CPU識別、決定契約、自動テストは承認済み範囲と一致します。後続LTSは個別検証まで無効のままです。新たな拘束ルールはありません。
- DECISIONS.ymlへの昇格: 実装承認 -> platform-001-supported-host、platform-002-1-compatibility-gate、platform-002-3-host-rocm-pin
- 根拠 / 参考資料（任意）: インストーラーの重点テスト、読み取り専用ホストpreflight、AMD ROCm 10.1.0/Ubuntu 26.04パッケージ情報。

### 記録 0005 (2026-11-01)
- 今回記録する理由: Ubuntuのパッケージを重点確認したところ、インストーラーのビルド依存関係に利用できないパッケージ名が見つかりました。
- 調査結果 / トレードオフ:
  - Ubuntu 26.04では `libncursesw5-dev` の候補がなく、`libncurses-dev` は利用可能です。インストーラーは利用可能なパッケージを要求するように変更し、回帰テストで旧パッケージ名の再導入を防ぎます。
  - このホストで未導入の他のOS依存パッケージには、すべてUbuntu 26.04のインストール候補があります。回帰テストはパッケージ名修正前に失敗しました。
- 現時点の結論: Ubuntu 26.04向け依存関係リストは対象リリースで利用可能なパッケージ名を使います。これは既存の対応ホスト決定の範囲内での実装修正であり、対応範囲の変更ではありません。
- DECISIONS.ymlへの昇格: なし。新たな拘束ルールはありません。
- 根拠 / 参考資料（任意）: 未導入OS依存パッケージに対する読み取り専用 `apt-cache policy` の確認と重点回帰テスト。

### 記録 0006 (2026-11-01)
- 今回記録する理由: Ubuntu 26.04の依存関係修正後に重点検証を行い、クローズ確認します。
- 調査結果 / トレードオフ:
  - `install.sh` は `libncurses-dev` を使い、`install.test.sh` は利用できない旧パッケージ名の再導入を防ぎます。Bash構文検査、インストーラー回帰テスト、読み取り専用ホストpreflightが成功し、必須OSパッケージはすべて設定済みリポジトリにUbuntu 26.04向け候補があります。
  - システムとアプリの状態を変更するため、全体インストールとアプリの実GPUスモークテストは引き続き未実施です。
- 現時点の結論: パッケージ利用可否の問題は、対応OS範囲や有効な決定制約を変えずに解消しました。アプリ全体の動作は実インストールまで未検証です。
- DECISIONS.ymlへの昇格: なし。既存の承認済み決定は引き続き有効です。
- 根拠 / 参考資料（任意）: `bash -n install.sh install.test.sh`、`bash install.test.sh`、読み取り専用 `apt-cache policy` 確認、読み取り専用ホストpreflight。
