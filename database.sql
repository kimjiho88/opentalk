-- =====================================================================
--  데이터베이스 설치 코드 (Supabase 전용)
--  사용법: Supabase 화면 왼쪽 [SQL Editor] → 이 내용 전체 복사해서 붙여넣고
--          오른쪽 아래 초록색 [Run] 버튼 한 번만 누르면 끝!
--  (한 번에 다 만들어집니다. 중간에 뭘 누를 필요 없어요.)
-- =====================================================================


-- ① 방문자 수 ----------------------------------------------------------
create table if not exists visitor_count (
  id int primary key default 1,
  count bigint default 0
);
insert into visitor_count (id, count) values (1, 0)
  on conflict (id) do nothing;

-- 방문자 +1 함수 (안전하게 숫자만 올려주는 장치)
create or replace function increment_visitors()
returns bigint language sql security definer as $$
  update visitor_count set count = count + 1 where id = 1
  returning count;
$$;


-- ② 가이드 숙지 인증 댓글 ----------------------------------------------
create table if not exists guide_comments (
  id uuid primary key default gen_random_uuid(),
  nickname text not null,
  content  text not null,
  created_at timestamptz default now()
);


-- ③ 게시판 (공지 / 자유 / 인증 한 곳에서, type으로 구분) ---------------
create table if not exists board_posts (
  id uuid primary key default gen_random_uuid(),
  board_type text not null default 'free',   -- 'notice'(공지) | 'free'(자유) | 'cert'(인증)
  nickname text,
  content  text not null,
  created_at timestamptz default now()
);


-- ④ 드래곤볼 현황 (관리자가 개수 조정, 공개 화면엔 보기만) ------------
create table if not exists dragonball (
  id uuid primary key default gen_random_uuid(),
  nickname text not null,
  balls int default 0,
  updated_at timestamptz default now()
);


-- ⑤ 경고 기록 (관리자 전용) -------------------------------------------
create table if not exists warnings (
  id uuid primary key default gen_random_uuid(),
  date date, nickname text, count int default 1,
  reason text, recorder text, memo text,
  created_at timestamptz default now()
);


-- ⑥ 재입장 기록 (관리자 전용) -----------------------------------------
create table if not exists reentry (
  id uuid primary key default gen_random_uuid(),
  date date, nickname text, type text,   -- 입장 / 퇴장 / 재입장
  total_count int default 0, recorder text, memo text,
  created_at timestamptz default now()
);


-- ⑦ 멤버 활동 기록 (관리자 전용) --------------------------------------
create table if not exists activity_log (
  id uuid primary key default gen_random_uuid(),
  date date, nickname text, polarity text,  -- 긍정 / 부정
  category text, recorder text, content text,
  created_at timestamptz default now()
);


-- ⑧ 공지문 양식 (관리자 전용) -----------------------------------------
create table if not exists notice_templates (
  id uuid primary key default gen_random_uuid(),
  title text, category text, content text,
  created_at timestamptz default now()
);


-- =====================================================================
--  🔒 보안 설정 (이거 꼭 같이 실행하세요)
--  - 공개 정보(댓글·게시판·드래곤볼·방문자): 누구나 보기 가능
--  - 관리자 기록(경고·재입장·활동·공지양식): 로그인한 운영진만
-- =====================================================================

-- 모든 테이블 보안 켜기
alter table guide_comments  enable row level security;
alter table board_posts     enable row level security;
alter table dragonball      enable row level security;
alter table visitor_count   enable row level security;
alter table warnings        enable row level security;
alter table reentry         enable row level security;
alter table activity_log    enable row level security;
alter table notice_templates enable row level security;

-- 방문자 수: 누구나 보기 가능
create policy "방문자 보기" on visitor_count for select using (true);

-- 댓글: 누구나 보기 + 누구나 작성, 삭제는 운영진만
create policy "댓글 보기" on guide_comments for select using (true);
create policy "댓글 작성" on guide_comments for insert with check (true);
create policy "댓글 삭제(운영진)" on guide_comments for delete using (auth.role() = 'authenticated');

-- 게시판: 누구나 보기 + 누구나 작성(공지는 화면에서 운영진만), 삭제는 운영진만
create policy "글 보기" on board_posts for select using (true);
create policy "글 작성" on board_posts for insert with check (true);
create policy "글 삭제(운영진)" on board_posts for delete using (auth.role() = 'authenticated');

-- 드래곤볼: 누구나 보기, 추가/수정/삭제는 운영진만
create policy "드래곤볼 보기" on dragonball for select using (true);
create policy "드래곤볼 관리(운영진)" on dragonball for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- 관리자 전용 4종: 로그인한 운영진만 전부 가능
create policy "경고 운영진" on warnings for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "재입장 운영진" on reentry for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "활동 운영진" on activity_log for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "공지양식 운영진" on notice_templates for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- 끝! 왼쪽 [Table Editor]에 표 8개가 생겼으면 성공입니다 🎉
