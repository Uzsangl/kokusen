# 刻戦(KOKUSEN)開発メモ(AIエージェント向け)

Codex や Claude Code などのAIエージェントが、このリポジトリで作業を続けるための引き継ぎメモ。
ゲームの中身・世界観は `WORLD.md`、運用(公開・広告・通報・サーバーで守っているもの)は `OPERATIONS.md` を読む。

## 1. どんなゲームか
- 本格じゃんけん競技「刻戦」。勝った手で出る技が変わる、3枚のキャラで戦う心理戦。
- 公開URL:https://kokusen.org/ (GitHub Pages。リポジトリ直下の `CNAME` は消さない)
- ブラウザだけで動く1ファイルのゲーム(`index.html`)と、Supabase(ログイン・レート・ガチャ・共闘など)。
- モード:CPU戦、ソロのステージ(★1〜★5・降臨・刻の回廊)、対人(フリー・レート・ランク戦)、3人の共闘降臨(PeerJS)、ガチャ。

## 2. ファイル
| 場所 | 中身 |
|---|---|
| `index.html` | ゲーム全部(約9300行)。ゲームの計算は `// <logic>` 〜 `// </logic>` の間 |
| `version.json` | `{ "ver": "X.XX" }`。`index.html` の `APP_VER` と必ず同じにする |
| `WORLD.md` | 世界観・キャラ・パッチノート(末尾に `- verX.XX:` の行) |
| `OPERATIONS.md` | 運用の決まり |
| `supabase/` | SQL。`partNN_*.sql` を順に足してきた。新しいものは `schema.sql` にも追記する |
| `tools/bossrate.js` | ボスの勝率を測る道具(下の「確かめ方」) |
| `tools/build-pages.js` | `howto.html`・`characters.html`・`world.html` をゲームのデータから書き出す |
| `tools/cutin_mock.html` | 色別カットインの試作(本番の実装は `index.html` の `WazaCut`) |
| `.claude/skills/boss-rate/SKILL.md` | ボスの勝率の出し方の手順(必ずこの手順で出す) |
| `icons/`・`img/`・`bg/`・`bgm/`・`se/` | 絵・背景・曲・効果音 |
| `howto.html`・`characters.html`・`world.html` | 書き出したページ。直接は書き換えない(AdSense 用。別のチャットが担当) |

## 3. ブランチと公開
- **本番**:`claude/sharp-faraday-kkq0lh`(GitHub Pages はここから公開)
- **作業用**:`claude/kokusen-next`。ふだんの変更はここに積む。
- 本番ブランチには、別のチャット(運用・AdSense 担当)のコミットが入ることがある。消さずに残す。
- **オーナーが「オッケー」「リリースして」と言うまで、本番には出さない。** 文脈があいまいなときは確認する。

### リリースの手順
1. `git checkout claude/sharp-faraday-kkq0lh`
2. `git fetch origin claude/sharp-faraday-kkq0lh && git merge --ff-only FETCH_HEAD`
3. `git merge --no-edit claude/kokusen-next`
4. `index.html` の `APP_VER` を 0.01 上げ、`version.json` も同じ値にする
5. `sed -i 's/^- (次の版):/- verX.XX:/' WORLD.md`(パッチノートの「次の版」を版番号に)
6. 文法の確認(下の「確かめ方」)
7. コミットして push
8. `git checkout claude/kokusen-next && git merge --ff-only claude/sharp-faraday-kkq0lh` して push
9. オーナーに次のSQLを渡す(古い版でランク戦などを始められないようにする):
   ```sql
   update public.app_config set v='X.XX' where k='min_ver';
   ```
   https://supabase.com/dashboard/project/qebyhyftdqkthjplopcl/sql/new

## 4. 作業の決まり(オーナーとの約束)
- **返事は日本語**。専門用語を避け、やさしい言葉で書く。コードのコメントも日本語。
- 新しい内容(キャラ・ボス・演出など)は、まず「叩き台」を見せて、了承をもらってから作る。小さな手直しはそのまま直してよい。
- **キャラの絵(アイコン)をもらったら、その場で全部入れる**(オーナー決定):`icons/<id>.webp`(192px)と、カットイン・BREAKのガラス用の大きい顔の絵 `img/face/<id>.webp`(512px・`FACE_HI` に足す)を両方作る。小さいアイコンだけにしない(引き伸ばされてぼやける)。
- ボスやキャラの数値・技を詰めるときは、**キャラ詳細のカードのスクリーンショット**を見せる(`openCharDetail(...)` を開いて撮る)。
- 見た目の変更は、スクリーンショットや動画(効果音つき)で見せる。複数案を求められたら、並べた画像で見せる。
- いらないシミュレーションは回さない。頼まれたとき・数値を決めるときだけ。
- SQL が必要なときは、コピーしてそのまま貼れる全文と、上の SQL エディタのリンクを渡す。
- パッチノート:変更したら `WORLD.md` の最新の版の行の下に `- (次の版):〜` を足す(リリースで版番号に置き換わる)。
- ルールブックの文章やキャラの数値・技・特性を変えたら `node tools/build-pages.js` を実行し、書き出した3ページも一緒にコミットする(`OPERATIONS.md` の決まり)。
- サーバーに保存する情報や他人に見える情報が増えたら `privacy.html` の表と最終更新日を直す。
- プルリクエストは作らない。コミットメッセージやコードに、AIのモデル名を書かない。

### 安全のための決まり
- Supabase の service_role キーやデータベースのパスワードは扱わない(頼まない・書かない)。`index.html` にある publishable キーは公開してよいもの。
- パスワードは保存しない。マスター(運営)のメールアドレスは、ハッシュだけを置いている。オーナーのメールアドレスを書かない・外に送らない。
- レート・カケラ・キャラの所持・ガチャの抽選などは、サーバーの関数だけが書き換える。端末側で書き換えられるようにしない。

## 5. コードの要点(`index.html`)
- **データ**:`CHARACTERS`(ベーシック)・`SPECIAL_CHARS`・`GACHA_CHARS`、`ENEMIES`(ボス)、`STAGES`、`RATE = { normal: 1, big: 1.25, huge: 1.5, max: 2 }`(通常・大・特大・極大)。
- **ダメージ**:`damage()`。おおよそ `ATK × 倍率 × フィジカル × (1 − 相手のDFS ÷ 10000)`。BREAK は相手のDFSを無視する。
- **BREAK**:3連勝(`BREAK_STREAK`)で発動。`playerBreak` / `cpuBreak`。
- **CPU**:`aiHand(S, side, level)`。★5のボスは `adaptKind()` で性格が移り変わる:
  - ①初期性格:ボスごとの手(`ADAPT[id].init`)を45%、ほかを27.5%ずつ。3ラリー続く。
  - 3性格:性格ごとに決めたラリー数(`PERSONA_LEN`:捕食・天眼・狩り2/巻戻・偏り読み・激昂3/撒き餌4)が終わるたびに、プレイヤーの癖(`lawScores`)に一番合う性格を抽選する。同じ性格は3回続けない。合う性格がなければ3性格から等倍でくじ。
  - 裏読み:3性格の13ラリーで、プレイヤーの勝ち+あいこが6回以上なら5ラリー。その間にボスが3敗したらティルトへ。
  - ティルト:3〜5連敗(くじ)で入り、3〜5ラリーのあいだ手を33%ずつ。明けたら①へ。
  - 狙いの手は決めた割合(多くは70%)で出し、外れたら残りの2手を半々で出す。
