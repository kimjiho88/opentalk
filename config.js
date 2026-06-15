// =====================================================================
//  ⚙️  설정 파일 — 여기 딱 2줄만 내 것으로 바꾸면 됩니다!
// =====================================================================
//
//  Supabase에서 받은 값 2개를 아래 따옴표 사이에 붙여넣으세요.
//  (가이드 "STEP 5"에 어디서 받는지 그림처럼 적어뒀어요)
//
//  ⚠️ 따옴표 " " 는 지우지 말고, 그 안의 글자만 바꾸세요.
//
// =====================================================================

const SUPABASE_URL = "https://gsfviaiypcraavaujjeg.supabase.co/rest/v1/
";

const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdzZnZpYWl5cGNyYWF2YXVqamVnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE1MDM4NDIsImV4cCI6MjA5NzA3OTg0Mn0.fa-tvC8eDNoqGljxzeKscblTBmmuF9lqmjmlpfbPreU";

// ---- 아래는 건드리지 마세요 (자동으로 연결해주는 부분) ----
const sb = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
