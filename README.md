# PersonalBrand iPhone App

自分のブランディング用途で、日々の日記・自分史・プロフィールを掲載するためのSwiftUIアプリです。

## まずやること

1. Macで `PersonalBrand.xcodeproj` を開きます。
2. Xcode左上の再生ボタンを押します。
3. iPhoneシミュレーターが起動して、アプリを確認できます。

このプロジェクトは、最初に学びやすいようにシミュレーター確認を優先しています。実機に入れる時やApp Storeに出す時は、Xcodeの `Signing & Capabilities` でApple IDまたはApple Developer Programのチーム設定が必要になります。

## ファイルの見方

- `PersonalBrandApp.swift`: アプリの入口です。
- `ContentView.swift`: 下部タブの構成です。
- `HomeView.swift`: ホーム画面です。
- `DiaryViews.swift`: 日記一覧と日記詳細です。
- `HistoryView.swift`: 自分史の年表画面です。
- `ProfileView.swift`: プロフィール画面です。
- `Models.swift`: 日記や自分史のサンプルデータです。
- `DesignSystem.swift`: 色や共通パーツです。

## 最初に編集すると楽しい場所

`Models.swift` の `SampleData.diaryEntries` を編集すると、日記の内容が変わります。

```swift
DiaryEntry(
    date: "2026.05.16",
    title: "タイトル",
    category: "カテゴリ",
    summary: "一覧に出る短い説明",
    body: """
    詳細ページに出る本文です。
    複数行で書けます。
    """
)
```

`ProfileView.swift` の `Kazuto Takeuchi` や自己紹介文を編集すると、プロフィール画面が変わります。

## 開発の基本

- SwiftUIは「画面を部品として組み立てる」書き方です。
- `Text("こんにちは")` は文字を表示します。
- `VStack` は縦並び、`HStack` は横並びです。
- `NavigationLink` は別画面へ移動するための部品です。
- `List` は一覧表示に使います。

## 次に追加したい機能候補

- 写真付きの日記
- お気に入り保存
- SNSリンクボタン
- App Store用のアイコン
- FirebaseやCMSと連携して、アプリ公開後も日記を更新できる仕組み

## Firebaseについて

このプロジェクトではXcode 26.5でFirebase SDK `12.13.0` を使っています。

追加済みのFirebase製品:

- `FirebaseCore`
- `FirebaseFirestore`
- `FirebaseStorage`

`PersonalBrandApp.swift` で `FirebaseApp.configure()` を呼び出しているため、次はFirestoreから日記データを読み込む処理を追加できます。

日記はFirestoreの `diaryEntries` コレクションから読み込みます。

必要なフィールド:

- `title`: string
- `summary`: string
- `body`: string
- `category`: string
- `date`: string
- `isPublished`: boolean
- `sortOrder`: number
- `coverImageUrl`: string, optional
- `youtubeUrl`: string, optional
- `appleMusicUrl`: string, optional

`isPublished` が `true` の日記だけを、`sortOrder` の昇順で表示します。
`coverImageUrl` に画像URLを入れると、日記一覧・カード・詳細画面に画像が表示されます。
`youtubeUrl` にYouTube URLを入れると、日記詳細画面に16:9の動画プレイヤーが表示されます。
`appleMusicUrl` にApple Musicの共有URLまたは埋め込みURLを入れると、日記詳細画面にApple Musicプレイヤーが表示されます。

## App Store公開までの大きな流れ

1. 今のプロトタイプで画面と文章の方向性を固めます。
2. アプリ名、アイコン、プロフィール文、最初の日記を本番用に差し替えます。
3. Apple Developer Programに登録します。
4. Xcodeで署名設定を行います。
5. App Store Connectにアプリ情報、スクリーンショット、説明文を登録します。
6. 審査に提出します。

最初はこのサンプルを触りながら、「どのコードを変えると画面がどう変わるか」を見るのが一番早いです。
