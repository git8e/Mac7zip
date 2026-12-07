# Mac7zip

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [한국어](README.ko.md) | [日本語](README.ja.md)

7-Zip のネイティブ macOS GUI — **Windows 版 7-Zip File Manager** を忠実に再現し、**公式 7-Zip エンジン**(`7zz`)で動作します。アーカイブをダブルクリックして中身を閲覧し、ファイルやフォルダだけを展開し、新規作成やテストも行えます — 使い慣れた 7-Zip のレイアウトのまま。

> **世界で最も使いやすく安定した Mac 用アーカイバのひとつかもしれません — しかも完全無料・オープンソースです。**

> 最新ビルドは [Releases](https://github.com/git8e/Mac7zip/releases) ページからダウンロードしてください(DMG)。

## なぜ作ったのか

macOS 版の 7-Zip はコマンドラインツール(`7zz`)しか提供していません:

- アーカイブ内のファイルツリーをプレビューできません;
- 特定のファイルやフォルダだけを展開できません;
- 作成 / 追加 / テストはすべて手動で引数を入力する必要があります。

Mac7zip はネイティブの SwiftUI/AppKit インターフェースを追加し、Windows 版 7-Zip File Manager と同じ操作感を実現します: メニューバー、ツールバー(Add / Extract / Test / Delete / Info)、パスバー、**左側のフォルダツリー + 右側の詳細リスト**、ステータスバー。

## 機能

- **アーカイブを開く / 閲覧する**: 7z、zip、rar、tar、gz、bz2、xz、iso、wim、cab、rpm、deb、jar…(7-Zip エンジンが対応する形式)
- **ファイルツリープレビュー**: 左側にフォルダツリー、右側におなじみの列(名前 / サイズ / 圧縮後サイズ / 更新日時 / 属性 / CRC / 方式 / 暗号化)を持つ詳細リスト。ダブルクリックでフォルダに入る
- **3 つの表示モード** — アイコン、リスト、詳細 — 折りたたみ可能なフォルダツリーパネルと**編集可能なパスバー**(フォルダを入力して Return で移動)
- **並べ替え可能な列**(ヘッダーをクリック)と、すべての項目を一度に表示する **Flat View**
- **アーカイブ内のファイルを開く**: ダブルクリックで展開して既定のアプリで開きます(ネストされたアーカイブは Mac7zip 内で開く)。**Open Outside / View / Edit** も利用可能
- **右クリックのコンテキストメニュー**と完全な **File / Edit / View** メニュー(すべて選択、選択解除、選択を反転、列の選択)
- アーカイブ内で項目の**名前変更**、**Create Folder / Create File**
- **Copy To… / Move To…** で選択項目をディスク上のフォルダへコピー / 移動
- **選択項目だけを展開**: ファイルやフォルダを選択して再帰的に処理し、重複する「親 + 子」の選択は自動的にまとめます。パスモード(完全 / パスなし)、上書きモード、*ルートフォルダの重複を排除*、パスワードとパスワード表示
- **新規アーカイブ / アーカイブに追加**: 形式、圧縮レベル、圧縮方式、辞書サイズ、CPU スレッド、ソリッドモード、更新モード(add & replace / update & add / freshen / synchronize)、パスモード、分割ボリューム、パスワード + ファイル名暗号化、*圧縮後に元ファイルを削除*
- **整合性テスト**、**アーカイブ内の項目削除**、**Checksum**(CRC32 / CRC64 / SHA1 / SHA256 / BLAKE2sp)
- ドラッグ＆ドロップで開く、アーカイブから項目を**外へ**ドラッグして展開、Finder の「このアプリケーションで開く」、コマンドラインからアーカイブを開く
- 操作の進捗表示とキャンセル

## 他のツールとの比較

Mac7zip の最大の強みは**価格: 完全無料でオープンソース**であることです。macOS でよく使われるアーカイバとの比較は次のとおりです(価格は各公式サイト、2026 年 10 月時点):

| ツール | 価格 | オープンソース | ネイティブ macOS GUI | 公式 7-Zip エンジン | 7z の作成 / 更新 | アーカイブ内の閲覧 |
| --- | --- | --- | --- | --- | --- | --- |
| **Mac7zip** | **無料** | ✅ | ✅ | ✅ 公式 `7zz` | ✅ | ✅ |
| 7-Zip 公式(macOS) | 無料 | ✅(LGPL) | ❌ CLI のみ(`7zz`) | ✅ | ✅(CLI) | ❌ |
| macOS アーカイブユーティリティ | 無料(システム) | ❌ | ✅ 展開のみ | ❌ | ❌ | ❌ |
| The Unarchiver | 無料 | ❌ | ✅ 展開のみ | ❌ | ❌ | ⚠️ 限定的 |
| Keka | 公式サイト無料 / Mac App Store $6.49 | ❌ | ✅ | ❌ | ✅ | ✅ |
| Bandizip for Mac | $21.99 | ❌ | ✅ | ❌ | ✅ | ✅ |
| BetterZip 6 | $35(買い切り) | ❌ | ✅ | ❌ | ✅ | ✅ |
| WinZip Mac | 有料(年額サブスクリプション) | ❌ | ✅ | ❌ | ❌(Zip/ZipX のみ) | ✅ |

**Mac7zip が優れている理由**

- **価格が第一**: 完全無料かつオープンソース — 購入もサブスクリプションも不要です。上記の他のツールは有料(Keka App Store $6.49、Bandizip $21.99、BetterZip $35、WinZip Mac は年額)か、無料でも展開専用 / コマンドライン専用です。
- **完全なグラフィカル体験**: ネイティブ SwiftUI/AppKit のファイルマネージャウィンドウ(フォルダツリー + 詳細リスト、3 つの表示モード、編集可能なパスバー)— macOS 版の公式 7-Zip には GUI がまったくありません。
- **常に最新の 7-Zip**: 公式 `7zz` エンジンを直接駆動するため、7z/LZMA2 の対応と形式の範囲は常に上流の 7-Zip に追随します。
- **アーカイブ内を直接操作**: 展開せずに閲覧し、項目を開く / 名前変更 / 作成 / 削除でき、項目を外へドラッグして展開できます。

> 「公式 7-Zip エンジン」とは、Igor Pavlov が配布する `7zz`/`7z` バイナリを直接呼び出すことを意味します。価格は各公式サイト(2026 年 10 月)の情報であり、変更される場合があります。各製品名と商標はそれぞれの所有者に帰属します。

## ファイルの関連付け

インストールした Mac7zip を初めて起動すると、7z、zip、rar、tar、gz、bz2、xz、zst などの一般的なアーカイブ形式の既定のアプリとして自動的に登録され、アーカイブをダブルクリックすると自動展開ではなく Mac7zip で直接閲覧できます。ディスクイメージ(.dmg/.iso)は引き続きシステムが処理します。

いつでも **Associate ▸ Open Archives with Mac7zip by Default** で再関連付けでき、**Associate ▸ Restore System Default Handlers** で macOS に戻せます。

## 言語

アプリは既定でシステム言語(英語 / 簡体字中国語)に従い、**Language** メニューからいつでも手動で切り替えられます — 変更はすぐに反映されます。

## インストール

Mac7zip は DMG で配布されます。**要件:** macOS 13 以降 — Apple Silicon と Intel の両方をサポート(ユニバーサル `7zz` エンジンを同梱)。

1. **ダウンロード**: [Releases](https://github.com/git8e/Mac7zip/releases) ページから最新の `Mac7zip-<バージョン>.dmg` をダウンロードします。
2. **DMG を開く**(ダブルクリック)。左に Mac7zip のアイコン、右に **Applications** のショートカットがあるインストールウィンドウが開き、中央の矢印が操作を案内します。
3. **インストール**: **Mac7zip** を **Applications** にドラッグします。
4. **取り出す**: インストールが終わったら DMG をゴミ箱にドラッグして取り出します。もう必要ありません。
5. **起動**: *Applications* から起動します。初回起動はシステムにブロックされる場合があります。次のいずれかで許可してください:
   - *Applications* で **Control キーを押しながらクリック(右クリック)Mac7zip → 開く → もう一度開く**; または
   - **システム設定 ▸ プライバシーとセキュリティ** を開き、下にスクロールして Mac7zip のメッセージの横にある **このまま開く** をクリックします。

一度正常に起動できれば、以後は通常どおり開けます。

> **「Mac7zip は壊れているため開けません」と表示される？** これは macOS がダウンロードに隔離属性を付けただけです。次のコマンドを一度実行して属性を外し、再度開いてください:
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/Mac7zip.app
> ```
>
> このリポジトリの Releases ページからダウンロードしたビルドにのみ実行してください。

自分でビルドする場合は、下の [ソースからビルド](#ソースからビルド) を参照してください。

## ソースからビルド

macOS 13 以降と Xcode コマンドラインツール(Swift 6)が必要です。

```bash
make build   # コンパイル
make run     # ソースから実行(Vendor/7zz を使用)
make app     # build/Mac7zip.app を生成
make dmg     # ビルド + build/Mac7zip-1.2.4.dmg を生成
open build/Mac7zip.app
```

`Vendor/7zz` がない場合:

```bash
make engine  # 公式エンジンをダウンロード(Scripts/fetch_engine.sh)
```

### エンジンの自動更新

同梱エンジンは自動的に最新に保たれます。定期実行される GitHub Actions ワークフロー([`update-engine.yml`](.github/workflows/update-engine.yml))が[上流の 7-Zip リリース](https://github.com/ip7z/7zip/releases)を確認し、新しい macOS `7zz` が現れるとエンジンを差し替え、Mac7zip のパッチバージョンを上げ、DMG をビルドして新しい Release を公開します。

## アーキテクチャ

```
Sources/Mac7zip/
  Engine/     公式 7zz のラップ: プロセス呼び出し、-slt 解析、進捗、パスワード検出
  Models/     データモデルとディレクトリツリービルダー
  State/      AppModel: ナビゲーション、選択、展開/圧縮/テスト/削除
  Views/      SwiftUI シェル + NSOutlineView / NSTableView ブリッジ
Vendor/7zz     公式 7-Zip エンジン(ユニバーサルバイナリ)
Resources/     アプリアイコン + en.lproj / zh-Hans.lproj ローカライズ
Scripts/       ビルド、パッケージング、エンジンダウンロードスクリプト
Tests/         エンジンとビューモデルのテスト(Swift Testing)
```

主な実装メモ:

- **圧縮アルゴリズムを書き直さない**: すべての圧縮 / 展開 / テストを `7zz` に委譲するため、形式対応は常に公式エンジンに追随します。
- **ファイルツリー**: `7zz l -slt`(機械可読)の出力を解析してディレクトリツリーを構築します。
- **進捗**: `-bb1` の「1 ファイル 1 行」出力で進捗バーと現在のファイル名を更新します。
- **暗号化アーカイブでも固まらない**: 子プロセスの stdin は常に `/dev/null` に接続します。「パスワードが必要 / パスワードが違う」を出力テキストから検出し、パスワードシートを表示して再試行します。

## テスト

```bash
swift test
```

対象: エンジンの位置、作成 / 一覧 / **単一ファイルの展開** / テスト、暗号化アーカイブのパスワード処理、`-slt` 解析、UI を駆動するナビゲーションと選択のロジック。

## 診断（GUI 不要）

```bash
./build/Mac7zip.app/Contents/MacOS/Mac7zip --check-engine
./build/Mac7zip.app/Contents/MacOS/Mac7zip --list /path/to/archive.7z
./build/Mac7zip.app/Contents/MacOS/Mac7zip --strings          # 現在の言語のローカライズ文字列
```

## ライセンス

- 7-Zip エンジン(`Vendor/7zz`): © Igor Pavlov、GNU LGPL ライセンス — `THIRD_PARTY/7-Zip-License.txt` を参照。
- アプリアイコン: 7-Zip 公式アイコンを Wikimedia Commons でベクター化 — LGPL — `THIRD_PARTY/7-Zip-Icon-License.txt` を参照。
- Mac7zip 本体: MIT ライセンス — `LICENSE` を参照。
