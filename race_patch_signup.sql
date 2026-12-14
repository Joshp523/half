-- DC Half: simpler sign-up (name + shirt; email optional; runner or staff).
-- Run once in Supabase (the same project as the site): SQL Editor > New query > paste > Run. Safe to re-run.
alter table race_registrations alter column email drop not null;
alter table race_registrations alter column city drop not null;
alter table race_registrations alter column emergency_name drop not null;
alter table race_registrations alter column emergency_phone drop not null;
alter table race_registrations alter column waiver drop not null;

alter table race_registrations add column if not exists role text not null default 'runner';
alter table race_registrations add column if not exists shirt_style text;
alter table race_registrations drop constraint if exists race_registrations_role_check;
alter table race_registrations add constraint race_registrations_role_check check (role in ('runner','staff'));
alter table race_registrations drop constraint if exists race_registrations_shirt_style_check;
alter table race_registrations add constraint race_registrations_shirt_style_check
  check (shirt_style in ('long','short','scott') and (shirt_style <> 'scott' or role = 'staff'));
-- runners still agree to the waiver; staff don't need to
alter table race_registrations drop constraint if exists race_registrations_waiver_check;
alter table race_registrations add constraint race_registrations_waiver_check check (role = 'staff' or waiver is true);

-- public list: first name, last initial, runner or staff
drop view if exists race_participants;
create view race_participants as
  select id, first_name, left(last_name, 1) as last_initial, role, created_at
  from race_registrations;
grant select on race_participants to anon, authenticated;
