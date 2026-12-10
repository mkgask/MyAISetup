# MyAISetup

Ryzen AI Max+ 395 上で ROCm とローカルAIアプリをセットアップするプロジェクトです。

## インストール

Ubuntu 26.04 LTS の対象環境で、プロジェクトディレクトリから `./install.sh` を実行します。`./install.sh --help` で使い方を確認できます。アプリと実行環境は実行ディレクトリの `local-ai-setup/` に配置されます。

## 共通事項

- 以下のコマンドは、インストール時と同じプロジェクトディレクトリから実行してください。
- インストーラーはモデルをダウンロードしません。アプリごとに対応形式が異なるため、以下の説明に従ってローカルモデルを指定するか、対応する形式のモデルを実行時に Hugging Face から取得してください。モデルの形式・サイズ・ライセンスを確認してから利用します。実行時のダウンロードとキャッシュはアプリごとに行われます。
- アプリを終了するには、起動したターミナルで `Ctrl+C` を押します。

## OpenAI互換APIサーバー

ルートの `op.sh` から、vLLMまたはOllamaを起動できます。コマンドはプロジェクト内の `local-ai-setup/` を使い、APIはこのPC上だけで待ち受けます。

```bash
./op.sh serve vllm <Hugging FaceモデルID>
./op.sh serve ollama <Ollamaモデル名>
```

vLLMは `http://127.0.0.1:8000/v1`、Ollamaは `http://127.0.0.1:11434/v1` で利用できます。vLLMのモデルIDは未キャッシュの場合にHugging Faceから取得されます。Ollamaは指定モデルを起動前に取得し、データを `local-ai-setup/ollama/models/` に保存します。OllamaのAPIではdaemon起動時にモデルを固定しないため、各リクエストにも同じモデル名を指定してください。

```bash
curl http://127.0.0.1:11434/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"<Ollamaモデル名>","messages":[{"role":"user","content":"こんにちは"}]}'
```

起動したターミナルで `Ctrl+C` を押すとサーバーが終了します。Ollamaでは管理対象のdaemonも一緒に停止します。

## llama.cpp

GGUF形式のモデルを使います。ローカルに用意したモデルファイルは `-m` にパスを指定します。

```bash
./local-ai-setup/build/llama.cpp/bin/llama-cli \
  -m /path/to/model.gguf \
  -ngl 99 \
  -p "こんにちは。ローカルLLMの動作を確認しています。"
```

Hugging Face の GGUF リポジトリから実行する場合は `-hf` にリポジトリIDを指定します。初回実行時にモデルが取得され、以後はキャッシュが使われます。

```bash
./local-ai-setup/build/llama.cpp/bin/llama-cli \
  -hf ggml-org/gemma-3-1b-it-GGUF \
  -ngl 99 \
  -p "こんにちは。ローカルLLMの動作を確認しています。"
```

`-m` はローカルファイルのパス、`-hf` は Hugging Face の GGUF リポジトリを指定します。`-hf` は既定で `Q4_K_M` を選び、なければリポジトリ内の先頭のGGUFファイルを選びます。ファイルを指定する場合は `-hff` を使ってください。`-ngl` はGPUにオフロードするレイヤー数です。モデルやメモリに合わせて調整してください。

## Ollama

最初のターミナルでサーバーを起動します。モデルデータはプロジェクト内の `local-ai-setup/ollama/models/` に保存されます。

```bash
OLLAMA_MODELS="$PWD/local-ai-setup/ollama/models" \
  ./local-ai-setup/ollama/bin/ollama serve
```

別のターミナルから Ollama のモデルライブラリにあるモデルを確認・実行できます。未取得のモデルを `run` すると取得してから実行します。

```bash
./local-ai-setup/ollama/bin/ollama list
./local-ai-setup/ollama/bin/ollama run <モデル名>
```

ローカルモデルは `Modelfile` の `FROM` で指定してOllamaに登録します。GGUFはファイルパス、Ollamaが対応するSafetensorsモデルはモデルディレクトリを指定します。

```text
# Modelfile（GGUFファイルの場合）
FROM /path/to/model.gguf

# Safetensorsモデルディレクトリの場合
# FROM /path/to/safetensors-directory
```

```bash
./local-ai-setup/ollama/bin/ollama create local-model -f /path/to/Modelfile
./local-ai-setup/ollama/bin/ollama run local-model
```

