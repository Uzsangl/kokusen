-- メール m004「登録者50人突破記念」:空間のカケラ1000個(index.html の MAILS と同じ id)
insert into public.mail_gifts (id, shards) values ('m004', 1000) on conflict (id) do nothing;
