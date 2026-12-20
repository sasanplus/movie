# Reel Scout

A native SwiftUI iPhone app for finding where a movie is available to stream, watch free with ads, rent, or buy.

## What it does

- Search movie titles and choose the matching release.
- Browse availability by country and offer type.
- Use a built-in demo catalog without an account or network.
- Connect a personal TMDB API key for live movie and provider availability.

Live provider data comes from TMDB and does not include rental or purchase prices. Open each service to confirm its current price and availability. Catalogs differ by country and change over time.

## Run in the iPhone Simulator

1. Install Xcode from the Mac App Store and open `MovieFinder.xcodeproj`.
2. Select an iPhone simulator from the device menu.
3. Press **Run** (⌘R). The app launches in demo mode.
4. Search for **Dune: Part Two**, **The Batman**, or **Everything Everywhere All at Once**, then tap a match to see sample offers.
5. To test live data, open the sliders button, choose a country, and enter a TMDB API key. Create one at [the TMDB API settings page](https://www.themoviedb.org/settings/api). A network connection is required.

## Install on an iPhone

1. Connect the iPhone to your Mac and accept **Trust This Computer** on the phone.
2. In Xcode, select your iPhone as the run destination and open **Signing & Capabilities** for the `MovieFinder` target.
3. Select your Apple ID team. If prompted, change the bundle identifier to a unique value.
4. Enable Developer Mode on the iPhone if Xcode asks, then press **Run**.

For distribution to other people, use an Apple Developer account and distribute through TestFlight or the App Store. Do not ship your personal TMDB API key; each user can enter their own in Settings.

## Data attribution

This product uses the TMDB API but is not endorsed or certified by TMDB. Live streaming availability is provided by TMDB; provider names and marks belong to their respective owners.
