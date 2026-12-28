# ドット絵バトル(試作)の引き継ぎメモ

本番のバトル画面に、ドット絵のキャラが動く見せ方を入れるための引き継ぎ。
まだ試作。**オーナーが「リリースして」と言うまで、本番(claude/sharp-faraday-kkq0lh)には出さない。**

## 1. いまあるもの
- **場所**:`index.html` の末尾近く、`const DotBattle = (() => { ... })();`(`<style>` も直前にまとめてある。`#dotBattle` で始まるCSS)。
- **開き方**:URL に `?dot` を付けて開き、タイトルを押す(`window.DOT_MODE`)。開始の画面で自分と相手を選んで「たたかう」。
- **公開の試作ページ**:https://claude.ai/artifact/EG9N4wz2NEdy7BXCnuQEa6 (1ファイルにまとめた版。動きの見本)。
- **今の試作は、本番の計算(`rally()` / `S`)を使っていない**。HPや連勝は DotBattle の中の `D` で、ダメージも仮の計算。じゃんけんの相手の手もくじ。
  本番に入れるときは、**計算は本番のまま**にして、**見せ方(演出)だけ** DotBattle の部品に差し替える。

## 2. 絵
- コマの絵:`img/dot/<id>_<向き><動き>_<番号>.webp`(543×543の正方形、透明。足の位置と背丈はそろえてある)
  - 向き:`f`=正面(相手=奥に立つとき)、`b`=後ろ姿(自分=手前に立つとき)。**どちらも最初からその向きで描いてあるので反転しない。**
  - 動き:`i` 立ち8 / `a` 攻撃12 / `s` 必殺と強化8 / `h` やられと勝ち8
- 今入っているキャラ:カジ(kaji)、ゼノ(zeno=ENEMIES.xeno_body)、トマリ、ミオ、モヤイ、シオ。
- 元のシート:Codex が作って `assets/sprites/<id>/` に置き、ブランチで push してくる(`anchor-sprites`・`zero-sprites`・`arrow-sprites`・`rei-open-sprites`・`sprites-batch-3`〜`13`)。
  - 切り分け:`bash tools/sprites/slice_char.sh <id> [体の大きさの倍率]`(`pip install scipy` が要る)。ミオ0.86・トマリ1.04・シオ0.96のように、子どもや大柄は倍率を変える。
  - 元のシート(PNG、1枚1MB前後)は本番のブランチには入れない。切り分けた `img/dot/` だけを入れる。
  - 作り方の指示書:`tools/sprites/PROMPT.md`。
- 古いコマ `img/dot/kaji_<番号>`・`kaji_b_<番号>`・`zeno_<番号>` は使っていない(`kaji_b_1` だけは切り分けの基準に使うので消さない)。

## 3. 動かし方(DotBattle の中の部品)
- **名簿** `ROSTER`:キャラごとに名前・HP・技(`moves`:[技名, 威力の段階0〜4, { heal }])・曲。`mkSheet(id, 'f'|'b')` でコマの表を作る。
  本番に入れるときは、`moves` の代わりに本物のカードの `actions`(威力は `rate`)を使う。
- **立ち位置**:`POS.M`(自分・手前左下)・`POS.F`(相手・奥右上)、`layout()`。カメラ `focus()`・`home()`・`camShake()`。
- **コマを流す**:`seq(i, 動きの名前, ms)`、`setP(i, 動きの名前)`。動きの名前は `idle / wind / dash / s1 / s2 / follow / hit / heavy / buff / bkWind / bkDash / bkHit / bkLand / down / win`。i は 0=自分、1=相手。
- **技**:`doMove(i, 手, isBreak)` が 技名のカットイン(本物の `WazaCut.play`、色は威力)→ 突進 → 斬撃 → ダメージの数字 → HPが減る。
  - 威力ごとの見た目:`ordinaryMove()`(強化だけの技は `pw === 0` の枝)。
  - 必殺技:`SIG`(カジ✊堰切り=`sigKaji`、ゼノ✌️先喰い=`sigZeno`)。勝つと専用の演出(約2.4秒)。BREAKと重なったときは `signature()`。
  - BREAK:`breakIn()`(本物の `shatter()`→`GlassFall.play()`→虹/紫のカットインと声)。
  - あいこ:`clash()`。あとひと刻(HP25%以下):`climax()`(金のカットイン+曲+金のオーラ)。倒れる:`faint()`。
- **画面の下**:手のボタン(`renderCmd()`、強さの色は本番の `t-n / t-big / t-huge / t-max`)。必殺技の手には「必殺」のロゴ(`markSig()`、`img/dot/ui/hissatsu.webp`)。相手の技の1行(`renderStrip()`)。
- **くわしい情報**:手を長押し・HPの札・相手の技の欄を押すと `openInfo()`(本番の `openSheet()` と `openCardInfo()` と同じ形)。HPの札の連勝の◇の右に効果の札(`renderSts()`、色は本番の up/down/info)。
  本番に入れるときは、`moveTxt()` を本物の `describe()` に、`effects()` を本物の `statusList()` に差し替える。

## 4. 本番に入れるときの考え方(案)
- 本番のバトル(`startMatch()`→ プレイヤーが手を押す → `play()` → `rally()` の結果 → `render()`)はそのまま。
- `rally()` の結果(どちらが勝ったか・出た技・BREAKか・ダメージ・倒れたか・交代)を見て、DotBattle の `doMove / clash / breakIn / faint` を呼んで見せる。
- 3対3なので、交代(次の番手が出てくる)の動きが新しく要る。今の試作は1対1だけ。
- 本番の演出(カットイン・ガラス・オーラ・曲)は、DotBattle からもそのまま呼んでいる。二重に出ないように気をつける。
- まずは切り替えで試す(例:マスターだけ、または設定で「ドット絵バトル」をオン)。ふだんの画面は変えない。

