# ドット絵のスプライトシートを作る指示(Codex 向け)

オーナーは「tools/sprites/PROMPT.md の バッチ N を作って」とだけ頼む。
下の英語の指示に従い、指定されたバッチのキャラを全員ぶん作る。

---

## INSTRUCTIONS (follow exactly)

You will be asked to make one BATCH from the table at the bottom of this file. Make pixel-art sprite sheets for every character in that batch, using your IMAGE GENERATION tool.

For each character, in the order listed:
1. Open its reference image `img/face/<ref>.webp` in this repository (branch `claude/kokusen-next`). Load it as the reference image for the image generation tool.
2. Read about the character in this repository so the sheets match the game: `WORLD.md` (appearance, weapon, personality, faction) and the character's entry in `index.html` (search the name; look at its move names and trait). Use this ONLY to decide the body below the chest, the weapon, and the motions of attacks and specials. The face and everything visible in the reference image must stay exactly as drawn.
3. Generate its sheets one after another. After each image, immediately continue with the next one; after a character's last sheet, immediately start the next character.

Do not ask questions. Do not stop until the whole batch is done.
Do not draw with code (no Python, no canvas, no PIL, no scripts); every sheet must come from the image generation tool. Do not edit or trace the reference images.
Save each image as PNG to `assets/sprites/<id>/` with the file names below. When the batch is done, commit to a new branch named `sprites-batch-<N>` and push it. Do not change any other file.

### Sheets
FULL characters (8 sheets):
`01-front-idle.png, 02-front-attack.png, 03-front-special.png, 04-front-hit-victory.png, 05-back-idle.png, 06-back-attack.png, 07-back-special.png, 08-back-hit-victory.png`
FRONT-ONLY characters (enemies; 4 sheets): `01-front-idle.png, 02-front-attack.png, 03-front-special.png, 04-front-hit-victory.png`

### Design rules
- Keep each character's design EXACTLY as in its reference image (face, hair shape and volume, eye color, expression, masks, blindfolds, scars, accessories, outfit colors). Do not add or change anything else. No ahoge unless the reference has one.
- The reference usually shows only the upper body. Design the rest (outfit below the chest, shoes, weapon) so it naturally continues the outfit in the reference and fits WORLD.md.
- Body size: 3-head-tall chibi. Big or old characters are wider, children are shorter, but all fill about 85% of the cell height.
- "left/right" always means the character's own left/right.
- Effect colors follow the faction:
  - 錨 (anchor): amber-gold light, gold water ripples.
  - 零 (zero): blue-violet light, pale white light, black.
  - 矢 (arrow): crimson red, silver-white light, white feathers.
  - 始 / ゼノ family: gray-white and silver; red only in the eyes.
  - 刻喰, 無, 隔絶 and others: pick from WORLD.md; otherwise dark gray and pale white.
- The weapon and the effects come from the character's description and move names (for example: a bow for archers, a rope for a dock worker, a stone tablet for a monk). If nothing is written, use a simple weapon that fits the outfit.

### Style
High-detail chibi pixel art, crisp 1-pixel dark outline, limited palette, no blur. All sheets of a character: same size, same look. No cartoon marks.
Plain solid green background #00FF00. No shadow, no text, no numbers, no grid lines. Each frame stays inside its own cell, effects included. Feet on the same baseline in every frame (except leaping and lying frames). Never mirror; draw each direction from the start.

### Directions
- FRONT = facing the viewer, body turned 45 degrees to the LEFT, looking toward the LOWER LEFT; face visible; attacks go to the lower left.
- BACK = seen from behind, facing the UPPER RIGHT; face hidden (except victory frames, where the character looks back over the shoulder); attacks go to the upper right.

