-- SWE334 семинар: "Кофе хамт уух уу?" хэсгийн хүснэгт
-- Supabase → SQL Editor → New query дээр бүгдийг нь хуулж Run дарна.

create table if not exists public.supporters (
  id         bigint generated always as identity primary key,
  name       text not null check (char_length(trim(name)) between 1 and 40),
  message    text check (message is null or char_length(message) <= 200),
  cups       int  not null check (cups in (1, 2, 4)),
  created_at timestamptz not null default now()
);

-- RLS асаана. anon key нийтэд харагддаг тул хамгаалалт энд хийгдэнэ.
alter table public.supporters enable row level security;

-- Хэн ч жагсаалтыг уншиж болно
create policy "supporters are public"
  on public.supporters for select
  to anon, authenticated
  using (true);

-- Хэн ч шинэ мөр нэмж болно (засах, устгах эрхгүй)
create policy "anyone can join for coffee"
  on public.supporters for insert
  to anon, authenticated
  with check (true);

-- Шинэ хүн нэмэгдэхэд бусад зочдын дэлгэц шууд шинэчлэгдэнэ
alter publication supabase_realtime add table public.supporters;
