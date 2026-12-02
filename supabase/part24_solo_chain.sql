-- ===== 24回目:刻の回廊★5「巻き戻らぬ刻」(r1_5)に勝つと、50%で続けてゼノ【適応】にソロで挑める(xs5) =====
-- ・r1_5 の勝ちを記録したあと(solo_reward 済み)、solo_chain で1回だけくじを引く(50%)。当たりは30分のあいだ1回だけ使える
-- ・xs5 は、当たりを使うときだけ始められる(solo_start)。スタミナは使わない・経験値2000・カケラなし
-- ・xs5 に勝ったら(solo_reward 済み)、solo_chain_claim で仲間になるくじを1回だけ引く(50%で ゼノ【適応】= xeno_adapt)
-- ・古い solo_start(引数2つ)で始めた xs5 は、当たりを使っていないので受け取れない(chained の印がない)

insert into public.stage_stamina (stage, cost, exp) values ('xs5', 0, 2000)
  on conflict (stage) do update set cost = excluded.cost, exp = excluded.exp;

alter table public.solo_runs add column if not exists chained boolean not null default false;

create table if not exists public.solo_chains (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  from_run uuid not null unique,
  hit boolean not null,
  used boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.solo_chains enable row level security;
revoke all on public.solo_chains from anon, authenticated;

create table if not exists public.solo_chain_claims (
  run uuid primary key,
  user_id uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.solo_chain_claims enable row level security;
revoke all on public.solo_chain_claims from anon, authenticated;

-- r1_5 の勝ち(記録済み)1回につき1回だけ、続けて挑めるかのくじ(50%)
create or replace function public.solo_chain(p_run uuid, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; h boolean := random() < 0.5;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  select * into r from public.solo_runs where id = p_run and user_id = me;
  if not found or not r.done or r.stage <> 'r1_5' or r.started_at < now() - interval '3 hours' then return json_build_object('hit', false); end if;
  delete from public.solo_chains where user_id = me and created_at < now() - interval '1 day';
  insert into public.solo_chains (user_id, from_run, hit, used) values (me, p_run, h, not h) on conflict (from_run) do nothing;
  if not found then return json_build_object('hit', false); end if;
  return json_build_object('hit', h);
end $$;

-- ソロの挑戦の開始:xs5 は、30分以内の当たりを1つ使うときだけ始められる(23回目までの決まりはそのまま)
create or replace function public.solo_start(p_stage text, p_party text[], p_ver text) returns uuid
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); rid uuid; c int; st record; ch boolean := false;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  if not exists (select 1 from public.solo_rewards where stage = p_stage)
     and not exists (select 1 from public.unlock_stages where stage = p_stage)
     and not exists (select 1 from public.stage_stamina where stage = p_stage) then return null; end if;
  if exists (select 1 from public.quest_drops where stage = p_stage) and not public.quest_open() then
    raise exception '降臨の時間外です' using errcode = 'QS001';
  end if;
  select cost into c from public.stage_stamina where stage = p_stage;
  if c is not null and c > 0 then
    select * into st from public.stamina_sync(me);
    if st.val < c then raise exception 'スタミナが足りません' using errcode = 'ST001'; end if;
  end if;
  if p_stage = 'xs5' then
    update public.solo_chains set used = true where id = (
      select id from public.solo_chains where user_id = me and hit and not used and created_at > now() - interval '30 minutes'
      order by created_at desc limit 1);
    if not found then raise exception 'この挑戦は始められません' using errcode = 'SC001'; end if;
    ch := true;
  end if;
  delete from public.solo_runs where user_id = me and started_at < now() - interval '1 day';
  insert into public.solo_runs (user_id, stage, party, chained) values (me, p_stage, coalesce(p_party, '{}'), ch) returning id into rid;
  return rid;
end $$;

-- xs5 の勝ち(記録済み)1回につき1回だけ、仲間になるくじ(50%)
create or replace function public.solo_chain_claim(p_run uuid, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); r public.solo_runs; got text[] := '{}';
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  select * into r from public.solo_runs where id = p_run and user_id = me;
  if not found or not r.done or not r.chained or r.stage <> 'xs5' then return json_build_object('unlocked', got); end if;
  insert into public.solo_chain_claims (run, user_id) values (p_run, me) on conflict (run) do nothing;
  if not found then return json_build_object('unlocked', got); end if;
  if random() < 0.5 then
    with ins as (insert into public.unlocks (user_id, id) values (me, 'xeno_adapt') on conflict do nothing returning id)
    select coalesce(array_agg(id), '{}') into got from ins;
  end if;
  return json_build_object('unlocked', got);
end $$;

revoke execute on function public.solo_chain(uuid, text) from public, anon;
grant execute on function public.solo_chain(uuid, text) to authenticated;
revoke execute on function public.solo_chain_claim(uuid, text) from public, anon;
grant execute on function public.solo_chain_claim(uuid, text) to authenticated;
revoke execute on function public.solo_start(text, text[], text) from public, anon;
grant execute on function public.solo_start(text, text[], text) to authenticated;
