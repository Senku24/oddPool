"""The one place for everything the owner must set before the website goes live.

Every value below is a placeholder. `python3 site/build.py --release` refuses to build until all
of them are real, and `python3 scripts/check-site.py --release` fails while any is left in a page.
"""

# Where the site will live, with no slash at the end, e.g. "https://<your domain>".
BASE_URL = "https://example.invalid"

# The app's App Store page. App Store Connect shows it once the app record exists.
# Must look like https://apps.apple.com/<country>/app/<name>/id<number>
APP_STORE_URL = "https://example.invalid/app-store-link-NOT-SET"

# Shown on the Support and Privacy pages. Apple needs a real way to reach you (Guideline 1.5).
CONTACT_EMAIL = "contact-address-NOT-SET@example.invalid"

# The person or company named as responsible in the privacy policy.
PUBLISHER = "PUBLISHER-NAME-NOT-SET"