- **プレイヤーに見せない言葉**:「様子見(①初期性格)」「裏読み」「ティルト」は画面・ルールブックに出さない(中の動きはそのまま)。
- **CPU戦**:アドバンスだけ(`fmtNow()` が `'advance'`)。強さは やさしい1・ふつう2・むずかしい3・ボス4。ボスは `FX.bossKinds`(7つから3つ、`kokusen.bossKinds` に保存)で `S.cpuBoss = cpuBossTable(...)` を作り、★5と同じ `adaptKind()` の流れで打つ。法則→性格の結びつきは `BOSS_LAW_PREF`、①の手は試合ごとにくじ。このときキャラ固有の性格(`PERSONA_OF`)は使わない(データは残してある)。
- **続けて挑むゼノ【適応】**:刻の回廊★5「巻き戻らぬ刻」(r1_5)に勝つと、サーバーのくじ(`solo_chain`、50%)に当たったときだけ「続けてゼノ【適応】に挑む」が出る(ステージ `xs5`、`chainOnly`、一覧には出さない)。勝つと `solo_chain_claim` で50%仲間になる。SQLは `supabase/part24_solo_chain.sql`。
- **対人(メニューの「だれかと」)**:入り口は大きな3つのボタン `#pvpTop`(`data-t`:random=フリー戦・rated=レート戦・private=部屋へ(PVP.kind 'free'))。押すと `PVP.lobby`(random/rated/private)の「始める」の画面 `#pvpLobby`(大きな `#pvpGo`。レート戦は `#pvpRate`、部屋へは合言葉 `#pvpCode`+`#pvpSpec` 観戦)。`#pvpGo` でフリー・レートは `#rankFind` の処理、部屋へは `pvpJoin()`。上の帯は「だれかと - フリー戦」など、◀で3つのボタンに戻る(`toTitle`)。2段目 `#pvpKinds` はもう使わない(隠している)。`PVP.topPicked`。対人はすべてアドバンス(`pvpJoin()` で `FORMAT` を advance にし、抜けると `PVP.rndFmt0` で戻す。`pvpKindNg()` は相手が advance 以外=古い版のときだけ止める)。ランク戦は BAN・取り合いありの1本勝負(`RANK_FMTS` は1つだけ。3本勝負は不具合があったのでやめた。引き分けはレート0.5)。フリー戦で20秒見つからないと `rndBot()`:人の名前(`BOT_NAMES`・`botName()`:ひらがな50%、カタカナ・漢字・英字・数字入りを12.5%ずつ)のCPU(ボス・性格は `BOSS_KINDS` から毎回3つ、デッキは `botDeck()`:適当編成40%・単色編成40%・ガチ編成(環境デッキ `META_DECKS` の13種。最後の零単カジ=リズ・カジ【迎】・レイ・素顔はあとから足した)20%、割合は `BOT_DECK_RATE`。適当・単色は★1・★2なし、★4以上を `BOT_HIGH_RATE`(90%)で1枚。`BOT.deck` に組み方)と当たる。手を出すまでの間は `botWait()`(試合ごとのテンポの癖 `BOT_TEMPO`=せっかち25・ふつう40・じっくり20・ムラ15、1ラリー目・BREAK(`cpuBreak()` でも待つ)・残りHP15%以下で少し足す。最大15秒)。中身は `MODE='cpu'`+`BOT.on`、試合は `S.botFree`(セリフなし・少し待つ・カケラはフリー戦と同じ `pvp_reward`)。オーナーの決定で、試合中はボットだとは出さない。ルールブックの対人に「CPUが相手をすることがあります」とだけ書いてある。
- **レート戦のスタミナ・ボット**:レート戦は始めた時点でスタミナ10(`RATE_STAMINA`。`rankFind()` で先に確かめ、サーバーは `rate_start`/`bot_rate_start` の中の `rate_stamina_take` で引く。足りなければ KS002 でレートを動かさない)。`rankFind()` で20秒(`RATE_BOT_AFTER`)見つからないと `rankBotStart()`:`PVP.room` を `makeBotRoom()` に差し替えて(元は `RB.real`、`leave()` で戻す)、人との対戦と同じ BAN・取り合い・手の印と明かしをボットが返す。打ち方はボス(`S.cpuBoss = cpuBossTable(...)`)、待ち時間は `botWait()`、デッキは `rateBotDeck()`(レート1650未満は環境デッキ `META_DECKS`。1650以上=`RATE_BOT_TOPR` は `RATE_BOT_TOP` の7デッキだけ:四章公開後、オーナーが挙げた12パーティの総当たりの上位7つ。BAN・代わりは同じ表 `RATE_BOT_BAN`・`RATE_BOT_SUB` にデッキ名で足した)。BANは使うデッキの苦手キャラ(`RATE_BOT_BAN`。総当たりの結果から決めた表。表にないときは自分のデッキにない環境デッキのキャラ)。デッキのキャラがBANされたら、その席を `RATE_BOT_SUB`(デッキごと・BANされたキャラごとの代わり上位3体。総当たりで決めた)の使えるものにする(`rateBotEff()`)。ランク戦のピックは取り合いなし(相手と同じキャラも選べる。BANだけお互いに使えない。順番は `RANK_SEQ` の先・後・後・先・先・後のまま。オーナー決定)。アカウントは `RB.id`(`accVerifyFoe()` が bot:true を返す)、レートは `bot_rate_start`(ボットのレート=自分±50)/`bot_rate_finish`(勝ちでカケラ30。`ACC.botReward`)。SQLは `supabase/part29_rate_bot.sql`。
- **道しるべ・はじめの一歩**:道しるべは2ページ(`openGuide(tab)`)。1ページ目は `GUIDE_START`(7つ。済みの判定は各段の `done()`、`skip:true` の段は「あとで」で飛ばせる=`kokusen.guideSkip`。BREAK を出した印は `kokusen.didBreak`)。終えると2ページ目の `GUIDE` が次の目標になる。報酬はなし。
- **道しるべの3ページ目「第二章」**:`CH2_MISSIONS`(二章をひらく・3つの道・決戦をひらく・二章の仲間5人)。済みは `missionDone()`(キャラは `charGot()`=unlock を持っているか)、伏せるのは `missionSeen()`(`see` のステージの `storySeen()`)。タブは `ch2TabOn()`(`CH2_PUBLIC` かマスター)。ハジメ・揺は二章の★3を3つともクリアすると仲間(ステージの `joinsAll: { need, ids }`。この勝ちでそろったときだけ)。
- **道しるべ(初心者向け)**:上の段のフレンドの左「🔰」(`#selGuide`)→ `openGuide()`。段は `GUIDE`(キャラが全員使えるようになったら済み)、「このステージへ」は `guideGo()`。はじめて開くまで吹き出し `#guideTip`(`kokusen.guideSeen`)。ゼノ・ツル・天眼も名前とアイコンを伏せない(オーナー決定)。報酬はなし(オーナー決定)。
- **第二章はみんなに公開(ver2.40〜)**:`CH2_PUBLIC` true。二章の仲間5人は `STORY_CHARS` の `pub: true`(いつも ALL_CHARS に入る・対人でも使える・`howGet` が解放条件の文)。三章・四章のキャラはマスターだけのまま。二章のステージはスタミナ・経験値(`stageStamina()`)とカケラ(`reward`)つき。仲間になる判定はサーバーの `story_claim(p_run, p_rally)`(`supabase/part27_story_ch2.sql`):s2_5→st_han、s2_rush→st_hakai、★3の3つ(wallet.solo_first)→st_yuragi、s2_q4 の勝ちのあと最初に始めた s2_6(60分以内)の勝ちだけ→st_mukae、そのラリー数30以内→st_sugao(`part28_story_chain_once.sql`)。画面でも `chainLock()` は物語の続けて挑むステージを(マスター以外)一覧から選べなくし、`retryMatch()` は前のステージ(`chainFrom`)からやり直す。マスターと三章・四章はその場の演出だけ(保存しない)。
- **第三章はみんなに公開(ver2.73〜)**:`CH3_PUBLIC` true。開く条件は二章★5「数え終わらぬ者」(`s2_5`)のクリア(`chapterOpen()`)。スタミナ・経験値は `stageStamina()`(`s3_q5` は0、`s3_6` は25/3000)、カケラは STAGES の下の `reward`(★4と連戦★4は200/20、★5は1000/40)。仲間はサーバーの `story_claim(p_run, p_rally, p_kill)`(`supabase/part31_story_ch3.sql`):`s3_q4` の勝ちのあと最初に始めた `s3_q5` を40ラリー以内→`st_ima`(カジ【今】)、`s3_6` でボスを倒しきった(`p_kill`、端末の申告)→`st_kyokugan`(ツル・極眼)。この2人は `pub: true`。ゼノ【欠月】【逆潮】【結目】(★3)は四章で開く(オーナー決定)。
- **物語 二〜四章(仮・マスターだけ)**:ソロの入り口の「物語 二〜四章(仮)」(`data-sf="story"`、`IS_MASTER` のときだけ出す)。ステージは `STAGES` の `story: 2|3|4`(一覧は `#storyStages`、道の見出しは `ph`)。相手は `pFoe()`(元のキャラの技で強くした仮)・`zFoe()`(一章の雑魚のゼノ版)。`need`/`ban` はパーティの決まり(`storyStart()`)、`intro`/`outro` は場面の一言、`clearHp` はボスをその割合まで削ると「クリア確定」(`storyCutCheck()`。`S.storyCutOk`、金のカットイン。そのあとも戦いは続き、全滅してもクリア・倒しきっても勝ち=オーナー決定。相手の名前の札の中に「HP50%まで削ればクリア」→「✔ クリア確定」の1行 `.goal`。ステージの `killJoin` は、クリア確定のあと全滅したときは付かず、ボスを倒しきったときだけ仲間になる:三章 `s3_6` のツル・極眼 `st_kyokugan`)。三章の連戦クエスト `s3_q4`「記録の稽古」(ミオ→カジ【迎】→レイ・素顔)→`s3_q5`「今を守る」(カジ【今】、続けてのみ。`viaJoin`+`fastJoin` 40ラリー以内でカジ【今】`st_ima`)。サーバーの表にないので報酬・スタミナ・記録はない。区分けはベーシック(`fmtNow()`)。新しい姿は `STORY_CHARS`(`sChar()` で元のキャラを強くした仮。ベーシックのキャラあつかいで、陣営ボーナスも付く)。マスターのときだけ `storyCharsOn()` で ALL_CHARS に足す(対人は `teamNg` で不可)。ステージの `joins` で勝ったときに「仲間になった」演出。`fastJoin: { within, ids }` は決めたラリー数以内で勝ったときだけ仲間になる(「迎えに行く」のレイ・素顔は30ラリー以内)。`joinNeed` はそのキャラ(元の id そのもの)を入れて勝ったときだけ仲間になる(いまは使っていない)。`viaJoin` のステージは、前のステージ(`chainFrom`)に勝って「続けて挑む」から入ったとき(`S.viaChain`)だけ `joins`・`fastJoin` が付く(「迎えの支度」`s2_q4` のカジ【迎】に勝つ→「迎えに行く」`s2_6` のレイ・素顔に勝つとカジ【迎】、30ラリー以内ならレイ・素顔も)。ウロ・叛は `s2_5` に勝つだけ。二章の挑める順番はステージの `after`(先にクリアしておくステージ)と `afterText`(鍵の説明)。STAGES のすぐ下でまとめて付けている。★1〜★3すべて→`s2_4`→`s2_q4`・`s2_5`(`s2_6` は `s2_q4` のあと)→全部で `s2_rush`。`corrOpen()` が見ていて、マスターはすべて開いている(伏せる `storySeen()` も同じ)。鍵が開くまでは出てくるキャラを伏せる(`storySeen()`。`seeAfter` があれば顔ぶれだけ先に見せる:`s2_6` は `s2_4` のあと)。二章のボスラッシュは `s2_rush`(`rush` に二章のボスのステージ、`rushHp` 0.2。突破でモト・破戒)。ボスのしかけ(特性のキー):`countLine` 数え線(ウロ・叛)、`wane` 欠け(`kake` に欠けた手、`wanedAct()`)、`ebb` 逆流(`healOrEbb()`)、`knot` 結び目(連勝封じ)、`breakMark`(BREAKで相手全員DFS−)、`drawStreak` の `hand`、`seats` 4つの席(`seatNext()`)、`secondWind` の `ring`(輪:`ringTurn()` でレイが倒れカジ→【刻破】)、`erase` 消滅(`eraseTeam()`。演出は顔のまわりの輪 `eraseRingSvg()`、溜めは `eraseTick` の出来事、決めは `eraseFx()`(プチュンで暗転しメビウスのドット絵だけ残す。ドット絵がないときはアイコンと名前。「敗北」のあと `eraseClear()` で明ける)、溜めの音は `Sound.ringTick`)。`lateStreak`(レイ・素顔のボス:10ラリー目以降どの技も連勝+1)、`breakReset`(モト・破戒:BREAKで相手のステータスを最初に戻す)、`lowGuard`(ハジメ・揺:HP半分以下で被ダメ減)、`drawMark`(雑魚(幹部):あいこで相手ATK−刻印)、敵の `randomHands`(ジャスティスと同じく手を33%ずつ。`aiHand`)、`dull` 斬れなかった(HPが減ると `aiHand` が手を等分に)。物語の続けて挑むステージ(`chainFrom`)も一覧から直接挑める(`chainLock()` は物語を除く)。カジの3つの姿は専用の特性:【迎】`hazeMark`(ボスは+`analyze`)と技の `streakLock`、仲間のグーは `selfPerm` ATK+500(相手のチームの `lockN` ラリーのあいだ連勝がたまらない)、`alsoFac`(いつも零としても数える。`boost` でレイ・素顔がいると零のボーナスが最大HP+3500。`factionBonus()`)、迎え火の `dispelOne`(勝つと相手の強化を1つ消す)、`soshiHimo` 蒼紫の紐(倒れたとき次のレイに連勝+2)、【今】`lastStand`(今を守る)+`endure`(踏みとどまり)と技の `breakBelow`、カジ系(プレイヤーのカジ・【始】【迎】【今】【刻破】)には共通の特性「連鎖する刻」(`KAJI_CHAIN`、`afterBreak`。BREAKした次のラリーはどの技で勝ってもBREAK確定。`addKajiChain()`)が付いていて、カードの一番上に出る。【刻破】`oddBreak`(奇数ラリー目のBREAK×3)+`pierceMark`(当てるたび相手DFS−500、上限なし)と技の `breakMul`(BREAK中×2)。レイ・素顔(★3)は変身なし(`sameOk: ['rei']` でレイと同じパーティに入れられる。`sameClash`・`teamNg`)、`breakAmp`(BREAK×1.5。`also: { outside }` で被ダメ−15%も同じ特性「素顔の刻」に持たせている。`traitOf()` は `also` も探す)+`paperGrow`(パーで勝つたびATK+300、最大+3000)と技の `purgeAll`(相手の強化をすべて消す)、`bondEnter` 迎えの約束(パーティにカジ【迎】がいると場に出たとき自分ATK+1500・対面DFS−1500。`cardEnter()`)。強化をまとめて消すのは `purgeBuffs()`。ふつうのレイと同じくらいの強さの目安。二章の新しい仲間:モト・破戒(`unbreak`+`breakReset`)、ハジメ・揺(`regen`+`lowGuard`)、ウロ・叛(`countLine`+`breakHeal`、`clash: ['rei']` でレイ・素顔とも組めない。断り文は `teamNg`)。三章・四章の新しい仲間(`STORY_CHARS`、仲間になる条件は未定):ゼノ【欠月】`enterPurge`(出たとき対面の強化をすべて消す)+技の `markBoth`、ゼノ【逆潮】`selfTide`(回復した量だけ固定ダメージ)、ゼノ【結目】`hardshell`+`knot`、ツル・極眼(`clash` でツル・天眼と同じパーティ不可。`clashOf()`)、ツル(メビウス)`bigCut`(10000以上のダメージ−90%)、メビウス(プレイヤー用)はカジ・レイ・ツルの継承:`KAJI_CHAIN`+`breakAmp`1.2(`also` で被ダメ−15%)+`foresight`+1000、グー inBreak 極大・チョキ `breakNow`・パー回復(`ringMark`・`secondWind` はもう使っていない)、ハヤ・継矢 `tsugiya`(倒れたとき次の番手に連勝+2・ATK+1500)+`isoSlayer` 隔絶を射る(隔絶=錨・零・矢以外とゼノ【仮面】に与えるダメージ×2・受けるダメージ−30%=`cut`。`damage()`)。ステージの `solo1` は、そのキャラ1枚だけで戦う一騎打ち(`storyStart()`。キャラ選択は1枠だけ `pickSize()`・`duelSt()`、選べるのは `duelOk()`=そのキャラか同じ姿。`'kaji'` ならどの姿のカジでもよい)。四章の3つの道は `S4_JUSTICE`(ボスの前の3体は、降臨と同じく出てくるまで「？」)。`justiceLast` でボスのあと最後にゼノ【中坊】(伏せる)。曲はいつもの曲で、ゼノのあいだだけ天使迎撃戦(ステージの `foeBgm: { id, bgm }`。ほかの敵に替わるとステージの曲に戻す)。クリア確定は `clearBoss()`(最後の1つ前=ゼノ)で見る。3つの道は `perfectJoin`(こちらが1体も倒されずに勝つと仲間):s4a→ゼノ【結目】`st_musubime`、s4b→ゼノ【逆潮】`st_sakashio`、s4c→ゼノ【欠月】`st_kakezuki`(オーナー決定)。`s4_5` は `primeJoin`(勝ったときのラリー数が素数=`isPrime()`)でツル(メビウス)`st_tmobius`、`s4_6` の joins はメビウス `st_mobius` だけ(カジ【刻破】・ハヤ・継矢は番外 `s4_kj` だけ=オーナー決定)。番外 `s4_kj`「刻を継ぐ者」:`qk_kaji`→`qk_shi`→`qk_mukae`→`qk_ima`→`qk_kokuha`(HP8万〜20万、どれも「連鎖する刻」=`qkChain()`。1〜4人目は「継ぐ刻」=`tsugiya`(倒れると次のカジに連勝+2・ATK+1500)、1〜4人目に1つずつ足した特性:`drawStreak`・`breakMark`・`KNOT`・`lateStreak`(from 1)。技には `qkAct()` で効果を1つずつ足した(resetStreak・markBoth・seal・poison・noheal など)。攻略要素(オーナー決定:5人それぞれ):`qk_kaji` `countLine` 見切り・`qk_shi` `undying`・`qk_mukae` `WANE`(さらにデバフと制限:迎え火・深 600/3000、`enterPurge`、`drawMark`、技に foeAtk・foeDfs・noheal・streakLock)・`qk_ima` `EBB`。`qk_kokuha` は前の4人の特性をすべて+攻略要素(トキバミと同じ `outside` 0.7+`weakness` 三刻の重ね、捕らえるまで `unbreak` 0.5 `untilCaptured`)。HPで押し切らない=オーナー決定)。`koJoin: { 敵id: [unlock] }` はその敵を倒した時点で仲間(1人目のカジ→ハヤ・継矢。`aftermath()` の撃破のカットインのあと)、クリアでカジ【刻破】。三章の巻き戻し(勝っても戦う前に戻る)は場面の一言だけで見せる。しかけにはしない(オーナー決定)。
- **第四章はみんなに公開(ver2.83〜)**:`CH4_PUBLIC` true(`CH4_HP1` は false)。開く条件は三章★5「もう決まってるよ」(`s3_6`)のクリア。スタミナ・経験値は `stageStamina()`(★4は20/1000、★5は25/2000、`s4_kj` は25/3000)、カケラは STAGES の下の `reward`(★4は200/20、★5は1000/40)。「今を守って」(`s4_6`)は続けてではなく、「あたしの席」をクリアしていれば挑める(オーナー決定)。仲間7人は `pub: true`+`howGet`。判定はサーバーの `story_claim(p_run, p_rally, p_kill, p_perfect, p_ko)`(`supabase/part32_story_ch4.sql`、引数は `storyClaimArgs()`):3つの道は `p_perfect`(1体も倒されずに勝つ・端末の申告)、`s4_5` はラリー数が素数(サーバーで確かめる)、`s4_6` の勝ちでメビウス、`s4_kj` は1人目のカジを倒した時点で `p_ko`(試合の途中で呼ぶ・負けてもよい)でハヤ・継矢、勝ちでカジ【刻破】。
- **四章の地図**:`SOLO_MAPS.ch4`(章の選択の「第四章」→ `showGroupHub('ch4')`)。3つの道→`s4_4`→`s4_5`→続けて`s4_6`→番外`s4_kj`。鍵は STAGES の下の `set()`(マスターはすべて開いている)。
- **刻を継ぐ者の曲**:ステージの `foeBgms`(敵ごとの曲):カジ いつもの曲→【始】天使迎撃戦→【迎】Le Cirque→【今】Devine Fencer→【刻破】新曲「天使殲滅戦」(`senmetsu`)。「あとひと刻」は `climaxAt`(【刻破】のHP30%)だけ。カジ【始】の lastBreath では曲を変えない。
- **同じキャラは1枚まで**:`sameChar()`(元の人物 sameAs が同じか、名前の頭 `nameKey()`=【】・「・」・( )の前 が同じ)。`teamNg()`・`sameClash()` が使う。カジの姿どうし・ツルの姿どうし・ゼノの姿どうしも1枚まで(オーナー決定)。例外は `sameOk`(レイとレイ・素顔)だけ。
- **四章のボスの性格**:四章のボス13体は `ADAPT` に3つの性格がある(★5と同じ流れ)。四章は★4でもこの流れを使う(`adaptOn(st)`=★5・共闘降臨・`story === 4`)。ⓘ の説明は `BOSS_MANUAL`(四章は `hiddenUntilActive` の敵を出さない)。呼び出したトキバミと雑魚・ゼノ【中坊】は今までどおり。
- **四章「あたしの席」(`s4_5`)**:ツルが2回変身する。相手は `s4_tten`(二章のツル・天眼そのまま)→`s4_tkyoku`(三章のツル・極眼、HP20万)→`s4_tmob`(ツル(メビウス))。あとの2体は `hiddenUntilActive`。ステージの `morph: { 敵id: { t, sub, bgm } }` で、その姿が倒れたら「撃破」ではなく変身の赤いカットインを出す(刻の回廊「天眼の果て」と同じ見せ方)。
- **四章「今を守って」(`s4_6`)の仕様**:`need: ['rei']`+`lastFix: 'kaji'`(3番手はふつうのカジ。`storyStart()`)+`reiFallKokuha`(レイが倒れたあと、ふつうのカジが場に出たとき `cardEnter()` で `toKokuha()`。1試合1回 `S.kokuhaDone`。変身の演出は event の `late` で、倒れた演出のあと交代のカットインの前に出す)。
- **ボスのメビウス(`s4_mob`)**:曲は新曲「黒曜の羽根舞う」(`hane`)。止まって消滅の数えが始まると黒翼の魔女(ステージの `bgmHeld`、出来事 `holdStart`。トキバミから戻るときは `stageBgmNow()`)。ラストシュートが始まると Sign of Victory(`S.climax` も立てる)。HPでの「あとひと刻」はステージの `noClimax` で止めている(`climaxReady()`)。輪(`secondWind` ring)と消滅(`erase`)は外した(仕組みのコードは残してある)。HP2000000・ATK2500、`holdLine` 終わらない輪(残り100000で止まる。以後 `cutAfter` 被ダメ−80%・`drawBreak` あいこで BREAK 確定・`limit` 30ラリーで `eraseTeam()`。残りは札に「消滅までN」。呼び出したトキバミが場にいるあいだも数え、消滅も起きる=オーナー決定)。グー「閉じる輪」は技の `markAtk` 2000(消えないATK−)+`summon: 't4'`(`act()` で一章★4のステージの敵を作り、場の子の前に割り込ませる=`summoned`。倒れると元の子に戻る。演出は `stageFx` の `summon`(曲は toki、戻るとステージの曲))+`lastShot` ラストシュート(HP0で `S.lastShot`。次のラリーは `lastShotRally()`:CPUは33%ずつ、勝てば撃破・あいこか負けで全員消滅。カットインは `aftermath()` の最初=とどめの技の演出のあと)+`noMark` 刻まれない(`baseAtk()`・`dfsOf()` が刻印 markAtk/markDfs を足さない)+連鎖する刻・素顔の輪・天眼の輪。
- **チャレンジ(勝っても称号だけ。ver2.50でみんなに公開)**:ソロの入り口の `data-sf="challenge"` → `openSolo('challenge', 'challenge')`。ステージは `challenge: true`(`stageGroup()` が 'challenge'、`fmtNow()` はアドバンス、`corrOpen()` は x5 クリア後)。報酬・スタミナなし、クリアは `soloClear` の記録で称号(`TITLES` の endless)。**チャレンジの称号は虹色**(`TITLES` に `rainbow: true`。名前の横の札 `.ttl.rb` と称号一覧の札が虹色に流れる。オーナー決定:これから足すチャレンジの称号もすべて虹色)。最初は `ch1`「無限の果て」= `ENEMIES.ch_utsuro`(プレイヤーのウツロと同じ技・HP200万。無の間は `pierce` で相手のDFSを無視=`dsPierce`)。メビウスだけのしかけ(ラストシュート・消滅・止まる)はほかのボスに使い回さない(オーナー決定)。`readMost`・`midCut`・`lastShot` の `n` は仕組みだけ残っている。
- **スコアアタック「カジのブレイクラッシュ」(叩き台)**:ステージ `lt1`(`lt: true`、`krStages` に刻練場と並ぶ。`krSel()` は kr か lt。押すと `ltGo()` でキャラ選択なしに `KAJI_LT` 1枚で始まる。`startMatch()` は lt なら必ず `KAJI_LT` にし、`setStep('pick')` は lt なら一覧('menu')に戻す。終わったあとの `#retry` は「もう一度挑む」で `ltGo()`、`#ltBack`「一覧に戻る」でスコアアタックの一覧へ)。相手は `ENEMIES.lt_tomari`(HP10万・技はどれも通常、`ltRevive` で `undyingCheck()` がHP満タンに戻し `S.ltKills` を数える)。スコアは `ltScore(S)`(倒した回数×最大HP+削った分)、札に「スコア」、最高は端末の `kokusen.ltBest`(サーバー・ランキングなし、勝敗の記録にも数えない)。カジ【LT】は `breakGrow` +200 と `afterBreak` の `draw: true`(BREAKした次のラリーはあいこでもBREAK確定。rallyCore のあいこの処理)。連鎖の数は `rushN`(連鎖でつながった BREAK は `t.rushNext` で+1、途切れたら1。あいこの連鎖でも `normalRally()` の `S.kajiNotice`(カジの一発告知の動画)が出る。`playerBreak()` で「RUSHN」(すき間なし)のカットイン、札にも)。トマリの性格は `ADAPT.lt_tomari`(★5と同じ流れ。`aiHand` の条件に `S.stage.lt`)。
- **ストーリーモード(ソロのベーシック)**:押すと章の選択(`showGroupHub('chapters')`、`SOLO_GROUPS.chapters`)。第一章=これまでの `basic`(錨・零・矢・隔絶)。第二章=`ch2`(`2:残党`・`2:村`・`2:寺`・`2:決戦`。`stageGroup()` が二章を道ごとに分ける。ステージの `grp` で入れる道を指定できる:連戦クエスト `s2_q4`・`s2_6` は `grp: '村'`)。章の鍵は `chapterOpen()`(二章は `x5` クリア。`CH2_PUBLIC` が false のあいだはマスターだけ)、決戦の鍵は `groupOpen()`(`s2_4` の after と同じ)。三章・四章は鍵つき。マスターは章・決戦・順番の鍵がすべて開いていて、三章・四章も章の選択からそのまま入れる(「物語 三・四章(仮)」のボタンは出さない)。二章の曲:★1・★2はいつもの曲、★3は `cirque`、`s2_4` は `majo`、`s2_q4` は `toki`、★5は `xeno`+`climaxOk`。ステージの `foeAura: { id, theme }` で、その敵が出てきたら `Aura.start(theme)`(`s2_5` のウロ・叛は `navy`=薄紺。`foeAura.bgm` があれば、その敵が出てきたら曲も切り替える:雑魚(幹部)はいつもの曲→ウロで `xeno`)。物語のボスラッシュは、敵の `rushSt`(元のステージ)の曲とオーラに切り替える(`rushStageFx()`)。
- **共闘降臨(ver2.86〜 入り口なし)**:`COOP_ON` false・`coopOn()`(マスターだけ入れる)。降臨の一覧の「共闘降臨」ボタンと `coopAd()` の案内を出さない。仕組みはそのまま残している(オーナー決定:入り口だけなくす)。カサネの獲得は別のイベントを作る予定(`unlockText` は「準備中」)。PeerJS(`kokusen-coop-<部屋コード>`)、ホストが中継。乱数は `coopRng`。読みの状態はプレイヤーごと(`S.coop.adapt[owner]`)。
- **カットイン**:`WazaCut.play(ch, 文字, 色, ms, 左右逆, 下の一言, hold)`(キャンバス `#wazaCut`)。
  - 技:赤 極大 / オレンジ 特大 / 緑 大 / 青 通常 / 白 ダメージなし。相手の技はキャラが右・向きが左右逆。
  - BREAK の告知:こちら虹・相手紫(キャラなし)。確定:金。
  - 既存の `cutin()`・`cutinHold()`(特性。タップで閉じる)も同じ形で出す。色の対応は `CUT_KIND`。
  - 字は Google Fonts の Zen Kaku Gothic New(900)。`CUT_FONT` で差し替えられる。文字ごとに読み込むので、出す文字を指定して `document.fonts.load` してから描く。
  - 字間は見た目でそろえる(`inkLayout`。【】「」のすき間が広くならない)。文字の中に光の筋が流れ、大きいところから沈んで弾んで止まる。
  - キャラの絵は大きい顔の絵 `img/face/<id>.webp`(`FACE_HI`・`faceSrc`)。試合の前に `preloadMatch` で読み込む。
