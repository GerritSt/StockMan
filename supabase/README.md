# The online part of a shared farm

When a farmer invites someone, the records of that farm go online here, so that both phones show the same farm. A farm that nobody was invited to never comes here. The design is in [how two phones share one farm](../docs/architecture/sharing.md).

| File | What it is |
| --- | --- |
| [`migrations/20261228000000_shared_farm.sql`](migrations/20261228000000_shared_farm.sql) | The whole service: five closed tables and nine functions. Read it from top to bottom. |
| [`tests/shared_farm.sql`](tests/shared_farm.sql) | Who can reach a farm, told with Anna, Dora, Ben and the stranger Carl |
| [`tests/run.sh`](tests/run.sh) | Runs that story, lets phones call at the same moment, and tries the guide below |

## Put it online

For Gerrit. About ten minutes. **Use a new, empty project, never the older app's.** The file refuses a project that already has tables. Only invented cattle for now.

1. **Make the project.** On [supabase.com/dashboard](https://supabase.com/dashboard), choose **New project**. Supabase has no region in Africa. Take one in Europe, such as London. It can't be changed later, only by making a new project. Keep the database password in your password manager. The app never needs that password. Leave the other choices as they are.
2. **Paste the file.** Open [the file on GitHub](https://github.com/GerritSt/StockMan/blob/feature/ignus-version/supabase/migrations/20261228000000_shared_farm.sql) and use its copy button. In the project, open **SQL Editor**, paste it and press **Run**. If Supabase asks whether you are sure, go on. It should say that it succeeded. If it shows an error, nothing was changed.
3. **See that it worked.** Paste this in a new query and press **Run**.

```sql
-- Check
select 'Ready: '
  || (select count(*) from pg_tables where schemaname = 'herd' and rowsecurity) || ' closed tables, '
  || count(*) || ' functions, '
  || count(*) filter (where has_function_privilege('anon', oid, 'execute')) || ' open without an account'
from pg_proc
where pronamespace = 'public'::regnamespace and proname in ('share_farm', 'my_farms', 'invite',
  'cancel_invite', 'join_farm', 'farm_people', 'change_person', 'send_records', 'fetch_records');
```

   The answer must be exactly **Ready: 5 closed tables, 9 functions, 0 open without an account**.

4. **Set the sign-in.** Under **Authentication**, open the sign-in providers. Under **Email**, switch off **Confirm email**, because Ignus would never get that email. Leave **anonymous sign-ins** off.
5. **Give the app its address.** Under **Connect** or **Settings > API Keys** are the project's address and its publishable key. Put these two in the settings file on the laptop, as the [plan](../docs/plans/stages/2-field-mvp/mvp-build-plan.md#sign-in) says. Never use the secret key.

### Let people sign in with Google

**Done on 25 December 2026** for StockMan and StockMan Demo, except publishing in step 2: Google asks for a web page first, so the app stays on Testing. These steps are for a new project.

About ten more minutes, and free. Email and password work without it. The app shows **Continue with Google** by itself once this is done, also in an app that is on a phone already.

1. **Tell Google about StockMan.** On [console.cloud.google.com/auth/overview](https://console.cloud.google.com/auth/overview), make a new project named StockMan. Use the app name StockMan and choose **External**. Leave out the logo, because Google first wants to check one.
2. **Who may sign in.** Under **Audience**, choose **Publish app** if Google lets you. It may first ask for a web page and a privacy policy. Then leave it on **Testing**. Google [lets everyone in](https://support.google.com/cloud/answer/15549945) there too, as long as the app only asks for a name and an email address.
3. **Make the client.** Under **Clients**, make one of the type **Web application**. That is right for the phone too, because Google's page opens in the phone's browser. Under **Authorized redirect URIs**, paste the callback address that Supabase shows at **Authentication** > **Sign In / Providers** > **Google**. It ends in `/auth/v1/callback`.
4. **Give Supabase the client.** On that same page of Supabase, switch Google on and paste the client ID and the client secret. The secret belongs only there, never in the app, a chat or Git. Leave **Skip nonce checks** and **Allow users without an email** off.
5. **Let Supabase open the app again.** Under **Authentication** > **URL Configuration** > **Redirect URLs**, add these two lines exactly. The first is StockMan Demo and the second is StockMan. An app with another ID needs its own line.

```
com.svd.stockman.demo://signed-in
com.svd.stockman://signed-in
```

Google's page says "to continue to" and the address of the project, not StockMan. That stays so until StockMan has its own web address. If the browser ends on a page that can't be opened after choosing an account, look at step 5 first.

Supabase may warn that signed-in people can call these functions, or that tables have no policies. Both are meant to be so. Every function first asks who is calling, and nobody can open a table.

A free project pauses after about a week with little use. The phones keep working and send later. Open the dashboard to wake it.

## Take it out again

**This wipes every shared farm that is online.** The records on the phones stay. Paste this in **SQL Editor** and press **Run**. After that the file can be pasted again.

```sql
-- Take out: this wipes every shared farm in this project.
begin;
drop function
  public.share_farm, public.my_farms,
  public.invite, public.cancel_invite, public.join_farm, public.farm_people, public.change_person,
  public.send_records, public.fetch_records;
drop schema herd cascade;
commit;
```

## For the app

Only signed-in people can call these. Everything about one farm is refused for someone who isn't on it.

| Function | Gives back | Good to know |
| --- | --- | --- |
| `share_farm(p_farm, p_name, p_sample, p_person)` | Nothing | Puts a farm online with the caller as farmer. The name has 1 to 80 characters. |
| `my_farms()` | `farm, name, sample, person, profile` | |
| `invite(p_farm, p_profile)` | A code of 8 digits | Farmer and foreman only. Works once, for one day, and only while the person who made it may still invite. |
| `cancel_invite(p_farm, p_code)` | Nothing | Farmer and foreman only |
| `join_farm(p_code, p_person)` | The farm, like `my_farms`. **No row means the code doesn't work.** | Use the `person` it gives back. Someone who returns gets their old one. |
| `farm_people(p_farm)` | `person, profile, removed` | Names are in the records |
| `change_person(p_farm, p_person, p_profile)` | Nothing | Farmer and foreman only. Without a profile it removes the person. |
| `send_records(p_farm, p_records)` | The newest number of the farm | Up to 500 records and 2 million characters, all or none. **Don't fetch from this number,** because others may have sent something before it. |
| `fetch_records(p_farm, p_after)` | `nr, body`, up to 500 in order | Fetch from the last number you received, until nothing comes |

**A record needs five names:** `id`, `farm`, `person` and `device` as UUIDs, and `n`, the number on that phone, from 1. The rest is kept as it is. `farm` must be this farm and `person` the caller. `device` must be new for each farm file, or two accounts on one phone would use the same numbers.

Calling any of them again after a lost reply is safe. Only `invite` then makes a second code.

| Error code | Means |
| --- | --- |
| `42501` | Not signed in, not on this farm (any more), not allowed for this profile, or not your own record |
| `22023` | `too many wrong codes`, `a farm needs a farmer`, `no such person`, `this person was removed`, `too much at once`, `not a list of records`, or `this record was sent before with other content`. The text is exact. |
| Anything else | A fault in the app, such as `23505` for a number that this phone used before. Trying again won't help. |

## Run the checks

```sh
bash supabase/tests/run.sh
```

This needs the programs of PostgreSQL 16 and takes a few seconds. GitHub runs it after every change here. With Docker and the Supabase program it also runs on a local Supabase: `supabase start` in an empty folder, then `bash supabase/tests/run.sh local`.