## 5. 決まり
- オーナーの決定:必殺技は1キャラ1つ。新しいキャラの必殺技の演出は、叩き台を見せて了承をもらってから作る。
- 向きの決まり:自分=後ろ姿(右上を向く)、相手=正面(左下を向く)。反転しない。
- 見た目の変更は、スクリーンショットや動画(効果音つき)で見せる。

## 6. 本番の試合に埋め込んだ版(ver2.63〜 全員。切り替えはなし)
- `DOTX.want` はいつも true(ver2.63で設定の切り替え `kokusen.dotTrial` をなくした)。ソロ・CPU戦・対人・共闘・観戦のすべてで、ソロ・CPU戦で**場の2人ともドット絵があるとき**だけ、上半分(`.teams`・`.stage`)を DotBattle の舞台にする(`body.dot-on`)。どちらかに絵がなければ、その対戦の間は今の画面。
- DotBattle は `makeDotBattle()` で必要になったら作る(`?dot` のときは今までどおり最初から)。埋め込み用の部品:`embOpen / embClose / embBind / embHud / embMove / embClash / embFaint / embEnter / embHands / sigHand`。埋め込み中(`EMB`)は、文章は本番の `setResult()`、必殺技のダメージは本物の値、HPの計算は本番、効果の札は `statusList()`。
- つなぎ目(`index.html` の最後の `<script>`。元の関数を包んでいるだけで、計算は変えていない):
  - `render` → `dotSync()`(HPの札・場のカードの入れ替え)
  - `spin` → 出した手を頭の横に出す・あいこなら `clash()`
  - `strike` + `wazaCut` → 本物の技名カットインのあとにドット絵が動く(威力は本物の段階 `DOT_PW`)。必殺技(カジ✊・ゼノ✌️、BREAKでないとき)は専用の演出だけ(本物のカットインは出さない)
  - `aftermath` → 倒れた側が `faint()`。`entryFx` → 次の番手が駆け込む `embEnter()`(新しく作った交代の動き)
  - `panelOf` → 舞台のときは火花・数字・崩れる砂をドット絵の位置に出す
- 絵を足したら `DOT_ID`(キャラの id → img/dot のコマの名前)に1行足す。

## 7. Codex の絵をまとめて入れた(2026-12-14)
- `anchor/zero/arrow/rei-open/zeno-sprites`・`sprites-batch-3〜13` の16ブランチの全員ぶんを `slice_char.sh <id> 1` で切り分けて `img/dot/` に入れた(75種類。正面だけの敵は11)。元のシート(`assets/sprites/`)はリポジトリに入れていない。
- どの絵を使うかはキャラのアイコンの名前で決める(`dotIdOf()`。`ICON_ALIAS`・姿の `ICON_FORM` を見る。名前がちがうものは `DOT_ALIAS`)。使える絵の一覧は `DOT_SHEETS`(b=後ろ姿・f=正面)。
- 倍率はみんな1(背丈がそろっている)。子どもや大柄のキャラを小さく・大きくしたいときは、そのキャラだけ倍率を変えて切り分け直す。

## 8. 舞台の背景(Codex の `battle-bg` ブランチ、2026-12-14)
- 9枚を webp にして `bg/battle/` に入れた(元の PNG は入れていない)。`dotBgOf(stage)` で選ぶ:錨★1〜2=港・★3以上=門、零★1〜2=寺・★3以上=虚空、矢★1〜2=野・★3以上=崖、刻の回廊=回廊、ゼノ・文字盤の戦い(x5・xs5・r1_5・z3)=虚空、二章は 村=村・寺=寺・残党=港・決戦=虚空、それ以外(CPU戦など)=時計塔。

## 7. 新しい見せ方 fx2(ver2.91〜 みんなに公開。`FX2_PUBLIC` を false にすると、マスターか URL の `?fx2` だけに戻る)
- 切り替え:`fx2On()`(動きを減らす設定・短い演出 `FX.short` のときは出さない)。みんなに出すときは `FX2_PUBLIC` を true にする。
- **手のぶつかり合い** `embDuel(自分の手, 相手の手)`:`spin` のあと `show()` で2人の手を同時に出し(最初に振る動きはなくした=オーナー決定)、`hit(0 自分/1 相手/-1 あいこ)` でぶつける。1ラリーの長さは前とほぼ同じ。
- 手の絵は `HAND_PX`(文字で持つドット絵。オーナーが選んだデザイン)。袖の色は陣営ごとに `HAND_PAL`。
- **◇が灯る** `embPip()`、**3連勝** `embTriple()`(文字は連勝2から勝ったときだけ。技でBREAKが確定したときは◇だけ)。
- **BREAKのひび**:末尾の `shatter` の差し替え。`embHalt()` で舞台を止め、`embShot()` で舞台を1枚の絵にして破片に映す。BREAKのときは約0.7秒のびる。
- 注意:◇の演出で影(boxShadow)や背景色をアニメさせたら、BREAKのあとにブラウザごと落ちた。動かすのは transform と opacity だけにする。

- 切り分けの注意:やられのシート(04・08)は、最初のコマがかがんでいると全体が大きくなる。勝ちのコマ(7番)の背丈が立ち姿と同じかを見て、ずれていたら倍率を直して切り直す(ハヤ・継矢の08は0.852)。
