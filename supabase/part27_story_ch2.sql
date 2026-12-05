-- ===== 27回目:ストーリー第二章をみんなに出す =====
-- ・二章のステージに、消費スタミナ・経験値・カケラ(初回/2回目から)を付ける(一章と同じ格)
-- ・二章の仲間5人は、勝ちを記録したあと(solo_reward 済み)に story_claim で仲間になる。判定はサーバーがする
--     ウロ・叛(st_han)    :s2_5「数え終わらぬ者」に勝つ
--     モト・破戒(st_hakai) :s2_rush「ボスラッシュ2」を突破
--     ハジメ・揺(st_yuragi):s2a3・s2b3・s2c3(★3の3つ)をすべてクリア
--     カジ【迎】(st_mukae) :s2_q4「迎えの支度」に勝ち、続けて(60分以内に始めた)s2_6「迎えに行く」に勝つ
--     レイ・素顔(st_sugao) :上の流れの s2_6 を30ラリー以内に勝つ(ラリー数は端末の申告)
-- 何度流しても同じ結果になる。

insert into public.stage_stamina (stage, cost, exp) values
  ('s2a1', 10, 10), ('s2b1', 10, 10), ('s2c1', 10, 10),
  ('s2a2', 10, 10), ('s2b2', 10, 10), ('s2c2', 10, 10),
  ('s2a3', 20, 200), ('s2b3', 20, 200), ('s2c3', 20, 200),
  ('s2_4', 20, 1000), ('s2_q4', 20, 1000),
  ('s2_5', 25, 2000), ('s2_6', 0, 2000),
  ('s2_rush', 25, 3000)
  on conflict (stage) do update set cost = excluded.cost, exp = excluded.exp;

insert into public.solo_rewards (stage, first, again) values
  ('s2a3', 100, 10), ('s2b3', 100, 10), ('s2c3', 100, 10),
  ('s2_4', 200, 20), ('s2_q4', 200, 20),
  ('s2_5', 1000, 40), ('s2_6', 1000, 40),
  ('s2_rush', 1000, 40)
  on conflict (stage) do update set first = excluded.first, again = excluded.again;

-- 勝ち(記録済み)の挑戦を見せて、二章の仲間を受け取る。戻り値:{ unlocked: 新しく仲間になった id の一覧 }
create or replace function public.story_claim(p_run uuid, p_rally int, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; want text[] := '{}'; got text[] := '{}';
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  select * into r from public.solo_runs where id = p_run and user_id = me;
  if not found or not r.done then return json_build_object('unlocked', got); end if;
  if r.stage = 's2_5' then want := array_append(want, 'st_han'); end if;
  if r.stage = 's2_rush' then want := array_append(want, 'st_hakai'); end if;
  -- ★3の3つは、初回のカケラを受け取った記録(wallet.solo_first)で、すべてクリアしたかを見る
  if r.stage in ('s2a3', 's2b3', 's2c3')
     and exists (select 1 from public.wallet w where w.user_id = me and w.solo_first @> array['s2a3', 's2b3', 's2c3']) then
    want := array_append(want, 'st_yuragi');
  end if;
  if r.stage = 's2_6' and exists (select 1 from public.solo_runs q where q.user_id = me and q.stage = 's2_q4' and q.done
       and q.started_at <= r.started_at and q.started_at > r.started_at - interval '60 minutes') then
    want := array_append(want, 'st_mukae');
    if p_rally between 1 and 30 then want := array_append(want, 'st_sugao'); end if;
  end if;
  if array_length(want, 1) is null then return json_build_object('unlocked', got); end if;
  with ins as (insert into public.unlocks (user_id, id) select me, x from unnest(want) x on conflict do nothing returning id)
  select coalesce(array_agg(id), '{}') into got from ins;
  return json_build_object('unlocked', got);
end $$;

revoke execute on function public.story_claim(uuid, int, text) from public, anon;
grant execute on function public.story_claim(uuid, int, text) to authenticated;
