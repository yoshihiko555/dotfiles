# treefmt-nix の設定。
#
# 適用範囲は nix + shell + yaml/toml のみ。
# lua / markdown / json は対象外。config/ 配下に nvim の設定
# （lua / md / json）が同居しており、巻き込むと巨大差分になるため。
{ lib, ... }:
{
  # プロジェクトルートの探索起点。.git/config はリポジトリ直下にあるため、
  # flake.nix がサブディレクトリ（config/nix）にあっても常にリポジトリ全体が対象になる。
  #
  # ただし `nix flake check` の checks.formatting は self（flake のある config/nix 配下のみ）を
  # コピーした先で完結するため、検査対象もそこに限られる。
  projectRootFile = ".git/config";

  programs.nixfmt.enable = true;

  programs.shfmt = {
    enable = true;
    # .editorconfig（home/editorconfig）はリポジトリ直下に無く
    # CI からは参照できないため、useEditorConfig には頼らず明示指定する
    # （indent 2 は .editorconfig の [*] 既定値と揃えている）
    indent_size = 2;
    # shfmt のデフォルトは simplify = true（`-s`）で、[[ ]] 内の不要な
    # クォートを取り除くなど整形の範囲を超えた書き換えを行う
    # （挙動は変わらないが「整形以外の意味的変更を混ぜない」方針に反するため無効化）
    simplify = false;
  };

  # shfmt には indent_size / simplify 以外のオプションが programs.shfmt
  # から公開されていないため、既存コードスタイルに合わせるフラグは
  # settings.formatter 経由で直接注入する（programs.shfmt モジュールが
  # 積む -w/-i と mkAfter でマージされる）。
  #   -ci: switch の case を1段字下げする（既存の case ブロックの書き方）
  #   -bn: `&&` / `|` を行頭に置く継続行スタイルを維持する（shfmt の既定は行末型）
  #
  # -kp（手動の桁揃えスペースを保持）は不採用。「桁揃え」と「単なるインデント」を
  # 区別できず、-bn と併用すると while ブロック等の字下げが壊れるため、
  # 桁揃えが必要なファイルは個別に除外する方針とする
  #
  # -sr（リダイレクト演算子の後にスペース）は不採用。`> "$file"` はスペースあり、
  # `2>/dev/null` やヒアドキュメントはスペースなしがこのリポジトリの慣習で、
  # -sr はこの 2 つを区別できない
  settings.formatter.shfmt.options = lib.mkAfter [
    "-ci"
    "-bn"
  ];

  programs.yamlfmt = {
    enable = true;
    # yamlfmt の既定は空行をすべて詰める。既存ファイルの意図的な空行区切り
    # （taskfiles のタスク間区切りなど）を潰さないよう保持する
    settings.formatter.retain_line_breaks = true;
  };

  programs.taplo = {
    enable = true;
    settings = {
      formatting = {
        # 既定 true。行末コメントを桁揃えすると starship.toml のような
        # 短いキー・長いコメント混在ファイルで可読性が落ちるため無効化
        align_comments = false;
        # 既定 true。単一要素・短い配列まで複数行へ展開されて
        # aerospace.toml 等の既存スタイル（1行の配列）を壊すため無効化
        array_auto_expand = false;
      };
    };
  };

  settings.excludes = [
    # 対象外の拡張子（決定済み方針）
    "*.lua"
    "*.md"
    "*.markdown"
    "*.json"

    # vendored / 生成物。.gitignore 済みで treefmt の git walk では
    # 元々スキャン対象外だが、意図を明示するためここにも書いておく
    "config/tmux/plugins/**"
    "codex/skills/.system/**"
    "shared/skills/codex-only/.system/**"

    # Loupedeck Live のプロファイル snapshot（scripts/loupedeck-sync.sh）。
    # LogiPluginService が生成するツリーをバイト単位で実機と一致させる方式
    # なので、中の LoupedeckPackage.yaml を整形すると drift 扱いになる
    "config/loupedeck/**"

    # アプリが書き戻す設定ファイル。home-manager の mkOutOfStoreSymlink でリポジトリ内の
    # ファイルへ直接シンボリックリンクしているため、アプリの通常動作
    # （設定変更・キャッシュ更新）がそのままリポジトリを書き換える。
    # 整形しても次のアプリ起動で崩れ、CI が理由もなく赤くなるため除外する。
    # （karabiner.json / lazy-lock.json は *.json、flake.lock は既定の *.lock で除外済み）
    "codex/config.toml"
    "config/mise/config.toml"
    # 会社用 Codex も CLI が設定を書き戻すため、個人用と同じ扱いにする。
    "codex-work/config.toml"
    # gh 自身が書き込む設定ファイル（上と同じ理由）
    "config/gh/config.yml"

    # sops で暗号化した秘匿ファイル。yamlfmt によるインデント・
    # 改行の書き換えで暗号値のバイト列に予期しない影響が出るのを避けるため、
    # フォーマッタの対象から外す（内容は sops 自身の出力レイアウトを正とする）
    "config/nix/secrets/**"
  ];
}