- **BREAK のガラス**:`GlassFall.play(ch, foe, opt)`。割れたあと破片が降り、最後の大きい破片に顔が映る(`FACE_OF`:カジ系→ナギ(どの姿も。`isKajiCh()` は sameAs が kaji か名前が「カジ」で始まる)、レイ→アワイ、ツル系→赤い目のツル)。こちら青・相手紫。
- **ガチャ**:★5が入っているときは板のひびのプチュンなし。割れたあとの破片にナギが映れば★5確定(★5の33%、`GACHA_NAGI_RATE`)。
- **ソロの地図(ver2.51〜)**:`showGroupHub('basic'|'advance'|'ch2'|'ch3')` は陣営・回廊・道のボタンの代わりに地図(`renderSoloMap()`、地図のデータは `SOLO_MAPS`:位置 n・道 e(`chain`=勝つとそのまま続けて、`hide`=くじの隠しの道)・「次はここ」を探す順 order)。状態は `mapState()`(done/open/lock/chain/hide、next は order の最初の open)。ボスの顔の札は `mapFace()`(★3以上、物語は `storySeen()` まで？)。押すと `mapStage()`:説明+「挑む」→ `openSolo()` してそのステージでキャラ選択へ。第一章は鍵なしのまま(見た目で順番を示すだけ。オーナー決定)。第三章(`ch3`、章の選択の「第三章」から)は3つの道(ウロ・ハジメ・トマリ)の★1→★2→★4→★5「最後の記録」→★5「もう決まってるよ」。★4からはひとつ前をクリアするまで挑めず敵も「？」(`after`。STAGES の下の二章の鍵と同じところ。オーナー決定)。キャラ選択の「戻る」(`#toMenu`)は、地図に載っているステージ(`mapKeyOf()`)なら地図に戻る。
- **アドバンスの入り口(ver2.86〜)**:「ひとりで」の「アドバンス」→ `showGroupHub('advHub')`(`SOLO_GROUPS.advHub`:刻の回廊=今の地図 `showGroupHub('advance')`/刻の神殿・禁忌=近日公開で鍵つき。中身は未定)。回廊の地図の◀は advHub へ戻る。
- **外枠の高さは固定(オーナー決定)**:`fitHub()`・`fitStages()` が height を決める(min-height ではなく)。入りきらない `.hubbig` は中でスクロール(`.ovf` で上から並べる)、`#select` のメニューは `.selL` がスクロール。キャラ選択(pick)もスマホでは外枠を固定(`fitStages()` が `#select.pickfix` を付ける):`#charList` だけ中でスクロール、`#start` は一覧の下に置く(sticky にしない)。パソコンの大きい画面は今までどおり。**はみ出すときに外枠を伸ばさない。中をスクロールにする(オーナー決定)。**画面を離れるときの音は `quiet()` が0.5秒(`QUIET_SEC`)かけて下げる(`Sound.hush(off, dur)`・`Bgm.hush(off, dur)`)。タイトルのアカウントの札は小さく、スタミナは出さない。
- **タイトルは1画面に収める(オーナー決定)**:`fitTitle()` がはみ出す量を測って `--tfit` に入れ、`.tplay` の margin-top から引く(絵とロゴの位置はそのまま)。`showTitle()`・`renderTitleAcc()`・resize で呼ぶ。
- **メニューまわりの外枠は固定(ver2.86〜。オーナー決定)**:外枠はどの画面も画面の下まで(`fitHub()`・`fitStages()`、広告のぶん `AD_RESERVE` を残す)。ボタンの高さは変えず、空いた高さは隙間で均等に(`section#hub`・`#soloHub`・`#groupHub:not(.gmap)` の `.hubbig` に space-evenly)。地図(`#groupHub.gmap`)は外枠の高さを固定し、中の `#groupBtns` だけスクロール。メニューは「ひとりで」「だれかと」+下の丸いボタン5つ(CPU戦・キャラ一覧・ルールブック・デイリー・ガチャ。ガチャの絵は四角に「刻」)。
- **スマホの対戦画面は1画面に固定**:`fitBattle()`(`body.fit-battle`。パソコンの大きい画面 `BIG_SCREEN` 以外)。舞台の高さ `--stageH` で合わせ、ほかの欄は高さを固定(技の名前は1行、相手の技の欄は2行ぶん、効果の札は2行ぶんで入りきらない分は `stsClip()` の「+N」)。控えの顔は名前の札の中 `.dbmem`(`dotBoxMem()`)。設定の「効果をいつも表示」は `FX.stsAlways`(`kokusen.stsAlways`、パーティの欄の `.sts2`)。
- **バトルの手のボタン(ver2.51〜)**:`#hands` は大きな3つ(`actTile()`:手・技の名前・強さ。強さの色 `TIER_CLS`=カットインと同じ)。`bindPress` で押す=`play()`・長押し=`openCardInfo(0, h)`(技の欄を足した。長押しした手を `hl` で目立たせる)。相手の技は `#cpuActs` に1行(`foeStrip()`、押すと `openCardInfo(1)`)。上の対戦の欄の顔(`.who`)・チームの名前(`data-ci`)を押すと `openCharDetail()`。スマホは `.cols` を縦(相手の1行が上)、パソコンは前の並びのまま。
- **必殺技(1キャラ1つ・ダメージ×1.25。オーナー決定)**:`sigHandOf(card)`(logic の中)。プレイヤーが使えるキャラだけ(`ENEMIES` にあるキャラ・ボスはなし。CPUや相手がそのキャラを使うときは効く)。手はいちばん強い技、同じ強さならグー、例外は `SIG_PICK`。`act()` でダメージ×`SIG_MUL`(BREAK中も)、`pickBreakHand()` も込みで見る。表示:手のボタンの左上に「必殺」のロゴ(`#hands .hlogo`、`img/dot/ui/hissatsu.webp`)、技の説明に `sigNote()`。ドット絵の演出(BREAK中も出す):カジ `sigKaji`・ゼノ `sigZeno`(ゼノ・ゼノ【適応】も)は専用。ほかは `SIGFX`(段 tier:S 特上・A 上・B 中・C 軽、型 type:cut/shot/art、色 col、セリフ line、見せ場 pre/act/hit)を `sigGen()` が演じる。表にないキャラは出ない(`sigFxOf()`)。
- **ドット絵バトル(ver2.63〜 全員。ver2.84〜 設定「ドット絵のバトル画面」でオフにできる=`DOTX.want`・`kokusen.dotBattle`。オフのときは前の画面)**:ソロ・CPU戦・対人・共闘・観戦のすべてで、上半分を DotBattle の舞台にする(場の2人ともドット絵があるときだけ。`dotUsable()`・`dotIdOf()`。零の砂使い `z_sand` もバッチ14で正面の絵が入った(ver2.71〜)ので、いまは全員ドット絵)。チュートリアルの吹き出しは舞台では名前の札(`#dbBoxM`・`#dbBoxF`)を指す。こちら側の精神離脱体も後ろ姿の絵がある(ver2.66〜。`xeno_spirit`・`xa_spirit` は 'bf')。後ろ姿がない絵のための代わり `DOT_BACK_SUB`(肉体の後ろ姿を白く透けさせる)は、仕組みだけ残っている。ラリーの途中は `DOTX.hold` で、倒れた子を倒れる演出まで場に残す。精神離脱(`detach` の出来事)は `stageFx` のつなぎ目で、肉体が崩れる(embFaint)→カットイン→離脱体が浮かび上がる、の順(それまで `dotSync` は入れ替えない)。名前の札は1行に収まるまで字を小さくする(9文字超の「・精神離脱体」は「・離脱体」)。**軽い演出** `FXQ`(設定「演出を軽くする」、`kokusen.fxLow`):カットイン・ガラスのあいだのコマが遅い(中央値30ミリ秒超)と自動でオン(`FXQ.watch()`。自分で切り替えたら `kokusen.fxManual` で自動をやめる)。オンのときはぼかし・光の影をやめ、光の筋を減らす。全画面の演出のキャンバスは `fxDpr()` で約220万画素まで。くわしくは `tools/sprites/DOT_BATTLE.md` の6。前の「新バトルUI」(`NB`)の枠はこれに置き換えた。
- **チュートリアル(練習バトル。試験中=マスターだけ)**:`TUTORIAL_PUBLIC` が false のあいだはマスターだけ。`tutDue()`(まだなら)で「刻む」→メニューに来た最初の1回に `tutorialStart()`(済みは `kokusen.tutDone`+ログイン中は `progress.stats.tutDone`)。道しるべの上の「🎓 チュートリアルを試す」(`#tutTry`)からいつでも。中身:`TUT_TEAM` カジ・レイ・ツル vs ★1「港の見回り」の敵、やさしい。`S.tutRig`(はじめの3ラリーは `play()` で相手がわざと負ける)。吹き出し `#tutTip`(`tutTick()`。手を押すと次へ:hands→streak→brk→ko)、`#tutSkip` とばす、終わったら `#tutNext` 次はストーリーへ(`tutLeave(true)` で第一章の地図)。称号・勝率・デイリーには数えない。そのあと `TUT_GUIDE` で★1「港の見回り」(`TUT_STAGE`)のクリアまで案内:`guideTick()` が0.4秒ごとに画面を見て `tutPoint()` で押すところを指す(地図の印→`#mapGo`→`#charList`→`#start`→手→勝ったら `#toQuest`、負けたら `#rematch`)。とばすで案内をやめる。🎓から試したとき(`S0tryTut`)は★1をクリア済みでも案内する。
- **派手な見せ方(ver2.91〜。オーナー決定)**:`showyOn()` が false(短い演出 `FX.short`・動きを減らす設定・やり直し中)なら、どれも前の見せ方に戻る。「演出を軽くする」(`FXQ.low`)のときは集中線・光の筋・舞台の空気を出さない。動かすのは位置・大きさ・透明度だけ。
  - BREAK待ち:`freeze()` のつなぎ目で、どちらかの `breakReady` のあいだ舞台を `embHalt(true)`(灰色・動きも止まる)。手のボタンには灰色をかけない(`body.frozen .cols > .col:last-child` だけ)。「刻が、止まっている」は `tstopSync()`。
  - ダメージの数字:`popDmg(side, dmg, tier, isBreak)`(`pops()` の技のダメージだけ。回復・時蝕などは前の `pop()`)。
  - 勝利の画面:`WinScr`(`open` → `row` 報酬の行 → `done` タップか最後の行から3.8秒で閉じる)。閉じていれば `row` は false を返すので、前の帯(`cutin`)で出す。一言は `winLine()`=仲間になったときの決めゼリフ → ガチャの一言 → 必殺技のセリフ(`dotDb().sigLine()`)。新しい報酬の表示を足すときも `WinScr.row(...) || cutin(...)` の形にする。
  - ボスの登場:`bossIntro(card, 一言)`・`bossIntroOn(card)`(★5と降臨の `boss: true` だけ。連戦のとちゅう・ボスラッシュ・刻練場・`S.retry`(再戦・再挑戦)では出さない)。正体を伏せたボスはドット絵の影。
  - 舞台の空気:`makeDotBattle` の `AMB`(背景の絵ごとの表)と `drawAmb()`(`canvas.amb`、キャラの後ろ)。背景の絵を足したら `AMB` にも1行足す。HP25%以下の赤いふちは `.danger`。
  - 決着のボタン:`endShown()`(`finale()` で `S.ended` を立ててから出す。来なくても15秒で必ず出す)。画面側で「決着のボタンを出すか」は `S.over` ではなくこれを見る。
  - メニューの絵:`img/hub-solo.webp`・`img/hub-pvp.webp`。
