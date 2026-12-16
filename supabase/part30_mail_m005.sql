-- メール m005「気まぐれログインボーナス」:空間のカケラ600個(index.html の MAILS と同じ id)
insert into public.mail_gifts (id, shards) values ('m005', 600) on conflict (id) do nothing;
