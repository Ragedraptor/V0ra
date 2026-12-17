create table if not exists public.admin_users (
  user_id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  price numeric(12, 2) not null check (price >= 0),
  sizes text[] not null,
  image_path text not null,
  sold_out boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.style_posts (
  id uuid primary key default gen_random_uuid(),
  caption text not null default '' check (char_length(caption) <= 160),
  image_path text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.shop_settings (
  id integer primary key check (id = 1),
  currency text not null default ''
);

alter table public.admin_users enable row level security;
alter table public.products enable row level security;
alter table public.style_posts enable row level security;
alter table public.shop_settings enable row level security;

drop policy if exists "Admins can read their own membership" on public.admin_users;
create policy "Admins can read their own membership"
  on public.admin_users for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "Anyone can read products" on public.products;
create policy "Anyone can read products"
  on public.products for select to anon, authenticated
  using (true);

drop policy if exists "Admins can insert products" on public.products;
create policy "Admins can insert products"
  on public.products for insert to authenticated
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Admins can update products" on public.products;
create policy "Admins can update products"
  on public.products for update to authenticated
  using (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Admins can delete products" on public.products;
create policy "Admins can delete products"
  on public.products for delete to authenticated
  using (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Anyone can read style photos" on public.style_posts;
create policy "Anyone can read style photos"
  on public.style_posts for select to anon, authenticated
  using (true);

drop policy if exists "Admins can insert style photos" on public.style_posts;
create policy "Admins can insert style photos"
  on public.style_posts for insert to authenticated
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Admins can update style photos" on public.style_posts;
create policy "Admins can update style photos"
  on public.style_posts for update to authenticated
  using (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Admins can delete style photos" on public.style_posts;
create policy "Admins can delete style photos"
  on public.style_posts for delete to authenticated
  using (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Anyone can read shop settings" on public.shop_settings;
create policy "Anyone can read shop settings"
  on public.shop_settings for select to anon, authenticated
  using (true);

drop policy if exists "Admins can insert shop settings" on public.shop_settings;
create policy "Admins can insert shop settings"
  on public.shop_settings for insert to authenticated
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

drop policy if exists "Admins can update shop settings" on public.shop_settings;
create policy "Admins can update shop settings"
  on public.shop_settings for update to authenticated
  using (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  ));

grant select on public.products, public.style_posts, public.shop_settings to anon, authenticated;
grant insert, update, delete on public.products, public.style_posts, public.shop_settings to authenticated;
grant select on public.admin_users to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'vora-products',
  'vora-products',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can view Vora product photos" on storage.objects;
create policy "Anyone can view Vora product photos"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'vora-products');

drop policy if exists "Admins can upload Vora product photos" on storage.objects;
create policy "Admins can upload Vora product photos"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'vora-products'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (
      select 1 from public.admin_users where user_id = (select auth.uid())
    )
  );

drop policy if exists "Admins can update Vora product photos" on storage.objects;
create policy "Admins can update Vora product photos"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'vora-products'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (
      select 1 from public.admin_users where user_id = (select auth.uid())
    )
  )
  with check (
    bucket_id = 'vora-products'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (
      select 1 from public.admin_users where user_id = (select auth.uid())
    )
  );

drop policy if exists "Admins can delete Vora product photos" on storage.objects;
create policy "Admins can delete Vora product photos"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'vora-products'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and exists (
      select 1 from public.admin_users where user_id = (select auth.uid())
    )
  );