### Layout (256px cells)
- IDLE: 4x2 grid, 1024x512. 8-frame breathing loop (frame 8 flows into frame 1), movement only 1-3 pixels (shoulders, hair tips, cloth hems). NO effects at all.
- ATTACK: 6x2 grid, 1536x512. ready / weapon or power appears / power gathers / push off / fast dash with afterimages / dash end / strike 1 start / strike 1 hit with a big effect / strike 2 / follow-through / effect fading / back to stance.
- SPECIAL: 4x2 grid, 1024x512. eyes closed or focusing / the character's power spreads around them / a large symbolic shape of their power appears behind them (a dial, a ring, wings, a tablet, etc.) / power at its peak / low stance / step or dash forward / the biggest attack with a ring-shaped burst / standing calmly, effects fading.
- HIT AND VICTORY: 4x2 grid, 1024x512. light hit, guarding / recover / heavy hit, thrown back / one knee down, hand on the ground / falling / lying down / standing with a confident look / a victory pose that fits the character.

---

## BATCHES

`id` = folder name under `assets/sprites/`. `ref` = reference image `img/face/<ref>.webp`. All are FULL unless marked FRONT-ONLY.

| Batch | id (ref) |
|---|---|
| 3 | k_yuragi, k_setsuna, kaji_shi, kaji_mukae, kaji_ima |
| 4 | kaji_kokuha, rei_sugao, moto_hakai, hajime_yuragi, uro_han |
| 5 | awai, tsuru_ten (ref tsuru2), tsuru_kyokugan, tsuru_mobius, mobius |
| 6 | zeno_kakezuki, zeno_sakashio, zeno_musubime, xa_body, tokibami |
| 7 | k_hare, k_isami, k_urei, k_osore, k_utsuro |
| 8 | emo, rizu, kasane; FRONT-ONLY: xeno_spirit, xa_spirit, justice |
| 9 | g_a1, g_a2, g_a3a, g_a3b, g_a3c |
| 10 | g_a4, g_z1, g_z2, g_z3a, g_z3b |
| 11 | g_z3c, g_z4, g_z5, g_y1, g_y2 |
| 12 | g_y3a, g_y3b, g_y3c, g_y4 |
| 13 | FRONT-ONLY: a_guard, a_chain, a_lamp, z_mask, z_wind, y_archer, y_runner, y_seer |
| 15 | BACK-ONLY: xeno_spirit, xa_spirit (see the note below) |
| 14 | FRONT-ONLY: z_sand (ref `icons/z_sand.webp`, only a 192px icon; see the note below) |

If `ref` is not written, it is the same as `id`.

Batch 15 note (BACK-ONLY = only the 4 back sheets `05-back-idle.png, 06-back-attack.png, 07-back-special.png, 08-back-hit-victory.png`): these characters already have front sheets in this repository. Use the front frames `img/dot/<id>_fi_1.webp`, `img/dot/<id>_fa_8.webp`, `img/dot/<id>_fs_7.webp`, `img/dot/<id>_fh_3.webp` as the reference instead of `img/face/`. Draw the SAME character from behind (same size, same palette, same outline): xeno_spirit = 精神離脱体 of ゼノ, a pale lavender-white ghostly body with messy white hair, a ragged layered robe that frays into translucent pale-green wisps, barefoot. xa_spirit = 精神離脱体 of ゼノ【適応】, the same kind of spirit body in gray-white and black with silver trim. Victory frames look back over the shoulder with glowing red eyes.

Batch 14 note (z_sand = 零の砂使い, an enemy of the 零 faction): the reference is the small icon `icons/z_sand.webp` (there is no `img/face/z_sand.webp`). Keep the face and outfit as in the icon: messy black hair, gray eyes, a black cloth mask over the nose and mouth, a high black coat collar, a small brass hourglass pendant on a chain. Below the chest: a long black coat with torn hems that crumble into dark sand. No weapon; he fights with sand. Moves: 砂嵐 (a whirling sandstorm, his strongest), 砂蝕 (sand that eats away at the target), 朽ち (the target crumbles and weathers). Effects: black and dark-gray sand with blue-violet light (零 faction). The symbolic shape behind him in the SPECIAL sheet is a large hourglass with sand pouring up. Also make one extra image: a 512x512 bust portrait in the same art style as the icon (not pixel art), same framing as the icon, saved as `assets/face/z_sand.png`.
Already made elsewhere (do not make again): kaji, zeno (xeno_body), tomari, mio, moyai, shio, rei, rei_open, hajime, uro, moto, kasumi, tsuru, haya, yajiri, hane, yugake.
