# my_anime_section7
# MyAnime — Flutter Course Section 7

A fault-tolerant anime catalog application built with Flutter, Dio, GoRouter, and SharedPreferences.

---

## Screenshots

### 1. Login Page
<img width="715" height="1422" alt="Screenshot 2026-12-02 085431" src="https://github.com/user-attachments/assets/37a40db7-9783-4a62-a2d5-177287950212" />

### 2. Home Page
<img width="632" height="1402" alt="Screenshot 2026-12-02 085521" src="https://github.com/user-attachments/assets/aacc1f39-f096-4660-8438-63882245e438" />

### 3. Favourites Page
<img width="650" height="1410" alt="Screenshot 2026-12-02 085532" src="https://github.com/user-attachments/assets/5d41386c-bfea-4ceb-9bad-4fb1f0dce766" />

---

## Part A6: Release Build & Android Internet Permission

### What was missing?
In `android/app/src/main/AndroidManifest.xml`, the internet permission tag was missing:
```xml
<uses-permission android:name="android.permission.INTERNET" />
Why did the debug build work without it?
Flutter's debug template automatically injects android.permission.INTERNET into android/app/src/debug/AndroidManifest.xml so the VM Service and Hot Reload can communicate with the host machine over sockets. The release profile (android/app/src/main/AndroidManifest.xml) does not inherit debug permissions, causing all network requests in flutter build apk to fail until explicitly declared.

Part C: State Synchronization & Navigation Analysis
1. In Test 1, the heart on Home was updated. Why? What did the console show about the Home page?
Because context.go("/fav") replaced the route stack and destroyed HomePage. When returning via context.go("/home"), Flutter created a brand-new instance of HomePage, printing Home: initState in the console and reading the updated favourite IDs fresh from SharedPreferences.

2. In Test 2, the heart on Home is still filled, even though the anime is no longer in favourites. Why? What did the console show this time?
context.push("/fav") placed FavouritesPage on top of HomePage in the navigation stack without disposing HomePage. When returning via context.pop(), HomePage was merely revealed from underneath without triggering initState or setState, so the console printed nothing and the UI kept its stale _favouriteIds state in memory.

3. In Test 2, which screen has the correct favourites, and which screen is showing an old copy?
FavouritesPage (and SharedPreferences on disk) held the accurate state, while HomePage displayed an outdated in-memory copy (_favouriteIds) loaded when HomePage was first initialized.

4. How can you fix Test 2 using only what we know so far (setState, callbacks, reloading the data...)? Try it. What was hard or ugly about it?
We can await context.push('/fav') on HomePage, and once the Future completes upon popping back, reload _favouriteIds = StorageService.instance.getFavouriteIds() inside setState(). This approach is fragile and repetitive because every navigation entry point must remember to await and manually re-fetch local state on return, leading to boilerplate code and potential missed edge cases (such as system back gestures or nested routes).

5. Imagine the app grows, and 10 screens show the favourites. Would your fix still work well? Why or why not?
No, it would not scale well. Manually wiring await callbacks and duplicating reload logic across 10 different screens creates tight coupling, code duplication, and synchronization bugs whenever data changes from deep links, drawers, or background events. At scale, a dedicated reactive state management solution (such as Provider, Riverpod, or Bloc) is needed so all screens subscribe to a single source of truth and rebuild automatically.