Hugging Face の GGUF リポジトリは `hf.co` の形式で直接指定できます。必要に応じて量子化名も付けられます。この方法はGGUFリポジトリ向けです。Safetensorsモデルは取得したモデルディレクトリを `Modelfile` の `FROM` に指定してください。
`<user>`、`<GGUFリポジトリ>`、`[:量子化]` は実際のユーザー名、リポジトリ名、必要に応じた量子化名に置き換えてください。

```bash
./local-ai-setup/ollama/bin/ollama run hf.co/<user>/<GGUFリポジトリ>[:量子化]

./local-ai-setup/ollama/bin/ollama run hf.co/unsloth/gemma-3-1b-it-GGUF
```

## vLLM

有効化ヘルパーを読み込み、`vllm serve` の同じ位置引数にモデルの場所を指定します。ローカルモデルはHugging Face Transformers形式のモデルディレクトリ、Hugging Faceから取得する場合はモデルIDを指定します。モデルIDの場合、必要なファイルがキャッシュにないときはHugging Faceから取得されます。
このガイドではTransformers形式のモデルを使います。vLLMのGGUF対応は実験的で、別途 `vllm-gguf-plugin` が必要です（このセットアップでは導入していません）。

```bash
source ./local-ai-setup/activate-vllm.sh
# ローカルモデルディレクトリ
vllm serve /path/to/model-directory --host 127.0.0.1 --port 8000
# Hugging FaceモデルID
vllm serve google/gemma-3-1b-it --host 127.0.0.1 --port 8000
```

起動後はOpenAI互換APIを `http://127.0.0.1:8000/v1` で利用できます。Gemmaモデルを使う場合は、Hugging Faceで利用条件に同意し、必要に応じて認証してください。モデルIDを確認する例:

```bash
curl http://127.0.0.1:8000/v1/models
```

## ComfyUI

次の例はROCmライブラリが `/opt/rocm/lib` にある場合の起動方法です。インストール完了時に表示されるComfyUIのコマンドには検出されたパスが含まれるため、異なるパスが表示された場合はそちらを使ってください。

```bash
LD_LIBRARY_PATH="/opt/rocm/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  ./local-ai-setup/comfyui/venv/bin/python \
  ./local-ai-setup/comfyui/main.py
```

ブラウザーで起動ログに表示されたURLを開きます。チェックポイントモデルは `local-ai-setup/comfyui/models/checkpoints/` に置き、ワークフローで「Load Checkpoint」ノードから選択します。プロンプトなどのノードを接続して実行すると画像が生成されます。

起動コマンドが何も表示せず終了する場合は、インストールが不完全な可能性があります。`main.py` が空、または仮想環境のPythonが正常に起動できない場合、インストーラーは既存のファイルを自動で削除・修復せずエラーで停止します。再試行する前に、必要なデータがないか確認し、`local-ai-setup/comfyui/` を手動で別名に退避してください。

## SD.Next

SD.Nextの `webui.sh` は通常 `venv/lib` を `LD_LIBRARY_PATH` に設定し、指定済みのROCmパスを上書きします。`DISABLE_VENV_LIBS=1` でその上書きを避け、ROCmと仮想環境の両方のライブラリパスを指定して起動します。インストール完了時に異なるROCmライブラリパスが表示された場合は、`/opt/rocm/lib` をそのパスに置き換えてください。

```bash
cd ./local-ai-setup/sdnext
DISABLE_VENV_LIBS=1 \
LD_LIBRARY_PATH="/opt/rocm/lib:$(realpath ./venv/lib)${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
./webui.sh
```

起動ログに表示されたURLを開き、モデルを選択してプロンプトを入力し、生成を実行します。チェックポイントモデルは `local-ai-setup/sdnext/models/Stable-diffusion/` に置きます。

## 公式ドキュメント

- [llama.cpp](https://github.com/ggml-org/llama.cpp)
- [llama.cpp v0.7.0 CLIオプション](https://github.com/ggml-org/llama.cpp/blob/v0.7.0/tools/cli/README.md)
- [Ollama](https://docs.ollama.com/)
- [Ollamaへのモデル取り込み](https://docs.ollama.com/import)
- [Ollama v0.40.11 Modelfileリファレンス](https://github.com/ollama/ollama/blob/v0.40.11/docs/modelfile.mdx)
- [Hugging Face GGUFをOllamaで使う](https://huggingface.co/docs/hub/ollama)
- [vLLM](https://docs.vllm.ai/)
- [vLLMのHugging Face連携](https://docs.vllm.ai/en/v0.32.0/design/huggingface_integration.html)
- [ComfyUI](https://docs.comfy.org/)
- [SD.Next](https://vladmandic.github.io/sdnext-docs/)
