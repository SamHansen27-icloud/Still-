# Still: Pray Before You Scroll

![Still app screens](store/preview.png)

An iPhone app that pauses distracting apps with a Bible verse. You pray, and the apps open for 15 minutes, then pause again.

- Native SwiftUI app for iOS 17 and later, plus 3 Screen Time extensions
- Subscriptions through Apple (StoreKit 2): Still Pro, $4.99/month or $29.99/year with a 3-day free trial
- No servers, no accounts, no analytics: everything stays on the phone, so running costs are $0
- Built in the cloud on GitHub's Mac computers, so **you don't need a Mac**

## Open it in Xcode

1. Install **Xcode 16 or later** from the Mac App Store.
2. Double-click `Still.xcodeproj`.
3. Click **Still** at the top of the left sidebar. Under **Signing & Capabilities**, choose your **Team** for all 4 targets.
4. Plug in your iPhone, pick it at the top of the window and press **Run** (⌘R). Pausing apps only works on a real iPhone.
5. To send it to Apple: **Product › Archive**, then **Distribute App › App Store Connect**.

Added or removed files outside Xcode? Rebuild the project with `ruby scripts/make_xcodeproj.rb`.

## What's in here

| Path | What it is |
|---|---|
| `App/` | The app: onboarding, Today screen, prayer screen, devotional, journal, settings, upgrade screen |
| `Shared/` | Code shared with the extensions: settings, Bible verses, pausing and unpausing apps |
| `Extensions/ShieldConfiguration` | Draws the pause screen (verse plus "Pray to unlock") |
| `Extensions/ShieldAction` | Handles the pause screen's buttons and sends the "Tap here to pray" notification |
| `Extensions/ActivityMonitor` | Pauses apps again when the 15 minutes are up |
| `Still.xcodeproj` | Open this in Xcode |
| `project.yml` | Project definition (XcodeGen builds the Xcode project from it) |
| `.github/workflows/ios.yml` | Cloud build: checks the app compiles, and uploads it to Apple when you ask |
| `docs/` | Support page and privacy policy (host free with GitHub Pages) |
| `store/` | App Store text, review notes and screenshots |

### Free vs. Pro

| Free | Still Pro |
|---|---|
| Pause 1 app | Pause unlimited apps |
| Pray to unlock (15 min) | Open for 15, 30 or 60 min |
| Daily verse, streak and stats | Verses by topic (anxiety, hope, rest…) |
| | Private prayer journal |
| | Morning lock with a 2-minute devotional |

## How unlocking works

iOS doesn't let a pause screen open another app directly, so Still does this:

1. You open TikTok and see Still's pause screen with a verse.
2. You tap **Pray to unlock**, and Still sends a notification: "Tap here to pray".
3. Tapping it opens Still's prayer screen. You say Amen or write a prayer.
4. Still unpauses your apps for 15 minutes and schedules Screen Time to pause them again.

---

# Your next steps

Total cost: **$99/year** for the Apple Developer Program. Everything else is free.
Expect **1 to 3 weeks** in total, mostly waiting for Apple.

## 1. Sign up for the Apple Developer Program (do this today)

1. Go to <https://developer.apple.com/programs/enroll/> and enroll as an individual. It costs $99/year.
2. Approval usually takes 1 to 2 days.

## 2. Your app ID and details (already filled in)

The app ID prefix is `com.samhansen27`, and the privacy policy and support page point to your GitHub Pages site. The only thing left is your **support email**, which appears on the support page and privacy policy: tell Claude which address to use, or replace `[SUPPORT EMAIL]` in `docs/index.html` and `docs/privacy.html`.

Your app will use 4 bundle IDs (one for the app, three for the extensions):

```
com.samhansen27.still
com.samhansen27.still.ShieldConfiguration
com.samhansen27.still.ShieldAction
com.samhansen27.still.ActivityMonitor
```

and one App Group: `group.com.samhansen27.still`

## 3. Ask Apple for Screen Time permission (start early, this is the slow part)

Apps that pause other apps need Apple's approval to use Screen Time in the App Store.

1. Sign in and open <https://developer.apple.com/contact/request/family-controls-distribution>.
2. Submit a request **for each of the 4 bundle IDs** above. A suggested description:
   > Still is a faith-based digital wellbeing app. Users choose apps to pause with individual Screen Time authorization; when they open one, Still shows a Bible verse and invites a short prayer before unpausing the app for 15 minutes. All data stays on device.
3. Apple usually replies in a few days to a couple of weeks. Builds can't be uploaded to TestFlight until this is approved.

