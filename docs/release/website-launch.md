# Putting the website live (P10-02)

**Address:** `https://oddpool.paulnixon.in`, a subdomain of the owner's domain. **Status:** built and checked, not published.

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

## Before step 1, the owner agrees to these promises in the policy
- Support emails are used only to reply, and are not passed on.
- On request, the messages are deleted from the mailbox, by hand and from the bin too.
- If a later version collects data, the app asks first.
- The policy shows the owner's name and support address in public.
