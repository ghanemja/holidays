# National What Day?

An iPhone and iPad app with a Home Screen and Lock Screen widget. Each day has a door, and behind it is that day's holiday.

By Janelle Ghanem ([janelle.builds](https://github.com/ghanemja)). MIT License. The art was made with Claude.

## Run it

1. Open `NationalWhatDay.xcodeproj` in Xcode 27 (Xcode 26 also works for now). It needs iOS 18 or later.
2. Select the project, then **Signing & Capabilities**. Choose your team for both targets, `NationalWhatDay` and `DoorWidget`.
3. If Xcode says that a bundle ID or App Group is taken, change it. The group is written in three places: both `.entitlements` files and `Shared/Store.swift`.
4. Choose your iPhone and press Run. Then hold the Home Screen, tap Edit, Add Widget, and find **National What Day?**

## Check on the phone

- Open a door in the widget, then in the app. Each should show what the other did.
- Try all three sizes and the Lock Screen, the arrows, the brush, and the links to a wish, a map, deals and all doors.
- Leave it overnight. A new door should be there in the morning.

## Send it to the App Store

1. In App Store Connect, add a new app with the same bundle ID as the project.
2. In Xcode, choose Any iOS Device, then Product, Archive, Distribute App.
3. Test it with TestFlight, then fill in the listing from `STORE.md`, add screenshots and submit it for review.

## Where things are

| Folder | What it holds |
|---|---|
| `App` | The app: one door, the wall of doors, and sending a wish |
| `Widget` | The widget in each size |
| `Shared` | The days, what the widget's buttons do, the door drawing, and what is remembered |
| `Art` | The pictures and `days.json`, the list of days. The widget reads them from the app |