## 4. Set up the identifiers on developer.apple.com

In **Certificates, Identifiers & Profiles › Identifiers**:

1. Click **+**, choose **App Groups**, and register `group.com.samhansen27.still`.
2. Click **+**, choose **App IDs › App**, and register each of the 4 bundle IDs. For each one, tick:
   - **App Groups**, then click Configure and select your group
   - **Family Controls**

## 5. Create the app and an API key in App Store Connect

1. In <https://appstoreconnect.apple.com>, go to **Apps › +** › **New App**: iOS, name "Still: Pray Before You Scroll", bundle ID `com.samhansen27.still`, SKU `still-ios`.
2. In **Users and Access › Integrations › App Store Connect API**, create a key with **Admin** access. Download the `.p8` file (you can only download it once) and note the **Key ID** and **Issuer ID**.
3. Find your **Team ID** at <https://developer.apple.com/account> under Membership details.
4. In **Business** (or Agreements, Tax, and Banking), accept the **Paid Applications** agreement and add your bank and tax details. Subscriptions won't work until this is done.

## 6. Put the code on GitHub and add your secrets

1. Create a free account at <https://github.com>, and create a **private** repository named `Still-` (already done).
2. In the repo, go to **Settings › Secrets and variables › Actions › New repository secret**, and add:

| Secret name | Value |
|---|---|
| `APPLE_TEAM_ID` | Your Team ID |
| `ASC_KEY_ID` | The API key's Key ID |
| `ASC_ISSUER_ID` | The Issuer ID |
| `ASC_KEY_P8` | Open the `.p8` file in a text editor and paste its whole contents |

3. **Settings › Pages:** set Source to "Deploy from a branch", branch `main`, folder `/docs`. Your support page and privacy policy go live at `https://samhansen27-icloud.github.io/Still-/`. (GitHub Pages on a private repo needs a paid GitHub plan; if you're on the free plan, make the repo public or host the two pages elsewhere.)

## 7. Build and upload

1. Go to the repo's **Actions** tab › **iOS** › **Run workflow**, and leave "Upload" ticked.
2. In about 15 to 25 minutes, the build appears in App Store Connect › your app › **TestFlight**. Apple processes it for a few more minutes.
3. Every push to `main` also checks that the app still compiles.

If a run fails, open it, copy the red error lines, and send them to Claude to fix.

## 8. Test on your iPhone

1. Install **TestFlight** from the App Store on your iPhone.
2. In App Store Connect › TestFlight, add yourself as an internal tester and install Still.
3. Go through this checklist:
   - [ ] Onboarding: allow Screen Time, choose TikTok (or any app), allow notifications
   - [ ] Open the chosen app and see the verse pause screen
   - [ ] Tap **Pray to unlock**; the notification appears; tapping it opens the prayer screen
   - [ ] Tap **Amen**; the app opens; after 15 minutes it's paused again
   - [ ] **Not now** closes the app
   - [ ] The streak goes up after praying
   - [ ] Upgrade screen shows prices (needs step 9); buying in TestFlight is free (sandbox)
   - [ ] Pro: choose more apps, topics, journal, morning lock, 30/60 minute unlocks
   - [ ] Settings: turning off "Pause my apps" unpauses everything

## 9. Set up the subscriptions

Follow the **Subscriptions** section of `store/APP_STORE.md`: one group "Still Pro" with a yearly plan ($29.99, 3-day free trial) and a monthly plan ($4.99). The product IDs must match exactly.

## 10. Submit for review

1. In App Store Connect › your app › the 1.0 version, fill in everything from `store/APP_STORE.md`: text, screenshots, privacy ("Data Not Collected"), age rating and review notes.
2. Select the TestFlight build.
3. Under **In-App Purchases and Subscriptions**, add both subscriptions to this version. This is required the first time.
4. Click **Submit for Review**. Review usually takes 1 to 3 days. Apps that use Screen Time are sometimes rejected the first time for small things; send Claude the message and it'll help you fix it and resubmit.

## Before launch

- Check that "Still" isn't already used by another app in the App Store. If it is, change `CFBundleDisplayName` in `App/Info.plist` and the name in `store/APP_STORE.md`.
- Proofread the verses in `Shared/Verses.swift` against a King James Bible.

## Making changes later

1. Edit the code, push to `main`, and check the build passes in Actions.
2. Raise `MARKETING_VERSION` in `project.yml` (for example to `1.1.0`).
3. Run the workflow to upload, then submit the new version in App Store Connect.

Build numbers are set automatically from the GitHub run number.
