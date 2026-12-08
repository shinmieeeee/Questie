create table profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null default '',
  pet_type text not null default 'cat',
  pet_name text not null default 'Mochi',
  onboarded boolean not null default false,
  xp int not null default 0, lvl int not null default 1, coins int not null default 0,
  early int not null default 0, helped int not null default 0,
  theme_mode int not null default 1,            -- 0 light, 1 system, 2 dark
  owned text[] not null default '{"Cozy Rug"}',
  equipped text[] not null default '{"Cozy Rug"}'
);

create table subjects (
  id bigint primary key,
  owner_id uuid not null references auth.users on delete cascade,
  code text not null, name text not null default '', color int not null default 0
);

create table tasks (
  id bigint primary key,
  owner_id uuid not null references auth.users on delete cascade,
  subject_id bigint references subjects(id) on delete set null,
  title text not null, note text not null default '',
  priority int not null default 1, due_date date not null,
  done boolean not null default false, paid boolean not null default false
);

create table groups (
  id uuid primary key default gen_random_uuid(),
  name text not null, description text not null default '',
  code text not null unique,
  pet_type text not null default 'cat', pet_name text not null default 'Mochi',
  lvl int not null default 1, xp int not null default 0,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default now()
);

create table group_members (
  group_id uuid not null references groups on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  display_name text not null default '',
  role text not null default 'member',          -- 'leader' or 'member'
  joined_at timestamptz not null default now(),
  primary key (group_id, user_id)
);

create table quests (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references groups on delete cascade,
  title text not null, description text not null default '',
  start_date date not null, due_date date not null,
  priority int not null default 1, rewarded boolean not null default false,
  archived boolean not null default false,
  deleted boolean not null default false,
  created_at timestamptz not null default now()
);

create table quest_tasks (
  id uuid primary key default gen_random_uuid(),
  quest_id uuid not null references quests on delete cascade,
  title text not null, description text not null default '',
  assigned_to uuid references auth.users on delete set null,
  due_date date not null, priority int not null default 1,
  done boolean not null default false, paid boolean not null default false,
  created_at timestamptz not null default now()
);

create or replace function is_member(gid uuid) returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from group_members where group_id = gid and user_id = auth.uid())
$$;

create or replace function is_quest_member(qid uuid) returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from quests q join group_members m on m.group_id = q.group_id
                 where q.id = qid and m.user_id = auth.uid())
$$;

create or replace function handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, display_name) values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)));
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function handle_new_user();

create or replace function create_group(p_name text, p_desc text, p_pet_type text, p_pet_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare gid uuid; c text; i int; chars text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
begin
  if auth.uid() is null then raise exception 'Not signed in'; end if;
  loop
    c := '';
    for i in 1..6 loop c := c || substr(chars, 1 + floor(random() * length(chars))::int, 1); end loop;
    exit when not exists (select 1 from groups where code = c);
  end loop;
  insert into groups (name, description, code, pet_type, pet_name, created_by)
    values (p_name, p_desc, c, p_pet_type, p_pet_name, auth.uid()) returning id into gid;
  insert into group_members (group_id, user_id, display_name, role)
    values (gid, auth.uid(), coalesce((select display_name from profiles where id = auth.uid()), ''), 'leader');
  return gid;
end $$;

create or replace function join_group(p_code text) returns uuid
language plpgsql security definer set search_path = public as $$
declare gid uuid;
begin
  if auth.uid() is null then raise exception 'Not signed in'; end if;
  select id into gid from groups where code = upper(trim(p_code));
  if gid is null then raise exception 'Group not found'; end if;
  insert into group_members (group_id, user_id, display_name)
    values (gid, auth.uid(), coalesce((select display_name from profiles where id = auth.uid()), ''))
    on conflict do nothing;
  return gid;
end $$;

create or replace function add_group_xp(p_group uuid, p_amount int) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_member(p_group) then raise exception 'Not a member'; end if;
  update groups set lvl = lvl + (xp + p_amount) / 500, xp = (xp + p_amount) % 500 where id = p_group;
end $$;

create or replace function delete_my_account() returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  delete from auth.users where id = auth.uid();
end $$;

revoke execute on function create_group, join_group, add_group_xp, delete_my_account from public, anon;
grant execute on function create_group, join_group, add_group_xp, delete_my_account to authenticated;

alter table profiles      enable row level security;
alter table subjects      enable row level security;
alter table tasks         enable row level security;
alter table groups        enable row level security;
alter table group_members enable row level security;
alter table quests        enable row level security;
alter table quest_tasks   enable row level security;

create policy "own profile read"   on profiles for select using (id = auth.uid());
create policy "own profile write"  on profiles for update using (id = auth.uid());
create policy "own subjects"       on subjects for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "own tasks"          on tasks    for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

create policy "members read group"   on groups        for select using (is_member(id));
create policy "members read members" on group_members for select using (is_member(group_id));
create policy "leave group"          on group_members for delete using (user_id = auth.uid());

create policy "members read quests"   on quests for select using (is_member(group_id));
create policy "members add quests"    on quests for insert with check (is_member(group_id));
create policy "members update quests" on quests for update using (is_member(group_id));
create policy "members delete quests" on quests for delete using (is_member(group_id));

create policy "members read qtasks"   on quest_tasks for select using (is_quest_member(quest_id));
create policy "members add qtasks"    on quest_tasks for insert with check (is_quest_member(quest_id));
create policy "members update qtasks" on quest_tasks for update using (is_quest_member(quest_id));
create policy "members delete qtasks" on quest_tasks for delete using (is_quest_member(quest_id));