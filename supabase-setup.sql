-- Supabase SQL Editor에서 전체 실행
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.characters (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  alias text default '',
  role text default '',
  description text not null,
  tags text[] not null default '{}',
  monogram text default '',
  image_url text,
  sort_order integer not null default 100,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.is_archive_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

alter table public.profiles enable row level security;
alter table public.characters enable row level security;

drop policy if exists "profiles own read" on public.profiles;
create policy "profiles own read" on public.profiles for select to authenticated using (id = auth.uid());

drop policy if exists "characters public read" on public.characters;
create policy "characters public read" on public.characters for select to anon, authenticated using (true);

drop policy if exists "characters admin insert" on public.characters;
create policy "characters admin insert" on public.characters for insert to authenticated with check (public.is_archive_admin());

drop policy if exists "characters admin update" on public.characters;
create policy "characters admin update" on public.characters for update to authenticated using (public.is_archive_admin()) with check (public.is_archive_admin());

drop policy if exists "characters admin delete" on public.characters;
create policy "characters admin delete" on public.characters for delete to authenticated using (public.is_archive_admin());

-- 기본 인물 10명 등록. 중복 실행 방지: name 기준으로 없을 때만 삽입
insert into public.characters (name,alias,role,description,tags,monogram,sort_order)
select v.name,v.alias,v.role,v.description,v.tags,v.monogram,v.sort_order
from (values
('컨텐츠의 마왕','컨텐츠 엘','인간과 고룡의 혼혈에서 시작한 백령룡','인간과 고룡의 혼혈에서 시작하여 상실의 고룡을 거쳐 현재 백령룡의 모습을 지닌 존재. 과거의 강대한 힘을 스스로 봉인한 은퇴자이며, 독특한 존재적 위치와 과거를 지닌다.',array['dragon','magic'],'CE',1),
('도파민','','향락과 관련된 악마적 존재','향락과 관련된 악마적 존재 및 9대죄의 구성과 연결되는 인물. 과거와 현재를 아우르는 다양한 관계와 설정을 지니며, 일반적인 인간의 기준으로 설명하기 어려운 존재적 특성을 가지고 있다.',array['magic'],'DP',2),
('리몬이스','','반신반룡의 특성을 지닌 존재','반신반룡의 특성을 지닌 존재로, 경계와 관련된 사도적 설정을 보유한다. 드로잉과 깊은 관계를 맺고 있으며, 독자적인 능력과 존재적 특성을 지닌다.',array['dragon','magic'],'LM',3),
('드로잉','','슬라임 마녀','슬라임 마녀의 특성을 지닌 존재로, 지식과 관련된 사도적 설정을 보유한다. 리몬이스와 서로 깊은 관계를 맺고 있으며, 일반적인 생명체와는 구분되는 구조와 특성을 지닌다.',array['magic'],'DR',4),
('렐루아','','수천만 무장을 축소 운용하는 전투가','수천만에 달하는 무장을 축소하여 운용하는 전투적 특성을 지닌다. 다수의 무장과 전투 능력을 활용하는 독특한 전투 방식과 무장 운용 능력이 특징이다.',array['combat'],'RL',5),
('곡물쿠키','플레버','자캐 플레버와 연결된 주인공','자캐 플레버와 연결된 주인공. 대격변 이후 기존의 신체와 자캐의 신체 및 존재적 특성이 연결되는 경험을 겪으며, 다른 주인공들과 마찬가지로 변화한 현실 속에서 활동한다.',array['magic'],'FL',6),
('이세레후','','게임과 이세계 요소가 결합된 저격수','게임과 이세계적 요소가 결합된 캐릭터 설정을 기반으로 한다. 저격을 중심으로 한 전투 특성을 지니며, 독자적인 캐릭터 구성과 능력 구조를 보유한다.',array['combat'],'IS',7),
('카르팃','','타제국의 공주','타제국의 공주라는 캐릭터 설정을 기반으로 한다. 강력한 신체 능력과 다양한 무기를 다루는 웨폰 마스터적 특성을 지닌다.',array['combat'],'KT',8),
('칠대죄','','일곱 대죄와 연결된 독립적 존재','일곱 대죄와 관련된 특성을 지닌 독립적인 존재. 자동 반격과 풀 카운터 등 독특한 전투 구조를 보유하며, 컨텐츠 엘과 가까운 관계를 맺고 있다.',array['combat','magic'],'7S',9),
('스텔라','시트리에','도파민과 계약한 타락한 수녀','자캐 시트리에와 연결된 주인공. 수녀라는 배경에서 출발했으나 신앙과 기도의 반복에 지루함을 느끼고 타락하여 도파민과 계약을 맺은 캐릭터 설정을 기반으로 한다. 도파민의 힘을 활용하면서도 독자적인 능력 운용을 보여준다.',array['magic'],'ST',10)
) as v(name,alias,role,description,tags,monogram,sort_order)
where not exists (select 1 from public.characters c where c.name=v.name);

-- 관리자 권한 부여는 관리자 계정을 Supabase Authentication에서 만든 뒤 아래를 실행하세요.
-- update public.profiles set role='admin' where id=(select id from auth.users where email='본인 이메일');
-- 위 users에 profiles 행이 없다면 아래처럼 생성/승격:
-- insert into public.profiles(id,role) select id,'admin' from auth.users where email='본인 이메일'
-- on conflict(id) do update set role='admin';
