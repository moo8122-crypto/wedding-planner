-- 우리 결혼 준비: Supabase 설정 (SQL Editor에 통째로 붙여넣고 Run)
create table if not exists public.items (
  kind text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (kind, id)
);
alter table public.items enable row level security;
alter table public.items replica identity full;

drop policy if exists "couple read" on public.items;
drop policy if exists "couple insert" on public.items;
drop policy if exists "couple update" on public.items;
drop policy if exists "couple delete" on public.items;
create policy "couple read" on public.items for select to authenticated using (true);
create policy "couple insert" on public.items for insert to authenticated with check (true);
create policy "couple update" on public.items for update to authenticated using (true) with check (true);
create policy "couple delete" on public.items for delete to authenticated using (true);

do $$ begin
  alter publication supabase_realtime add table public.items;
exception when duplicate_object then null; end $$;

insert into storage.buckets (id, name, public) values ('photos', 'photos', true)
on conflict (id) do update set public = true;
drop policy if exists "couple upload photos" on storage.objects;
drop policy if exists "couple delete photos" on storage.objects;
create policy "couple upload photos" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "couple delete photos" on storage.objects for delete to authenticated using (bucket_id = 'photos');

-- 처음 넣어 둔 할 일, 견적 항목, 메모
insert into public.items (kind, id, data) values
('notes', 'n1', '{"at":7,"body":"2024~2026년에 혼인신고한 부부는 1인당 50만원(부부 합산 100만원) 세액공제, 생애 1회.\n2026년 12월 31일까지 신고한 경우가 대상이라 결혼식이 내년이면 신고 시점을 미리 정해 두세요. 제도 연장 여부는 국세청 공지로 확인.","pin":true,"tag":"혜택·지원","title":"결혼 세액공제 (혼인신고 기한 확인)"}'::jsonb),
('notes', 'n2', '{"at":6,"body":"신혼부부 특별공급, 정책 대출(디딤돌·버팀목·신생아 특례 등)은 혼인 기간과 부부 합산 소득 기준이 있어요.\n신청하려는 상품의 기준을 먼저 보고 신고 시점을 정하세요. 집 계약 일정과 같이 보는 게 좋아요.","pin":false,"tag":"혜택·지원","title":"혼인신고 시기와 대출·청약"}'::jsonb),
('notes', 'n3', '{"at":5,"body":"혼인신고일 전후 2년 안에 부모님께 받는 증여는 기본 공제 5천만원에 1억원이 추가로 공제돼요(각자, 10년 합산 기준). 큰 금액이면 세무 상담 받아 보기.","pin":false,"tag":"혜택·지원","title":"혼인 증여재산 공제"}'::jsonb),
('notes', 'n4', '{"at":4,"body":"보증인원과 1인 식대\n대관료, 포함·불포함 항목 (꽃장식, 음향, 폐백실, 원판)\n날짜 변경·취소 위약금\n주차 대수와 무료 시간\n예식 간격 (앞뒤 예식과 겹치는지)","pin":false,"tag":"계약 주의","title":"예식장 계약 전 확인할 것"}'::jsonb),
('notes', 'n5', '{"at":3,"body":"드레스 피팅비, 헬퍼비, 얼리스타트비, 원본·수정본 비용, 앨범·액자 추가 등. 계약서에 금액을 적어 달라고 하기.","pin":false,"tag":"계약 주의","title":"스드메 추가금 미리 물어보기"}'::jsonb),
('notes', 'n6', '{"at":2,"body":"종이 청첩장은 6~8주 전, 모바일 청첩장은 4주 전쯤이 무난해요. 어른들께는 종이로 직접.","pin":false,"tag":"팁","title":"청첩장 돌리는 시기"}'::jsonb),
('quotes', 'q01', '{"at":1,"cat":"예식장","memo":"","name":"웨딩홀 대여비","o":1,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q02', '{"at":2,"cat":"예식장","memo":"단가는 만원 단위 (6만5천원 → 6.5)","name":"식대 (1인 단가 × 보증인원)","o":2,"paid":0,"price":0,"qty":200,"vendor":""}'::jsonb),
('quotes', 'q03', '{"at":3,"cat":"예식장","memo":"","name":"꽃장식·연출 추가","o":3,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q04', '{"at":4,"cat":"스드메","memo":"","name":"스드메 패키지","o":4,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q05', '{"at":5,"cat":"스드메","memo":"","name":"스드메 추가금 (피팅비·헬퍼비·원본)","o":5,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q06', '{"at":6,"cat":"촬영·영상","memo":"","name":"본식 스냅","o":6,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q07', '{"at":7,"cat":"촬영·영상","memo":"","name":"본식 영상","o":7,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q08', '{"at":8,"cat":"신혼여행","memo":"","name":"신혼여행 (항공·숙소)","o":8,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q09', '{"at":9,"cat":"예물·예단","memo":"","name":"예물 (반지)","o":9,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q10', '{"at":10,"cat":"신혼집·혼수","memo":"","name":"혼수 가전·가구","o":10,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q11', '{"at":11,"cat":"청첩장·답례품","memo":"","name":"청첩장","o":11,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q12', '{"at":12,"cat":"청첩장·답례품","memo":"","name":"답례품","o":12,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('quotes', 'q13', '{"at":13,"cat":"기타","memo":"","name":"사회·축가 사례","o":13,"paid":0,"price":0,"qty":1,"vendor":""}'::jsonb),
('tasks', 't01', '{"cat":"가족·행사","done":false,"memo":"","o":1,"phase":"p12","title":"양가 부모님께 결혼 의사 알리기","who":"함께"}'::jsonb),
('tasks', 't02', '{"cat":"가족·행사","done":false,"memo":"","o":2,"phase":"p12","title":"상견례 날짜·장소 정하기","who":"함께"}'::jsonb),
('tasks', 't03', '{"cat":"기타","done":false,"memo":"","o":3,"phase":"p12","title":"전체 예산과 양가 분담 정하기","who":"함께"}'::jsonb),
('tasks', 't04', '{"cat":"예식장","done":false,"memo":"","o":4,"phase":"p12","title":"예식 희망 시기·지역·하객 규모 정하기","who":"함께"}'::jsonb),
('tasks', 't05', '{"cat":"스드메","done":false,"memo":"","o":5,"phase":"p12","title":"웨딩플래너 이용 여부 정하기 (박람회 방문)","who":"함께"}'::jsonb),
('tasks', 't06', '{"cat":"예식장","done":false,"memo":"보증인원, 1인 식대, 대관료, 위약금, 주차 확인","o":6,"phase":"p12","title":"예식장 투어 후 계약","who":"함께"}'::jsonb),
('tasks', 't07', '{"cat":"스드메","done":false,"memo":"","o":7,"phase":"p9","title":"스튜디오·드레스·메이크업(스드메) 계약","who":"함께"}'::jsonb),
('tasks', 't08', '{"cat":"스드메","done":false,"memo":"","o":8,"phase":"p9","title":"본식 스냅·영상 업체 계약","who":"함께"}'::jsonb),
('tasks', 't09', '{"cat":"신혼여행","done":false,"memo":"","o":9,"phase":"p9","title":"신혼여행지 정하고 항공·숙소 예약","who":"함께"}'::jsonb),
('tasks', 't10', '{"cat":"신혼집·혼수","done":false,"memo":"","o":10,"phase":"p9","title":"신혼집 지역·예산 정하고 알아보기","who":"함께"}'::jsonb),
('tasks', 't11', '{"cat":"서류·혜택","done":false,"memo":"","o":11,"phase":"p9","title":"신혼부부 대출·청약 자격 확인","who":"함께"}'::jsonb),
('tasks', 't12', '{"cat":"스드메","done":false,"memo":"","o":12,"phase":"p6","title":"웨딩 촬영 (리허설 촬영)","who":"함께"}'::jsonb),
('tasks', 't13', '{"cat":"예물·예단","done":false,"memo":"","o":13,"phase":"p6","title":"예물(반지·시계) 정하기","who":"함께"}'::jsonb),
('tasks', 't14', '{"cat":"예물·예단","done":false,"memo":"","o":14,"phase":"p6","title":"예단·함 진행 여부 양가와 정하기","who":"함께"}'::jsonb),
('tasks', 't15', '{"cat":"신혼집·혼수","done":false,"memo":"","o":15,"phase":"p6","title":"혼수 가전·가구 리스트 만들고 비교","who":"함께"}'::jsonb),
('tasks', 't16', '{"cat":"스드메","done":false,"memo":"","o":16,"phase":"p6","title":"신랑 예복 맞춤","who":"신랑"}'::jsonb),
('tasks', 't17', '{"cat":"가족·행사","done":false,"memo":"","o":17,"phase":"p6","title":"양가 어머님 한복 대여·맞춤","who":"함께"}'::jsonb),
('tasks', 't18', '{"cat":"신혼집·혼수","done":false,"memo":"","o":18,"phase":"p6","title":"신혼집 계약","who":"함께"}'::jsonb),
('tasks', 't19', '{"cat":"청첩장·하객","done":false,"memo":"","o":19,"phase":"p3","title":"청첩장 디자인·문구 정하고 주문 (모바일 포함)","who":"함께"}'::jsonb),
('tasks', 't20', '{"cat":"청첩장·하객","done":false,"memo":"","o":20,"phase":"p3","title":"하객 명단 정리 (양가 각각)","who":"함께"}'::jsonb),
('tasks', 't21', '{"cat":"스드메","done":false,"memo":"","o":21,"phase":"p3","title":"본식 드레스 셀렉·가봉","who":"신부"}'::jsonb),
('tasks', 't22', '{"cat":"가족·행사","done":false,"memo":"","o":22,"phase":"p3","title":"사회자·축가·주례 부탁","who":"함께"}'::jsonb),
('tasks', 't23', '{"cat":"신혼집·혼수","done":false,"memo":"","o":23,"phase":"p3","title":"혼수 주문하고 배송일을 입주일에 맞추기","who":"함께"}'::jsonb),
('tasks', 't24', '{"cat":"신혼여행","done":false,"memo":"","o":24,"phase":"p3","title":"여권 유효기간 확인, 필요하면 비자·ESTA 신청","who":"함께"}'::jsonb),
('tasks', 't25', '{"cat":"청첩장·하객","done":false,"memo":"","o":25,"phase":"p1","title":"청첩장 전달 모임 일정 잡기","who":"함께"}'::jsonb),
('tasks', 't26', '{"cat":"예식장","done":false,"memo":"","o":26,"phase":"p1","title":"식순·입장 음악·영상 확정","who":"함께"}'::jsonb),
('tasks', 't27', '{"cat":"예식장","done":false,"memo":"","o":27,"phase":"p1","title":"보증인원·식권 수 확정","who":"함께"}'::jsonb),
('tasks', 't28', '{"cat":"청첩장·하객","done":false,"memo":"","o":28,"phase":"p1","title":"답례품 준비","who":"함께"}'::jsonb),
('tasks', 't29', '{"cat":"스드메","done":false,"memo":"","o":29,"phase":"p1","title":"부케·부토니에 주문","who":"함께"}'::jsonb),
('tasks', 't30', '{"cat":"기타","done":false,"memo":"","o":30,"phase":"p1","title":"피부·헤어 관리","who":"함께"}'::jsonb),
('tasks', 't31', '{"cat":"가족·행사","done":false,"memo":"","o":31,"phase":"w2","title":"축의대·안내 맡아줄 사람 부탁","who":"함께"}'::jsonb),
('tasks', 't32', '{"cat":"가족·행사","done":false,"memo":"","o":32,"phase":"w2","title":"폐백·이바지 여부 확정","who":"함께"}'::jsonb),
('tasks', 't33', '{"cat":"스드메","done":false,"memo":"","o":33,"phase":"w2","title":"웨딩슈즈 길들이기","who":"함께"}'::jsonb),
('tasks', 't34', '{"cat":"신혼여행","done":false,"memo":"","o":34,"phase":"w2","title":"신혼여행 짐 싸기·환전","who":"함께"}'::jsonb),
('tasks', 't35', '{"cat":"기타","done":false,"memo":"","o":35,"phase":"w2","title":"업체별 잔금 금액·지급 방법 정리","who":"함께"}'::jsonb),
('tasks', 't36', '{"cat":"예식장","done":false,"memo":"","o":36,"phase":"w1","title":"업체별 최종 확인 연락 (시간·장소)","who":"함께"}'::jsonb),
('tasks', 't37', '{"cat":"가족·행사","done":false,"memo":"","o":37,"phase":"w1","title":"당일 준비물 챙기기 (반지, 서약서, 봉투)","who":"함께"}'::jsonb),
('tasks', 't38', '{"cat":"가족·행사","done":false,"memo":"","o":38,"phase":"w1","title":"사회자·도우미와 동선 맞추기","who":"함께"}'::jsonb),
('tasks', 't39', '{"cat":"스드메","done":false,"memo":"","o":39,"phase":"d0","title":"메이크업샵 도착 시간 지키기","who":"함께"}'::jsonb),
('tasks', 't40', '{"cat":"예식장","done":false,"memo":"","o":40,"phase":"d0","title":"식대 정산·축의금 수령","who":"함께"}'::jsonb),
('tasks', 't41', '{"cat":"서류·혜택","done":false,"memo":"신고 시점에 따라 대출·청약·세금 혜택이 달라질 수 있어요. 알아둘 것 탭 참고","o":41,"phase":"after","title":"혼인신고","who":"함께"}'::jsonb),
('tasks', 't42', '{"cat":"서류·혜택","done":false,"memo":"","o":42,"phase":"after","title":"전입신고·주소 변경 등 행정 처리","who":"함께"}'::jsonb),
('tasks', 't43', '{"cat":"청첩장·하객","done":false,"memo":"","o":43,"phase":"after","title":"하객 감사 인사","who":"함께"}'::jsonb),
('tasks', 't44', '{"cat":"스드메","done":false,"memo":"","o":44,"phase":"after","title":"웨딩 사진·영상 원본 받기","who":"함께"}'::jsonb)
on conflict (kind, id) do nothing;
