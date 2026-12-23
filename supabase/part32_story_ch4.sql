-- ===== 32回目:第四章をみんなに公開 =====
-- ・四章のステージのスタミナ・経験値と、カケラ(初回/2回目から)。index.html の stageStamina()・STAGES の reward と同じ
-- ・四章の仲間7人は story_claim で仲間になる。判定はサーバーがする
--     ゼノ【結目】(st_musubime)・ゼノ【逆潮】(st_sakashio)・ゼノ【欠月】(st_kakezuki)
--         :s4a「結び直す」・s4b「今の体を治す」・s4c「欠けたままで」を、こちらが1体も倒されずに勝つ(p_perfect。端末の申告)
--     ツル(メビウス)(st_tmobius):s4_5「あたしの席」に、素数のラリー数で勝つ(素数かはここで確かめる)
--     メビウス(st_mobius)      :s4_6「今を守って」に勝つ
--     ハヤ・継矢(st_tsugiya)   :s4_kj「刻を継ぐ者」で1人目のカジを倒す(p_ko。負けてもよいので、勝つ前でも呼べる。端末の申告)
--     カジ【刻破】(st_kokuha)  :s4_kj「刻を継ぐ者」に勝つ
-- ・story_claim に p_perfect・p_ko を足した。前の形(4つ・3つの引数)も残す(中で false として呼ぶ)
-- 何度流しても同じ結果になる。

insert into public.stage_stamina (stage, cost, exp) values
  ('s4a', 20, 1000), ('s4b', 20, 1000), ('s4c', 20, 1000), ('s4_4', 20, 1000),
  ('s4_5', 25, 2000), ('s4_6', 25, 2000), ('s4_kj', 25, 3000)
  on conflict (stage) do update set cost = excluded.cost, exp = excluded.exp;

insert into public.solo_rewards (stage, first, again) values
  ('s4a', 200, 20), ('s4b', 200, 20), ('s4c', 200, 20), ('s4_4', 200, 20),
  ('s4_5', 1000, 40), ('s4_6', 1000, 40), ('s4_kj', 1000, 40)
  on conflict (stage) do update set first = excluded.first, again = excluded.again;

create or replace function public.story_claim(p_run uuid, p_rally int, p_kill boolean, p_perfect boolean, p_ko boolean, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; q public.solo_runs; want text[] := '{}'; got text[] := '{}'; k int; pr boolean;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  select * into r from public.solo_runs where id = p_run and user_id = me;
  if not found then return json_build_object('unlocked', got); end if;
  -- 第四章 番外「刻を継ぐ者」:1人目のカジを倒したら、負けても仲間(試合の途中で呼ぶ。端末の申告)
  if r.stage = 's4_kj' and coalesce(p_ko, false) and not r.done then
    with ins as (insert into public.unlocks (user_id, id) values (me, 'st_tsugiya') on conflict do nothing returning id)
    select coalesce(array_agg(id), '{}') into got from ins;
    return json_build_object('unlocked', got);
  end if;
  if not r.done then return json_build_object('unlocked', got); end if;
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
  -- 第四章
  if coalesce(p_perfect, false) then   -- 3つの道:こちらが1体も倒されずに勝つ(端末の申告)
    if r.stage = 's4a' then want := array_append(want, 'st_musubime'); end if;
    if r.stage = 's4b' then want := array_append(want, 'st_sakashio'); end if;
    if r.stage = 's4c' then want := array_append(want, 'st_kakezuki'); end if;
  end if;
  if r.stage = 's4_5' and p_rally between 2 and 100000 then   -- 「あたしの席」:勝ったときのラリー数が素数
    pr := true; k := 2;
    while k * k <= p_rally loop if p_rally % k = 0 then pr := false; exit; end if; k := k + 1; end loop;
    if pr then want := array_append(want, 'st_tmobius'); end if;
  end if;
  if r.stage = 's4_6' then want := array_append(want, 'st_mobius'); end if;
  if r.stage = 's4_kj' then want := array_append(want, 'st_kokuha'); if coalesce(p_ko, false) then want := array_append(want, 'st_tsugiya'); end if; end if;
  if array_length(want, 1) is null then return json_build_object('unlocked', got); end if;
  with ins as (insert into public.unlocks (user_id, id) select me, x from unnest(want) x on conflict do nothing returning id)
  select coalesce(array_agg(id), '{}') into got from ins;
  return json_build_object('unlocked', got);
end $$;


-- 前の形(4つの引数)は、四章の申告なしとして新しい形に回す
create or replace function public.story_claim(p_run uuid, p_rally int, p_kill boolean, p_ver text) returns json
  language sql security definer set search_path = '' as $$
  select public.story_claim(p_run, p_rally, p_kill, false, false, p_ver);
$$;

revoke execute on function public.story_claim(uuid, int, boolean, boolean, boolean, text) from public, anon;
grant execute on function public.story_claim(uuid, int, boolean, boolean, boolean, text) to authenticated;
revoke execute on function public.story_claim(uuid, int, boolean, text) from public, anon;
grant execute on function public.story_claim(uuid, int, boolean, text) to authenticated;
