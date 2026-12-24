# Putting the website live (P10-02)

**Address:** `https://oddpool.paulnixon.in`, a subdomain of the owner's domain. **Status:** live since 2026-12-22. Steps 1 to 4 are done; step 5 waits for the App Store.

**Last published:** 2026-12-23, with the owner's yes. The live pages match the repository, use the words of ADR 0010 and count visits (ADR 0011). Publishing again needs a new yes.

**Not published yet:** the redesign of P10-17 (app screenshots, pool picker, motion).

**To update it:** build and check as in step 1. In an empty folder outside the repo, put `site/vercel.json` and the contents of `site/dist` in a subfolder named `public`. There run `vercel link --project oddpool --yes`, delete the `.env.local` it creates, and run `vercel deploy --prod`.

`site/vercel.json` gives Vercel a build step that does nothing. Without it Vercel publishes the files at once, skips adding the visit counter, and `/_vercel/insights/script.js` answers 404. Check that address after each publish.

App Store Connect asks for two addresses:

| Field | Address |
| ----- | ------- |
| Privacy Policy URL | `https://oddpool.paulnixon.in/privacy.html` |
| Support URL | `https://oddpool.paulnixon.in/support.html` |

The home page can go in the optional Marketing URL field.

## Where things are
- **Hosting:** Vercel, which already serves `paulnixon.in`. The site gets a project of its own, so the main website is not touched.
- **DNS:** GoDaddy. `paulnixon.in` is already verified in Vercel.

## Steps
1. **Agent, after the owner says yes:** `python3 site/build.py --prelaunch`, `python3 scripts/check-site.py --prelaunch`, upload `site/dist` as the Vercel project `oddpool`, and add `oddpool.paulnixon.in` to it.
2. **Owner, in GoDaddy:**
   1. Sign in and open Domain Portfolio, then `paulnixon.in`, then DNS.
   2. Choose Add New Record.
   3. Type `CNAME`, Name `oddpool`, Value `cname.vercel-dns.com`, TTL as offered.
   4. Save. Change no other record.
3. **Agent:** wait for the address to answer over HTTPS, then check every page and link there.
4. **Agent:** add the link to the full policy in Settings, Privacy. Apple asks for it in the app.
5. **When the app is on sale:** set `APP_STORE_URL` in `site/config.py`, build with `--release` and upload again.

## Promises the policy makes in the owner's name
- Support emails are used only to reply, and are not passed on.
- On request, the messages are deleted from the mailbox, by hand and from the bin too.
- If a later version collects data, the app asks first.
- The policy shows the owner's name and support address in public.
