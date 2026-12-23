"""The one place for everything the owner must set before the website goes live.

CONTACT_EMAIL and PUBLISHER were set by the owner on 2026-12-22. BASE_URL is a subdomain of the owner's
domain. APP_STORE_URL is still a placeholder: `python3 site/build.py --release` refuses to build until
it is real, and `python3 scripts/check-site.py --release` fails while it is left in a page.
"""

# Where the site will live, with no slash at the end.
BASE_URL = "https://oddpool.paulnixon.in"

# The app's App Store page. App Store Connect shows it once the app record exists.
# Must look like https://apps.apple.com/<country>/app/<name>/id<number>
APP_STORE_URL = "https://example.invalid/app-store-link-NOT-SET"

# Public: shown on the Support and Privacy pages. Apple needs a real way to reach you (Guideline 1.5).
CONTACT_EMAIL = "nixonpaul.dev@gmail.com"

# Public: the person named as responsible in the privacy policy.
PUBLISHER = "Nixon Paul"

# Vercel Web Analytics (ADR 0011). Vercel serves this file from our own address, so it is missing in a local build.
ANALYTICS_SCRIPT = "/_vercel/insights/script.js"
