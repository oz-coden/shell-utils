# shell-utils

WSL / Ubuntu 用の Bash 関数と Linux 診断コマンド。必要な機能だけを利用できる。Conda や SageMath がなくても初期化と診断コマンドの利用が可能。

## 導入

取得したリポジトリを ~/.local/share/shell-utils に配置し、まず現在のシェルで試す。

```bash
mkdir -p ~/.local/share
git clone https://github.com/oz-coden/shell-utils.git ~/.local/share/shell-utils
cd ~/.local/share/shell-utils
bash test.bash
source ./init.bash
system-info
# sage 環境がある場合のみ
sage-info
sage-calc '2^10'
```

test.bash は外部コマンドを模擬する。最後の計算で 1024 が出ることを実機で確認する。

```bash
cp -p ~/.bashrc ~/.bashrc.bak.$(date +%Y%m%d-%H%M%S)
nano ~/.bashrc
```

旧 activate-sage、go-sage、exit-conda の定義を削除し、conda initialize ブロックの後に以下を追加する。

```bash
if [[ -r "$HOME/.local/share/shell-utils/init.bash" ]]; then
    source "$HOME/.local/share/shell-utils/init.bash"
fi
```

新しいターミナルで確認する。解除時は上記の読み込みを削除して新しいシェルを開く。base の自動起動を止める場合は conda config --set auto_activate false を一度実行する。

## 操作

| コマンド | 動作 |
|---|---|
| conda-status | 現在の環境名、階層、パスを表示 |
| conda-once ENV COMMAND [ARGS...] | サブシェルで環境を有効化して実行 |
| exit-conda | 他の環境も含めて全階層から抜ける |
| activate-sage | base を経由せず sage を有効化 |
| go-sage | Notebook を起動。端末の URL を手動で開く |
| go-sage -n --port=9000 | Notebook にオプションを渡す。--notebook も可 |
| go-sage --lab | JupyterLab を起動 |
| go-sage -cli -q | Sage CLI に -q を渡す。--cli も可 |
| go-sage file.sage | その他の引数は Sage に転送 |
| go-sage -- -n jupyter | 独自のオプション解釈を省き Sage に直接渡す |
| sage-once [ARGS...] | go-sage と同じ処理をサブシェルで実行 |
| sage-list | Jupyter Server の一覧を表示 |
| sage-stop 8888 | 指定ポートの Jupyter Server を停止 |
| sage-info | 環境と Sage、Python、Jupyter のバージョンを表示 |
| sage-calc 'factor(2026)' | 引用符で囲んだ式を Sage で評価 |

go-sage は終了後も sage 環境を維持する。sage-* は呼び出し元の環境を維持する。サブシェルでもファイルへの書き込みは残る。sage-calc はコードを実行するため、信頼できる式だけを渡す。

sage-list は認証トークンを含み得る。出力を共有しない。一覧と停止対象は Sage 専用ではない。停止前にポートと作業ディレクトリを確認し、対象サーバーの全 Notebook を保存する。

## 管理

init.bash は modules/check.bash、modules/conda.bash、modules/sage.bashを順に読み込む。新規モジュールは明示的に登録する。端末固有の設定はリポジトリ外に置く。変更後は bash test.bash と git diff で確認してコミットする。

## Linux 用の独立コマンド

init.bash は bin/ を PATH の末尾に一度だけ追加する。各コマンドは Conda や SageMath のない環境でも bin/ から直接実行できる。Ubuntu では Bash、coreutils、util-linux、procps、awk、iproute2 を使用する。

| コマンド | 表示内容 |
|---|---|
| system-info | OS、カーネル、CPU、メモリ、ファイルシステムの使用量 |
| network-info | インターフェースと IP アドレス、IPv4/IPv6 経路、DNS 設定 |
| port-check 8888 | 指定ローカルポートの TCP 待受と未接続 UDP ソケット、参照可能なプロセス名と PID |

awk がない場合は 127 を返す。network-info は外部サービスに問い合わせない。resolvectl が使える場合はリンク別の DNS も表示する。ip の取得に失敗した場合は残りの項目を表示して終了コード 1 を返す。

port-check は該当なしでも照会成功なら 0、不正なポート番号は 2 を返す。他ユーザーのプロセス情報は権限によって省略される。WSL 内から見える範囲が対象で、Windows 側のポートの空きは保証しない。

診断結果には内部アドレスやマウント先などが含まれる。公開前に内容を確認する。

## 依存関係とエラー

読み込み時には環境を切り替えず、実行する機能に必要なコマンドをその都度確認する。Conda 環境の操作には Bash の Conda 初期化が必要。Sage 関連の関数は sage という名前の環境を使う。

- CLI と計算には sage が必要。Jupyter は不要。
- Notebook、Lab、サーバー管理では jupyter と、それぞれ jupyter-notebook、jupyter-lab、jupyter-server を使用する。
- 必須コマンドが見つからない場合、関数は標準エラーに理由を表示して 127 を返す。環境の有効化に失敗した場合は元の終了コードを返す。詳細の確認には conda activate sage を直接実行する。
- port-check には ss が必要。network-info は ip がなくても DNS 設定を表示する。

## License

[MIT](LICENSE) © 2026 oz-coden
