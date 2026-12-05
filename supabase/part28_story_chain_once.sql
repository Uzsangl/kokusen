-- ===== 28回目:二章の連戦クエストは「カジ【迎】に勝った直後の1回だけ」 =====
-- 「迎えに行く」(s2_6)でカジ【迎】・レイ・素顔が仲間になるのは、
-- 「迎えの支度」(s2_q4)の勝ちのあと、最初に始めた s2_6 だけ(60分以内)。負けて挑み直したものは数えない。
-- (画面でも、s2_6 は一覧から直接は選べず、再挑戦は「迎えの支度」からになる)
create or replace function public.story_claim(p_run uuid, p_rally int, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; q public.solo_runs; want text[] := '{}'; got text[] := '{}';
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
  if r.stage = 's2_6' then
    -- この挑戦の直前の「迎えの支度」(60分以内)
    select * into q from public.solo_runs where user_id = me and stage = 's2_q4' and started_at <= r.started_at
      and started_at > r.started_at - interval '60 minutes' order by started_at desc limit 1;
    -- それに勝っていて、そのあと最初に始めた s2_6 がこの挑戦なら
    if found and q.done and not exists (select 1 from public.solo_runs x where x.user_id = me and x.stage = 's2_6'
         and x.started_at > q.started_at and x.started_at < r.started_at) then
      want := array_append(want, 'st_mukae');
      if p_rally between 1 and 30 then want := array_append(want, 'st_sugao'); end if;
    end if;
  end if;
  if array_length(want, 1) is null then return json_build_object('unlocked', got); end if;
  with ins as (insert into public.unlocks (user_id, id) select me, x from unnest(want) x on conflict do nothing returning id)
  select coalesce(array_agg(id), '{}') into got from ins;
  return json_build_object('unlocked', got);
end $$;

revoke execute on function public.story_claim(uuid, int, text) from public, anon;
grant execute on function public.story_claim(uuid, int, text) to authenticated;
