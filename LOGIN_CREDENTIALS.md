# FlexPOS Login Credentials

> **Security Note:** This file consolidates login IDs and passwords found in the repository (such as `idk.md` and seed references). Do not commit real credentials to a public repository—consider adding `LOGIN_CREDENTIALS.md` to `.gitignore`.

## Found Login IDs & Passwords

| Role / Context | Login ID (Email) | Password | Source |
| --- | --- | --- | --- |
| Primary / Admin Account | `pithvakaushal24@gmail.com` | `FlexPOS2!K7vR4mQ9xT6nL3pZ8` | `idk.md` (lines 174–175) |
| Unpaired Password Note | *(not specified in file)* | `Q8!vN4#tR2@kM7$zP5xL` | `idk.md` (line 177 comment) |
| Migration / Cashier Reference | `pithvakaushal24+flexpos-migration@gmail.com` | *(not stored in repo)* | `supabase/seeds/20261103_review_demo_modules.sql` (line 149) |

## Demo / Seeded Auth User IDs (No Passwords in Repo)

Per `docs/review-demo-data.md`, the demo and showcase seeds reuse three existing `flexpos-2` Supabase Auth users; their passwords are **not** stored in this repository:

| User UUID | Seeded Demo Role | Source |
| --- | --- | --- |
| `01331716-1fbd-4780-bc16-b4dba20a96aa` | Owner | `supabase/seeds/20261103_review_demo_data.sql` |
| `b19328a2-ac43-4291-8ff1-615d153b0b0f` | Cashier | `supabase/seeds/20261103_review_demo_data.sql` |
| `73558bcb-8f47-4e36-9c3e-2ff4f7f16d98` | Branch Manager | `supabase/seeds/20261103_review_demo_data.sql` |