- **やり直しと演出の流れ**:手を出したあとの流れ(`play()`)と開戦の流れ(`startMatch()`)は `CHAINS` で数える。`startMatch()` は最初に `chainsDone()` で前の流れが終わるのを待つ(そのあいだ `FX_SKIP` で `sleep`・カットイン・ガラスを飛ばし、やめた試合は `S.dead`=`deadNow()` で演出と `finale()` を出さない。`shatter()` はタイトル・ガチャでも使うので `FX_SKIP` だけを見る。`deadNow()` は試合の外(`S` なし)では止めない)。これがないと、素早い再挑戦で前の試合の演出が新しい `S` の上で続いて二重になる。
- **決着のあとのボタン**:ソロ・CPU戦は `#rematch` 再戦する(`retryMatch()`)・`#retry` キャラ選択に戻る・`#toQuest` クエスト選択に戻る(ソロだけ。`backToHub()` で地図・陣営の選択へ)を、`.foot.endfoot` で縦に大きく並べる(ブレイクラッシュ・対人・共闘・観戦・フリーのボットは今までどおり)。
- **BREAKボイスの試聴**:`openCharDetail()` のアイコンの角に🔊(`#cdVoice`・`.cdvoice`。声があるキャラだけ=`Sound.voiceKey(ch)`)。押すと `Sound.playVoice(ch)`(読み込んでから鳴らす)。`breakVoice()` も `voiceKey()` を使う。
- **効果音**:`Sound`(WebAudio で合成)。技のカットインは `Sound.wazaCut(lv)`(白0〜赤4。どの色も「シャーン+チャラララン」で、上の色ほど音が増えて高くなる)。曲は `Bgm`。CPU戦・対人の曲の試聴は `openBgmList()`(`BgmPrev` で別の Audio を鳴らし、そのあいだ `Bgm.hush(true)`。`openSheet()`・閉じると `bgmPrevStop()`。鍵つき `bgmOpen()` は試聴不可)。

