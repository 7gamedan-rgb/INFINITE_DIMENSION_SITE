# INFINITE DIMENSION — 세계관 / 캐릭터 아카이브

정적 HTML/CSS/JavaScript 사이트이며 GitHub Pages에서 바로 호스팅할 수 있습니다. Supabase는 캐릭터 기록 저장 및 관리자 편집 기능에 사용합니다.

## 포함 기능
- HOME / CHARACTERS / WORLD / STORY / ARCHIVE 화면
- 모바일/PC 반응형 메뉴와 화면 전환
- 캐릭터 검색, 분류 필터, 상세 정보 팝업
- 세계관 목차 탭, 연대기, 용어 사전
- Supabase 연결 시 DB의 캐릭터 데이터 표시
- Supabase Auth 관리자 로그인, 캐릭터 추가/수정/삭제
- 초기 캐릭터 10명은 연결 전에도 기본 데이터로 표시

## 1. Supabase 설정
1. Supabase에서 새 프로젝트를 만듭니다.
2. SQL Editor를 열고 `supabase-setup.sql` 전체를 실행합니다.
3. Authentication → Users에서 본인 관리자 계정을 생성합니다.
4. SQL Editor에서 아래 쿼리의 이메일을 본인 이메일로 바꿔 실행합니다.

```sql
insert into public.profiles(id, role)
select id, 'admin' from auth.users where email = '본인 이메일'
on conflict(id) do update set role = 'admin';
```

5. Project Settings → API에서 Project URL과 `anon` / `publishable` 공개 키를 복사합니다.
6. `config.js`의 `YOUR_SUPABASE_PROJECT_URL`, `YOUR_SUPABASE_ANON_KEY`를 실제 값으로 바꿉니다.

**주의:** `service_role` 키는 절대 웹사이트에 넣거나 GitHub에 올리지 마세요. 브라우저에는 anon/public 키만 사용합니다. 관리자 권한은 DB의 `profiles.role='admin'`과 RLS 정책으로 확인합니다.

## 2. GitHub에 올리기
1. ZIP 압축을 풉니다.
2. 저장소의 최상위에 `index.html`, `style.css`, `app.js`, `config.js`, `supabase-setup.sql` 등이 오도록 업로드합니다. 폴더 안에 사이트 폴더가 한 겹 더 들어가지 않도록 주의하세요.
3. GitHub 저장소 → Settings → Pages → Deploy from a branch → `main` / `/(root)` → Save.
4. 배포가 완료되면 Pages 주소로 접속합니다.

## 3. 관리자에서 캐릭터 편집
사이트 오른쪽 위 `관리자` → Supabase Auth 계정으로 로그인합니다. 관리자 권한이 확인되면 캐릭터를 추가·수정·삭제할 수 있습니다. 이미지 URL은 공개 접근 가능한 이미지 주소를 입력합니다.

## 4. 현재 자료 범위 / 추가 입력이 필요한 내용
현재 업로드된 문서에서 확인되는 10명의 주인공 개요, 무한 차원, 캐릭터 세계관, 대격변, 헌터 사회, 5년 후의 시대를 반영했습니다. 각 캐릭터의 상세 능력치·세부 과거·관계도·일러스트는 제공 문서에 상세 정보가 없거나 개요 수준인 부분이 있어 임의로 만들어 넣지 않았습니다. 관리자에서 추가하거나 후속 자료를 받아 확장할 수 있습니다.

## 파일 구조
- `index.html` : 사이트 구조
- `style.css` : 디자인 및 모바일 반응형
- `app.js` : 화면 동작 / 캐릭터 / Supabase 연동
- `config.js` : Supabase 프로젝트 접속 정보
- `supabase-setup.sql` : 테이블, RLS, 초기 캐릭터 데이터
- `seed-characters.json` : 기본 캐릭터 데이터 원본
