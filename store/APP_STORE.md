# App Store listing for Still

Copy these into App Store Connect. Character limits are Apple's.

## App information

| Field | Value |
|---|---|
| Name (30) | Still: Pray Before You Scroll |
| Subtitle (30) | Pause apps. Pray. Then scroll. |
| Primary category | Lifestyle |
| Secondary category | Productivity |
| Age rating | 4+ (answer "None" to every content question) |
| Price | Free (with in-app subscriptions) |
| Support URL | https://samhansen27-icloud.github.io/Still-/ |
| Privacy policy URL | https://samhansen27-icloud.github.io/Still-/privacy.html |
| Copyright | 2026 Your Name |

**Keywords (100):**
```
prayer,bible,verse,christian,screen time,app blocker,focus,devotional,faith,jesus,scripture,habit
```

**Promotional text (170):**
```
Put God first, then scroll. Still pauses the apps that pull you away with a Bible verse and a moment of prayer. Try Pro free for 3 days.
```

**Description:**
```
Still helps you put God first before you scroll.

Choose the apps that pull you away, like social media, video or games. When you open one, Still pauses it and shows you a Bible verse first. Take a moment to pray, say Amen or write one line, and your apps open for 15 minutes. Then they pause again.

It's a small habit that changes your day: dozens of moments with God instead of mindless scrolling.

HOW IT WORKS
• Pick the apps you want to pause
• Open one and see a short verse
• Tap "Pray to unlock", pray, and your apps open
• Light a stained glass window, one pane for each day you pray

FEATURES
• Verses for anxiety, peace, strength, hope, rest and more
• Write a one-line prayer or something you're thankful for
• Daily streak and weekly stats
• Morning lock: start each day with a 2-minute devotional before your apps open
• Private prayer journal to look back on answered prayers

PRIVATE BY DESIGN
Still uses Apple's Screen Time. We never see which apps you use, and your prayers stay on your iPhone. No accounts, no ads, no tracking.

STILL PRO
Free: pause 1 app and pray to unlock.
Pro: pause every app, choose verses by topic, keep a prayer journal, use morning lock, and open apps for 15, 30 or 60 minutes.

Still Pro is available as a monthly or yearly subscription. Payment is charged to your Apple ID. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Manage or cancel any time in your Apple ID settings.

Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://samhansen27-icloud.github.io/Still-/privacy.html

Scripture quotations are from the King James Version.
```

## App Privacy ("nutrition label")

Choose **Data Not Collected**. Still has no servers, analytics or ads.

## Subscriptions

In App Store Connect › your app › Subscriptions, create a group named **Still Pro** with:

| Reference name | Product ID | Duration | Price | Intro offer |
|---|---|---|---|---|
| Still Pro Yearly | `still.pro.yearly` | 1 year | $29.99 | Free trial, 3 days, new subscribers |
| Still Pro Monthly | `still.pro.monthly` | 1 month | $4.99 | none |

For each, add a display name ("Still Pro") and description ("Pause every app, verses by topic, journal and morning lock"), and a review screenshot of the upgrade screen (take it on your iPhone from TestFlight).

The product IDs must match `App/Config.swift` exactly.

## Notes for the App Review team

Paste into App Review Information › Notes:

```
Still uses the Family Controls (Screen Time) framework with individual authorization to pause apps the user chooses. No login is required.

To test:
1. Launch Still and follow onboarding. Tap "Allow access" and approve Screen Time access.
2. Tap "Choose apps" and select any app (for example Safari or Podcasts).
3. Allow notifications. On the upgrade screen you can tap "Not now".
4. Open the chosen app. The Still pause screen appears ("Take a breath first") with a Bible verse.
5. Tap "Pray to unlock". A notification appears; tap it to open Still's prayer screen.
6. Tap "Amen". The app is unpaused for 15 minutes, then paused again automatically.

If notifications are turned off, step 5 can be done instead by opening Still and tapping "Pray to unlock" on the Today screen.

Subscriptions (Still Pro) unlock more apps, verse topics, the prayer journal, morning lock and longer unlock times. They can be tested in the sandbox from Settings › Upgrade to Still Pro.

All data stays on the device. Scripture is the public-domain King James Version.
```

## Screenshots

Upload from `store/screenshots/`:
- **6.9" display:** `6.9in-1.png` to `6.9in-5.png` (1320 × 2868)
- **6.5" display:** `6.5in-1.png` to `6.5in-5.png` (1284 × 2778)

These are drawn to match the app's design. Once you've installed the TestFlight build, compare them with the real app; if anything differs, re-take that screen from your iPhone so the listing shows the app as it is.
