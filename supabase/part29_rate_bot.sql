-- ===== 29回目:レート戦でスタミナを使う・レート戦のボット =====
-- ・レート戦(人・ボット)は、始めた時点でスタミナを10使う。足りなければ KS002 で断る(レートも動かない)
-- ・レート戦で相手が20秒見つからないと、ボットと当たる。ボットのレートは自分のレート±50。
--   人との対戦と同じく、始めた時点で「仮の負け」にして、決着の申告で直す(申告は1つの対戦で1回だけ)。
--   勝ったらカケラ30(ランク戦の勝ちと同じ)。
-- 何度流しても同じ結果になる。

-- レート戦のスタミナ(中だけで使う)
create or replace function public.rate_stamina_take(me uuid) returns void
  language plpgsql security definer set search_path = '' as $$
declare st record;
begin
  select * into st from public.stamina_sync(me);
  if st.val < 10 then raise exception 'スタミナが足りません' using errcode = 'KS002'; end if;
  update public.wallet set stamina = st.val - 10,
    stamina_at = case when st.val >= st.mx then now() else stamina_at end where user_id = me;
end $$;
revoke execute on function public.rate_stamina_take(uuid) from public, anon, authenticated;

-- 人とのレート戦:始めた時点でスタミナを10使う(それ以外は前と同じ)
create or replace function public.rate_start(p_key text, p_foe uuid, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  x uuid; y uuid; m public.matches; is_a boolean;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  if p_foe is null or p_foe = me then raise exception '相手が正しくありません'; end if;
  x := least(me, p_foe); y := greatest(me, p_foe); is_a := (me = x);
  if not exists (select 1 from public.matches where a = x and b = y and key = p_key)
     and (select count(*) from public.matches where a = x and b = y and a_started and b_started and created_at > now() - interval '1 day') >= 5 then
    raise exception '同じ相手とのレート戦は1日5回までです' using errcode = 'KS001';
  end if;
  insert into public.matches (key, a, b, a_base, b_base)
    select p_key, x, y, pa.rating, pb.rating from public.profiles pa, public.profiles pb where pa.id = x and pb.id = y
    on conflict do nothing;
  select * into m from public.matches where a = x and b = y and key = p_key for update;
  if not found then raise exception '相手のアカウントが見つかりません'; end if;
  if m.created_at < now() - interval '10 minutes' then raise exception 'この対戦には、もう参加できません'; end if;
  if is_a and not m.a_started then
    perform public.rate_stamina_take(me);
    update public.matches set a_started = true, a_applied = 0 where a = x and b = y and key = p_key;
    perform public.rate_apply(me, m.a_base, m.b_base, null, 0);
  elsif not is_a and not m.b_started then
    perform public.rate_stamina_take(me);
    update public.matches set b_started = true, b_applied = 0 where a = x and b = y and key = p_key;
    perform public.rate_apply(me, m.b_base, m.a_base, null, 0);
  end if;
  return (select json_build_object('rating', rating, 'wins', wins, 'losses', losses) from public.profiles where id = me);
end $$;
revoke execute on function public.rate_start(text, uuid, text) from public, anon;
grant execute on function public.rate_start(text, uuid, text) to authenticated;

-- ボットとのレート戦の記録
create table if not exists public.bot_matches (
  user_id uuid not null references auth.users on delete cascade,
  key text not null,
  my_base int not null,
  foe_base int not null,
  applied real,
  claimed boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (user_id, key)
);
alter table public.bot_matches enable row level security;
revoke all on public.bot_matches from anon, authenticated;

-- ボットとのレート戦を始める:スタミナ10を使い、仮の負けにする。戻り値は自分のレートと、ボットのレート(foe_r)
create or replace function public.bot_rate_start(p_key text, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); bm public.bot_matches; r int;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  if p_key is null or length(p_key) > 100 then raise exception '対戦の情報が正しくありません'; end if;
  select * into bm from public.bot_matches where user_id = me and key = p_key;
  if not found then
    delete from public.bot_matches where user_id = me and created_at < now() - interval '7 days';
    perform public.rate_stamina_take(me);
    select rating into r from public.profiles where id = me;
    if r is null then raise exception 'アカウントが見つかりません'; end if;
    insert into public.bot_matches (user_id, key, my_base, foe_base, applied)
      values (me, p_key, r, greatest(100, r + floor(random() * 101)::int - 50), 0)
      returning * into bm;
    perform public.rate_apply(me, bm.my_base, bm.foe_base, null, 0);
  end if;
  return (select json_build_object('rating', rating, 'wins', wins, 'losses', losses, 'foe_r', bm.foe_base) from public.profiles where id = me);
end $$;
revoke execute on function public.bot_rate_start(text, text) from public, anon;
grant execute on function public.bot_rate_start(text, text) to authenticated;

-- ボットとのレート戦の決着(1回だけ)。始めて15秒たたない「勝ち」「引き分け」は負けのまま。勝ったらカケラ30
create or replace function public.bot_rate_finish(p_key text, p_score real, p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); bm public.bot_matches; give int := 0; sh int;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  if p_score is null or p_score not in (0, 0.5, 1) then raise exception '結果が正しくありません'; end if;
  select * into bm from public.bot_matches where user_id = me and key = p_key for update;
  if found and not bm.claimed and bm.created_at > now() - interval '3 hours' then
    if p_score > 0 and bm.created_at > now() - interval '15 seconds' then p_score := 0; end if;
    perform public.rate_apply(me, bm.my_base, bm.foe_base, bm.applied, p_score);
    update public.bot_matches set applied = p_score, claimed = true where user_id = me and key = p_key;
    if p_score = 1 then
      insert into public.wallet (user_id) values (me) on conflict (user_id) do nothing;
      update public.wallet set shards = shards + 30, updated_at = now() where user_id = me;
      give := 30;
    end if;
  end if;
  select shards into sh from public.wallet where user_id = me;
  return (select json_build_object('rating', rating, 'wins', wins, 'losses', losses, 'given', give, 'shards', coalesce(sh, 0)) from public.profiles where id = me);
end $$;
revoke execute on function public.bot_rate_finish(text, real, text) from public, anon;
grant execute on function public.bot_rate_finish(text, real, text) to authenticated;
