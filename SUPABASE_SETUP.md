# V0ra setup and publishing

The public storefront is a static site and can be hosted on GitHub Pages. Supabase provides the private admin login, product database and image storage. The admin password is never stored in the website source.

## 1. Create Supabase project and owner

1. Create a Supabase project and keep its database password private.
2. In **Authentication → Users**, add the owner's email and password. Do not add a public sign-up form.
3. Copy the new user's UUID from the Users list.
4. Open **SQL Editor**, run all of [`supabase-setup.sql`](./supabase-setup.sql), then run this query with the owner's UUID:

   ```sql
   insert into public.admin_users (user_id)
   values ('PASTE_OWNER_USER_UUID_HERE')
   on conflict (user_id) do nothing;
   ```

Only users listed in `admin_users` can manage products and style photos. The SQL policies enforce this in the database, not just in the page UI. If this Supabase project was set up earlier, run the updated `supabase-setup.sql` again to create the style-photo table and policies.

## 2. Connect the site

In the Supabase project's **Project Settings → API Keys**, copy the Project URL and the **Publishable key**. In `index.html`, the current project's URL and publishable key are already configured.

The publishable key is designed to be included in a browser app. Never put a **secret key**, database password, or other credentials in the HTML, GitHub, or any public repository. The row-level security policies in the SQL file are what protect admin actions.

## 3. Publish on GitHub Pages

1. Put `index.html`, this setup guide, and `supabase-setup.sql` in the root of a GitHub repository.
2. Push the files to the `main` branch.
3. In the repository, open **Settings → Pages**, choose **Deploy from a branch**, select `main` and `/ (root)`, and save.
4. After GitHub Pages publishes the site, open `https://YOUR-USERNAME.github.io/YOUR-REPOSITORY/#admin` to sign in. The public site has no admin link; direct visitors without the approved Supabase account cannot reach the dashboard or change data.

All customer contact and order links go to [@v0ra.inc_ on Instagram](https://www.instagram.com/v0ra.inc_/). From the admin dashboard, add or edit style photos and captions; they appear at the top of the homepage above the available clothes. Product and style photos are saved in Supabase Storage, and their details are saved in Supabase tables. GitHub Pages itself remains a static host. Update the About copy or branding directly in `index.html` when you want to change the story or look.
