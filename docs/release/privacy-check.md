# Privacy policy against Apple's rules (P10-02)

**Date:** 2026-12-22. **Status:** policy rewritten and checked. The policy is live. The items under "To confirm" are open.

The policy is `site/pages/privacy.html`. This is a check against Apple's published pages, not legal advice, and it does not claim that OddPool complies with any privacy law.

## Pages read on 2026-12-22

| Short name | Page |
| ---------- | ---- |
| Guidelines | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), marked "Last Updated: October 16, 2026" |
| Privacy details | [App privacy details on the App Store](https://developer.apple.com/app-store/app-privacy-details/) |
| Manage privacy | [Manage app privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy) |
| Data use | [User privacy and data use](https://developer.apple.com/app-store/user-privacy-and-data-use/) |
| Manifest | [Privacy manifest files](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files) and [Describing use of required reason API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api) |
| Reasons | [Approved reasons for each API](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitypereasons) |
| Version info | [Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) |
| App usage | [App Analytics: app usage](https://developer.apple.com/help/app-store-connect-analytics/engagement/app-usage) |

## Clause by clause

| Requirement, in short | Apple page | Where we answer it | Met |
| --------------------- | ---------- | ------------------ | --- |
| Link to the policy in App Store Connect | Guidelines 5.1.1(i), Manage privacy | Needs a public URL | Yes, `https://oddpool.paulnixon.in/privacy.html`; to be entered there |
| Link to the policy in the app, easy to reach | Guidelines 5.1.1(i) | Settings, Privacy | Yes |
| Say what data is collected, if any | Guidelines 5.1.1(i) | "What the app collects": nothing | Yes |
| Say how it is collected | Guidelines 5.1.1(i) | Nothing from the app. "If you email us" says what an email gives us | Yes |
| Say all uses of it | Guidelines 5.1.1(i) | "What the app collects", "What Apple can show us", "If you email us" | Yes |
| Confirm that third parties the app shares data with protect it equally | Guidelines 5.1.1(i) | "Who else gets your data": the app shares with no one, so there is no third party to confirm. Google holds support emails, which people send outside the app | Yes for the app |
| Explain keeping and deleting data | Guidelines 5.1.1(i) | "How long it is kept, and how to delete it". Emails: "If you email us" | Yes |
| Say how to withdraw consent or ask for deletion | Guidelines 5.1.1(i) | "Permissions and consent", Erase all data, and an address for deleting emails | Yes |
| Get consent before collecting, and make it easy to withdraw | Guidelines 5.1.1(ii) | Nothing is collected. "Changes and questions" says a later version would ask first | Yes |
| Ask only for the access the app needs | Guidelines 5.1.1(iii), (iv) | "Permissions and consent": none. Pictures use the share sheet | Yes |
| No login without a reason | Guidelines 5.1.1(v) | No accounts | Yes |
| Do not share personal data without permission. Say where it goes, including to AI services | Guidelines 5.1.2(i) | "Who else gets your data": no one | Yes |
| Do not reuse data for another purpose | Guidelines 5.1.2(ii) | Emails are used only to reply and sort out the problem | Yes, if the owner keeps to it |
| Do not build profiles, or identify people from Apple's totals | Guidelines 5.1.2(iii) | "What Apple can show us" gives the only uses | Yes |
| Care with children's data | Guidelines 5.1.4 | "Children". The app is not in the Kids Category and no text says it is for children | Yes |
| Easy way to contact the developer, in the app and at the Support URL | Guidelines 1.5, Version info | The address is on the website's Support and Privacy pages. Settings has an "Email support" button that opens an email and does not show the address | Yes |
| Metadata, including privacy information, must be accurate | Guidelines 2.3 | Policy, store text and label say the same | Checked against the 1.0.0 archive on 2026-12-22 (`app-store-connect.md`) |
| "Collect" means sending data off the device and keeping it longer than needed to answer the request | Privacy details | Data processed only on the device is not collected. OddPool sends nothing | Yes |
| Answer for the label | Manage privacy | Choose "No, we do not collect data from this app". The label is then Data Not Collected | Owner enters it |
| Data from Apple's own services | Privacy details | Developers must say what data about the app they get from Apple services and how they use it. They do not have to disclose what Apple collects. "What Apple can show us" | Yes. See "To confirm" |
| App usage comes only from people who share it with developers | App usage | "What Apple can show us" | Yes |
| Support requests | Privacy details | Emails go through the person's own mail app, not a form in OddPool | See "To confirm" |
| Privacy choices URL | Privacy details, Manage privacy | Optional. Not needed, because there are no choices to manage on a website | Not used |
| Ask before tracking | Data use, Guidelines 5.1.2(i) | No tracking, so no prompt | Yes |
| Manifest lists collected data, tracking and required reason APIs | Manifest | `App/Resources/PrivacyInfo.xcprivacy`: none, none, `UserDefaults` | Yes |
| Approved reason for `UserDefaults` | Reasons | `CA92.1`: only the app itself can read and write it. The widget reads a file in the App Group, not `UserDefaults`, so `1C8F.1` is not needed | Yes |

## Checked in the code

Read on 2026-12-22, and the 1.0.0 archive checked the same day. Read these again if the code changes before the upload.

| Claim in the policy | Where |
| ------------------- | ----- |
| Workouts, pools, draft and Deck position are files in the app's own storage | `App/Persistence/LibraryStore.swift`, `docs/data/schema.md` |
| Damaged files are kept, and Erase all data deletes them too | `LibraryStore.swift`, `eraseAll` |
| Erase all data also resets settings and hints, removes the widget file and ends the Lock Screen display | `App/Root/AppModel.swift`, `eraseAll`; `PreferencesModel.swift`; `HintCoordinator.swift`; `RatingPrompt.swift` |
| From 1.0.1: the date of the first finished workout and the version that last asked for a rating stay in `UserDefaults` | `App/Root/RatingPrompt.swift` (added 2026-12-24; the 1.0.1 archive is not checked yet) |
| Widget file holds plan ID, pool length, lengths, distance, finish wall and date. No workout name, notes or pool name | `WidgetSnapshot.swift` in OddPoolCore |
| Lock Screen shows the pool length, current set and next set. No pool name or notes | `App/LiveActivity/WorkoutActivityAttributes.swift` |
| The two Lock Screen switches exist and work as described | `App/Features/Settings/SettingsScreen.swift`, `WorkoutActivityContent.swift` |
| A shared picture has the workout name and set names, but no pool name or notes | `App/Features/Share/ShareCard.swift` |
| No network code and no outside packages | Search of `App`, `OddPoolWidgets` and `Packages`: only Apple frameworks are imported |

## Fixed since the first check

1. ~~A public policy URL.~~ Live since 2026-12-22.
2. ~~The link in the app.~~ The Privacy screen ends with a link to the full policy.
3. ~~The short version in the app left things out.~~ Fixed the same day: it now covers email, deletion, Apple's reports and sharing.

## To confirm

By the owner:
- "We do not pass them to anyone else" and "Only to reply to you" are promises about the mailbox. Keep to them, or change the policy first.
- "We will delete your messages from our mailbox" means doing it by hand, including the bin.
- "The app will ask you first" is a promise about later versions.
- The policy names one person and their email address in public.
- The host of the website may keep server logs. Read the host's own terms once it is chosen, and name it if needed.

By a lawyer, if you want certainty:
- Whether privacy law where you or your users live needs more in the policy, such as a legal basis, named rights, a postal address or a way to complain.
- Whether a personal Gmail account is suitable for support email under those laws and Google's terms.
- Whether using Apple's App Analytics or crash reports, or answering support email, changes the App Store label. My reading of Apple's page is that it does not, because the app itself sends nothing. That is a reading, not a ruling from Apple.
- Whether EU storefronts need trader contact details for this app.

## When to do this again

Before each submission, and whenever the app gains a permission, a network call, a new place it stores data, or any code from another company.
