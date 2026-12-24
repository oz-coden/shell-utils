# shell-utils

WSL / Ubuntu 用の Bash 関数と Linux 診断コマンド。必要な機能だけを利用できる。Conda や SageMath がなくても初期化と診断コマンドの利用が可能。

## クイックスタート

Linux または WSL の Bash で実行する。Git はリポジトリの取得に使用する。

```bash
mkdir -p ~/.local/share
git clone https://github.com/oz-coden/shell-utils.git ~/.local/share/shell-utils
source ~/.local/share/shell-utils/init.bash
system-info
```

`init.bash` は現在のシェルに関数を定義し、`bin/` を `PATH` の末尾に一度だけ追加する。環境の切り替えやパッケージのインストールは行わない。診断コマンドだけが必要なら、初期化せずに `bin/system-info` などを直接実行できる。

毎回読み込むには、次のブロックを `~/.bashrc` に追加する。Conda を使う場合は Conda の初期化処理の後に置く。

```bash
if [[ -r "$HOME/.local/share/shell-utils/init.bash" ]]; then
    source "$HOME/.local/share/shell-utils/init.bash"
fi
```

## ヘルプと診断

| コマンド | 動作 |
|---|---|
| `shell-utils-help` | 登録されたコマンドを分類別に表示 |
| `shell-utils-help go-sage` | 指定したコマンドの使い方を表示 |
| `shell-utils-doctor` | 依存コマンドの有無と sage 環境の有効化を確認 |
| `shell-utils-version` | インストール先の Git コミットとブランチを表示 |
| `shell-utils-update` | 手動で更新し、現在のシェルに反映 |

全コマンドで先頭の `-h` と `--help` は処理を実行せずに使い方を表示する。Sage 本体のヘルプを見るには `go-sage -- --help` を使う。

対話型 Bash でプログラム補完（progcomp）が有効な場合、`shell-utils-help` の後で Tab を押すとコマンド名を補完できる。`go-sage` と `sage-once` では起動オプションや `-n` に続く選択肢も補完できる。

診断はサブシェルで実行する。コマンドの検出には PATH を使うため、実際の起動可否やネットワーク情報の閲覧権限までは検証しない。未導入の任意機能は結果に表示し、診断自体は正常終了する。

## Linux 用の独立コマンド

init.bash は bin/ を PATH の末尾に一度だけ追加する。各コマンドは Conda や SageMath のない環境でも bin/ から直接実行できる。Ubuntu では Bash、coreutils、util-linux、procps、awk、iproute2 を使用する。

| コマンド | 表示内容 |
|---|---|
| `system-info` | OS、カーネル、CPU、メモリ、ファイルシステムの使用量 |
| `network-info` | インターフェースと IP アドレス、IPv4/IPv6 経路、DNS 設定 |
| `port-check 8888` | 指定ローカルポートの TCP 待受と未接続 UDP ソケット、参照可能なプロセス名と PID |

awk がない場合は 127 を返す。network-info は外部サービスに問い合わせない。resolvectl が使える場合はリンク別の DNS も表示する。ip の取得に失敗した場合は残りの項目を表示して終了コード 1 を返す。

port-check は該当なしでも照会成功なら 0、不正なポート番号は 2 を返す。他ユーザーのプロセス情報は権限によって省略される。WSL 内から見える範囲が対象で、Windows 側のポートの空きは保証しない。

診断結果には内部アドレスやマウント先などが含まれる。公開前に内容を確認する。

## Conda

`conda-status` には `conda` コマンドが必要。環境を切り替える関数には Bash 用の Conda 初期化も必要になる。

| コマンド | 動作 |
|---|---|
| `conda-status` | 現在の環境名、階層、パスを表示 |
| `conda-once ENV COMMAND [ARGS...]` | サブシェルで環境を有効化して実行 |
| `exit-conda` | 他の環境も含めて全階層から抜ける |

たとえば `conda-once myenv python --version` は呼び出し元の環境を維持したまま、指定した環境の Python バージョンを表示する。

## SageMath と Jupyter

`sage` という名前の Conda 環境を使用する。必要なコマンドは有効化後の PATH から検索する。

| 機能 | 必要なコマンド |
|---|---|
| CLI・スクリプト・式の評価 | `sage` |
| Notebook | `jupyter`、`jupyter-notebook` |
| JupyterLab | `jupyter`、`jupyter-lab` |
| サーバー一覧・停止 | `jupyter`、`jupyter-server` |
| バージョン表示 | `sage`、`python`、`jupyter` |

| コマンド | 動作 |
|---|---|
| `activate-sage` | base を経由せず sage を有効化 |
| `go-sage` | Notebook を起動。端末の URL を手動で開く |
| `go-sage -n --port=9000` | Notebook にオプションを渡す。--notebook も可 |
| `go-sage --lab` | JupyterLab を起動 |
| `go-sage -cli -q` | Sage CLI に -q を渡す。--cli も可 |
| `go-sage file.sage` | その他の引数は Sage に転送 |
| `go-sage -- -n jupyter` | 独自のオプション解釈を省き Sage に直接渡す |
| `sage-once [ARGS...]` | go-sage と同じ処理をサブシェルで実行 |
| `sage-list` | Jupyter Server の一覧を表示 |
| `sage-stop 8888` | 指定ポートの Jupyter Server を停止 |
| `sage-info` | 環境と Sage、Python、Jupyter のバージョンを表示 |
| `sage-calc 'factor(2026)'` | 引用符で囲んだ式を Sage で評価 |

go-sage は終了後も sage 環境を維持する。sage-* は呼び出し元の環境を維持する。サブシェルでもファイルへの書き込みは残る。sage-calc はコードを実行するため、信頼できる式だけを渡す。

sage-list は認証トークンを含み得る。出力を共有しない。一覧と停止対象は Sage 専用ではない。停止前にポートと作業ディレクトリを確認し、対象サーバーの全 Notebook を保存する。

## エラーと終了コード

必要なコマンドが見つからない場合、Bash 関数は英語の案内を標準エラーに出力し、127 を返す。Conda 環境の有効化に失敗した場合は元の終了コードを返す。詳細は `conda activate ENV` を直接実行して確認できる。外部コマンドのメッセージは実行環境の言語設定に従う。

## テスト

リポジトリのルートで `bash test.bash` を実行する。Conda・SageMath・Jupyter は模擬コマンドを使うため、インストールは不要。

## 更新

```bash
shell-utils-update
```

任意のディレクトリから実行できる。読み込んだモジュールの場所からインストール先を特定し、設定済みの `origin` の `main` を取得する。更新したコードを現在の Bash で実行するため、信頼できるリモートを使用すること。

ローカルの `main` がクリーンで、早送り可能または同一の場合のみ反映する。未追跡ファイル（無視対象を除く）、未コミットの変更、リモートにないコミットがある場合は停止する。自動での退避やリセットは行わない。

更新後は `init.bash` を再読み込みする。他のシェルへの反映や削除された関数の解消には、新しい Bash を開く。

## License

[MIT](LICENSE) © 2026 oz-coden
