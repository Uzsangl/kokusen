-- ===== 31回目:第三章をみんなに公開 =====
-- ・三章のステージのスタミナ・経験値と、カケラ(初回/2回目から)。index.html の stageStamina()・STAGES の reward と同じ
-- ・三章の仲間2人は、勝ちを記録したあと(solo_reward 済み)に story_claim で仲間になる。判定はサーバーがする
--     カジ【今】(st_ima)        :s3_q4「記録の稽古」に勝ち、続けて(60分以内に始めた最初の)s3_q5「今を守る」に40ラリー以内で勝つ
--     ツル・極眼(st_kyokugan)   :s3_6「もう決まってるよ」でツル・極眼を倒しきる(HP50%まで削ったあと全滅したときは付かない。端末の申告)
-- ・story_claim に p_kill(倒しきったか)を足した。前の3つの引数の形も残す(中で p_kill=false で呼ぶ)
-- 何度流しても同じ結果になる。

insert into public.stage_stamina (stage, cost, exp) values
  ('s3a1', 10, 10), ('s3b1', 10, 10), ('s3c1', 10, 10),
  ('s3a2', 10, 10), ('s3b2', 10, 10), ('s3c2', 10, 10),
  ('s3a4', 20, 1000), ('s3b4', 20, 1000), ('s3c4', 20, 1000), ('s3_q4', 20, 1000),
  ('s3_q5', 0, 2000), ('s3_5', 25, 2000), ('s3_6', 25, 3000)
  on conflict (stage) do update set cost = excluded.cost, exp = excluded.exp;

insert into public.solo_rewards (stage, first, again) values
  ('s3a4', 200, 20), ('s3b4', 200, 20), ('s3c4', 200, 20), ('s3_q4', 200, 20),
  ('s3_q5', 1000, 40), ('s3_5', 1000, 40), ('s3_6', 1000, 40)
  on conflict (stage) do update set first = excluded.first, again = excluded.again;

create or replace function public.story_claim(p_run uuid, p_rally int, p_kill boolean, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; q public.solo_runs; want text[] := '{}'; got text[] := '{}';
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  select * into r from public.solo_runs where id = p_run and user_id = me;
  if not found or not r.done then return json_build_object('unlocked', got); end if;
  -- 第二章
  if r.stage = 's2_5' then want := array_append(want, 'st_han'); end if;
  if r.stage = 's2_rush' then want := array_append(want, 'st_hakai'); end if;
  if r.stage in ('s2a3', 's2b3', 's2c3')
     and exists (select 1 from public.wallet w where w.user_id = me and w.solo_first @> array['s2a3', 's2b3', 's2c3']) then
    want := array_append(want, 'st_yuragi');
  end if;
  if r.stage = 's2_6' then
    select * into q from public.solo_runs where user_id = me and stage = 's2_q4' and started_at <= r.started_at
      and started_at > r.started_at - interval '60 minutes' order by started_at desc limit 1;
    if found and q.done and not exists (select 1 from public.solo_runs x where x.user_id = me and x.stage = 's2_6'
         and x.started_at > q.started_at and x.started_at < r.started_at) then
      want := array_append(want, 'st_mukae');
      if p_rally between 1 and 30 then want := array_append(want, 'st_sugao'); end if;
    end if;
  end if;
  -- 第三章
  if r.stage = 's3_q5' and p_rally between 1 and 40 then
    select * into q from public.solo_runs where user_id = me and stage = 's3_q4' and started_at <= r.started_at
      and started_at > r.started_at - interval '60 minutes' order by started_at desc limit 1;
    if found and q.done and not exists (select 1 from public.solo_runs x where x.user_id = me and x.stage = 's3_q5'
         and x.started_at > q.started_at and x.started_at < r.started_at) then
      want := array_append(want, 'st_ima');
    end if;
  end if;
  if r.stage = 's3_6' and coalesce(p_kill, false) then want := array_append(want, 'st_kyokugan'); end if;
  if array_length(want, 1) is null then return json_build_object('unlocked', got); end if;
  with ins as (insert into public.unlocks (user_id, id) select me, x from unnest(want) x on conflict do nothing returning id)
  select coalesce(array_agg(id), '{}') into got from ins;
  return json_build_object('unlocked', got);
end $$;

-- 前の形(3つの引数)は、倒しきりなしとして新しい形に回す
create or replace function public.story_claim(p_run uuid, p_rally int, p_ver text) returns json
  language sql security definer set search_path = '' as $$
  select public.story_claim(p_run, p_rally, false, p_ver);
$$;

revoke execute on function public.story_claim(uuid, int, boolean, text) from public, anon;
grant execute on function public.story_claim(uuid, int, boolean, text) to authenticated;
revoke execute on function public.story_claim(uuid, int, text) from public, anon;
grant execute on function public.story_claim(uuid, int, text) to authenticated;