## 6. 確かめ方
- ローカルで開く:`python3 -m http.server 8123` → http://127.0.0.1:8123/index.html
- **文法の確認**(リリース前に必ず):
  ```
  python3 -c "import re;s=open('index.html').read();open('/tmp/chk.js','w').write('\n;\n'.join(b for a,b in re.findall(r'<script(?![^>]*src)([^>]*)>(.*?)</script>',s,re.S) if 'ld+json' not in a))" && node --check /tmp/chk.js
  ```
- **計算だけを Node で動かす**:
  ```js
  const html = require('fs').readFileSync('index.html', 'utf8');
  const logic = html.split('// <logic>')[1].split('// </logic>')[0];
  const api = new Function(logic + '; return { CHARACTERS, SPECIAL_CHARS, GACHA_CHARS, ENEMIES, STAGES, stageFoes, newMatch, rally, breakRally, aiHand, aiBreakHand, active };')();
  ```
- **ボスの勝率**:`node tools/bossrate.js --stage <ステージid> --load fixed5 --final 60`(手順は `.claude/skills/boss-rate/SKILL.md`)。
- **画面の確認**:Playwright(Chromium)で開き、`showTitle(false)` → `startMatch([...], [...], 'CPU')` → `normalRally('rock', 'scissors')`(こちらの手, 相手の手)で好きな結果を出せる。キャラは `charById('id')`。
- 動画に効果音を入れるときは、`AudioNode.prototype.connect` を差し替えて出力を `MediaStreamDestination` に分け、`MediaRecorder` で録って、画面の動画と ffmpeg で合わせる。

