-- ===== 25回目:ホーム画面から開いたときのプレゼント(1アカウント1回だけ) =====
-- ゲームをスマホのホーム画面に追加して、そこから開いた人に、空間のカケラ100個を1回だけ渡す。
-- 「ホーム画面から開いた」かどうかは端末の申告なので、確かめようがない。そのぶん、1アカウント1回・100個だけにしている。
-- もらった記録。1人1行なので、二度はもらえない
create table if not exists public.a2hs_rewards (
  user_id uuid primary key references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.a2hs_rewards enable row level security;
revoke all on public.a2hs_rewards from anon, authenticated;

-- 受け取る。戻り値は { given: 渡した数(もうもらっていれば 0), shards: いまの所持数 }
create or replace function public.a2hs_claim(p_ver text) returns json
  language plpgsql security definer set search_path = '' as $$
declare me uuid := auth.uid(); n int;
begin
  perform public.ver_check(p_ver);
  if me is null then raise exception 'ログインが必要です'; end if;
  insert into public.wallet (user_id) values (me) on conflict (user_id) do nothing;
  insert into public.a2hs_rewards (user_id) values (me) on conflict do nothing;
  if found then
    update public.wallet set shards = shards + 100, updated_at = now() where user_id = me returning shards into n;
    return json_build_object('given', 100, 'shards', n);
  end if;
  select shards into n from public.wallet where user_id = me;
  return json_build_object('given', 0, 'shards', n);
end $$;
revoke execute on function public.a2hs_claim(text) from public, anon;
grant execute on function public.a2hs_claim(text) to authenticated;