## 7. いまの状態(2026年11月29日)
- 本番は **ver2.91**(2.16・2.17・2.31〜2.37 は別のチャットが本番に直接出した。`claude/kokusen-next` に取り込んでから作業する)。
- GitHub のリポジトリは `Uzsangl/kokusen` に移った(古い名前でも送れる)。
- 最近の変更:
  - ver1.98:★5ボスの性格の流れを作り直し(上の「CPU」)。
  - ver1.99〜2.00:共闘降臨ゼノ【適応】の調整(肉体の回復500、精神離脱体ATK2000+HP30%以下でATK+3000、巻き戻し7ラリー、巻き戻ってもこちらは今のまま)。
  - ver2.01:カットインの一新(上の「カットイン」)。
  - ver2.02〜2.04:BREAK のガラスに顔が映る・大きい顔の絵・試合前の読み込み。タイトルのガラスは元のまま。
  - ver2.05:技名カットインの音を作り直し。
  - ver2.06〜2.07:カットインの字体を Zen角ゴシック(極太)に、字間を見た目でそろえる。
  - ver2.08:ガチャのナギ(★5の33%)、★5のときは板のひびのプチュンなし。
  - ver2.09:技名カットインの音を5色とも「シャーン+チャラララン」に(上の色ほど高く駆け上がる。赤は低いドゥーンも)。
- オーナーの好み:
  - 動画を見せるときは、曲なし・音と絵がずれないもの(画面を1コマずつ描いて、音は別に合成して重ねる)。
  - 音の案は、色を並べて続けて鳴らした mp3 で聞かせると比べやすい。
- 未決・宿題:
  - 戦略講座(並べ方・読み合い・時間の3項目)の叩き台を見せて、返事待ち。
  - ティルトに入る連敗数のくじを引くタイミング(今は試合の最初とティルトに入った瞬間だけ)を変えるか、未決。
  - `tools/cutin_mock.html` と `tools/cutin/kaji.png` は試作。公開ページにも載っているので、いらなければ消してよい。
  - 効果音の試作は `tools/se_lab/`。オーナーが「使えそう」と言った音(`keep_white_2b.mp3`)を残してある。使い道は未定。
  - オーナーが用意した新しい絵(カジの3枚・三章のゼノ3体・メビウス・ツル(メビウス))は `img/draft/` に置いてある(中身は `img/draft/README.md`)。ゲームにはまだ入れていない。
  - 顔の絵がまだないもの:`z_sand`(物語の新しいキャラ13人は `img/face/` に512pxの絵を入れて `FACE_HI` に足した)。ゼノ【天眼】(g_y5)は未実装。
