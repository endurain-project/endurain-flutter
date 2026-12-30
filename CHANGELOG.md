# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A new Health tab, between Record and Settings, shows the health data of your Endurain server: sleep, resting heart rate, heart rate variability, weight, steps, water, fasting and bowel movements. Each has a chart of the last 7, 30 or 90 days, the last year or everything, with your target, and a list of its days with the app each value came from. A night opens with its sleep stages and what was measured during it. On a tablet or an unfolded phone the metric opens beside the overview. Weight, water and temperatures follow the units chosen in Settings.
- You can log weight, steps, water, sleep, fasts and bowel movements from the Health tab, for today or a past day, and change or delete what you logged. Water adds to the day's total with a tap. A running fast can be completed, ended early or cancelled.
- Steps, water, sleep, fasting, weight and bowel movements can each have a target, set with the flag on the metric's page.
- You can now import steps, sleep, weight and water from Apple Health or Health Connect to your server, over the last 30 or 90 days, a year, or everything. Nights come with their stages, heart rate, heart rate variability, blood oxygen, breathing rate and skin temperature, as far as your device measured them. Before importing you see the days your server does not have yet; afterwards, what was imported, from which app, and any value the server refused. With automatic import on, new data follows when you open the app and, if allowed, in the background. Set it up from the Health tab or under Settings > Daily health data; the app asks for access only then. If you signed in with a previous version, the server may ask you to sign in once more first. Importing never changes your entries in Endurain or the data in Apple Health or Health Connect.
- When several apps or devices have a value for the same day, tap the day to see each of them and which one is used. The new Sources page, below the Health tab's cards, sets which source comes first for steps, weight, water and sleep, and lets you name your sources.

### Changed

- The app now requires Endurain server v2027.1 or newer. Signing in to an older server tells you to update it. If you are already signed in to one, a message says so, your recordings stay on the phone, and they upload once the server is updated. A server older than v0.22 must first be updated to v0.22, and finish the upgrade of its data, before it can go to v2027.1.

### Fixed

- On the iPhone, VoiceOver now says the name of a text field, such as "Server URL", when you select it. It only read what was typed or the example text.
- On the iPhone in dark mode, the messages of the Health import, such as the one shown when Apple Health cannot be read, are no longer black on black.

## [v0.15.2+33] - 2026-12-29

### Added

- On Android, the app now connects to a server whose certificate comes from your own certificate authority, once you install that authority in Android's settings. Until now only certificates from public authorities worked. You can install it while the app is open, then go back and try again.
- When you sign in with your username and password, the app now tells your server that it is Endurain Mobile, so the server can show which app a session and its activities came from. This needs Endurain server v2027.1 or later; older servers ignore it.
- A workout imported from Apple Health or Health Connect now tells your server which app recorded it, for example Samsung Health. This also needs Endurain server v2027.1 or later. Workouts recorded by an Apple Watch or iPhone itself are sent only as "Apple Watch" or "iPhone", without the name you gave the device. Workouts imported before this update stay as they are.

### Fixed

- A phone recording that stops by itself while the app is not on screen, for example because location was turned off or the storage is full, now sends a "Recording interrupted" notification. Before, Android only removed the recording notification and the iPhone showed the recording as paused. The iPhone app asks for permission to send notifications before your first recording; recording works whatever you answer.
- The Android recording notification keeps updating its distance and pace or speed after you swipe the app away. They stayed at their last values, although the recording went on.
- On Android, the Health import no longer offers or imports the recordings Endurain itself saved to Health Connect. They could be uploaded a second time.
- Automatic import from Health Connect now also works while the app is closed. On Android it only ran while the app was open.
- A Wear OS workout no longer loses GPS points around a pause or at its end: points the watch delivers late are kept, in the part of the track they belong to.
- A Wear OS or Apple Watch workout that could not be queued for the phone, for example because the watch's storage was full, is no longer erased when you start another one. The watch queues it first, and does not start the new workout while that still fails.
- On Apple Watch, starting a workout with the Action button or Siri no longer erases an earlier workout that the watch could not check after the app restarted. Tap OK on the message to try again first.
- Starting a recording on the phone now shows an error when the device's secure storage cannot be read. Before, the Start button did nothing.
- An upload answered by something other than the Endurain server, such as a Wi-Fi login page, is no longer marked as uploaded, and its file is no longer deleted when you do not keep uploaded files. It is tried again later.
- Recordings waiting to be saved to Apple Health or Health Connect are no longer dropped when the access request fails, or while it is still showing. The app asks again the next time you open it.
- On Android, a Wear OS workout now makes the app ask for access to Health Connect, right away if the app is open and otherwise the next time you open it. Such workouts waited unsaved until you made a recording on the phone.
- On an Android phone without Health Connect, recordings no longer pile up waiting to be saved to it, which kept their files on the phone even when you do not keep uploaded files.
- The Health access screen shows an error and a "Try again" button when it cannot read the access, instead of loading forever.
- "Logout and delete local data" now also deletes watch workouts the app cannot read, a file left behind by an interrupted upload, and the Health import settings of every account used on the phone.
- On an Android phone without Wear OS support, "Logout and delete local data" no longer reports that some data could not be deleted when everything was.
- An iPhone recording now stops with an error when a heart rate reading from Apple Health cannot be stored, for example because the storage is full, as it already did for a Bluetooth sensor. Before, the readings were lost without a word.
- Importing older workouts from Health Connect no longer hides workouts the app may read when you do not give access to past data. The app now lists everything Health Connect shares and asks for that access only when you tap "Allow access", on a notice that says why older workouts may be missing. Before, it asked as soon as you loaded workouts from more than 30 days ago, and stopped there if you declined.
- On the iPhone, the location updates that run during the start countdown now always end, at most a minute after the countdown. If starting the recording got stuck, they could go on in the background until the app was closed. Android already had this limit.
- On the iPhone in dark mode, the icons on the green buttons of the map and recording screens (start, your location, and the switch between map and stats) are now dark, as on the other green buttons. They were white, which was hard to see.
- When iOS asks whether Endurain may find devices on your local network, it now says why: to connect to a server on it, such as your Endurain server at home.
- On the iPhone, the Health access screen now shows Distance as allowed only when Endurain may save the distance of every sport. It looked only at walking, running and cycling, so it could say "Allowed" while the distance of your swims, skiing, rowing, paddling or skating was not saved.
- The diagnostics report and the crash reports, both off unless you turn them on, no longer contain the text of an error, which could include an answer from your server or your own data. They now give its type, code, HTTP status and place in the app's code. Error texts already in the report on your phone are removed when you open the updated app.
- If the app's first attempt to connect to Apple Health or Health Connect fails, it now tries again the next time it needs it. Importing workouts and asking for access could keep failing until you restarted the app, and a recording could be saved without its heart rate.
- The activity history, and the details of an activity opened from it, now update when an upload finishes while you are looking at them. They could keep showing the old upload status until you reloaded the list or came back to the app.
- Saving a long recording to Apple Health or Health Connect no longer makes the app stutter: its file is now read in the background.
- Screen readers now say which option is chosen in the auto-pause and start countdown settings, in the pop-ups for the activity type and the Health import date range and, on Android, also in the language, units and default recording view settings and in the full list of activity types. TalkBack read the chosen one there as not selected.
- In the auto-pause and start countdown settings on the iPhone, the options you have not chosen no longer show an arrow, as if they opened another page.
- When a choice in the language, units, audio announcements, splits, favorite activities, default recording view, auto-pause, start countdown or saving to Apple Health or Health Connect settings, or whether to keep uploaded files, cannot be saved, for example because the storage is full, the app now says so and shows the choice that still applies. Most of them kept showing the new choice until you restarted the app, and the watches got units, splits and favorites that were never saved. The others went back without a word, and after two quick changes auto-pause and the Health switch could still show a choice that was never saved.
- The diagnostics report and crash report switches also say so when they cannot be saved, and stay as they were. After turning crash reports off failed, the app could show them as off until a restart turned them on again.
- A workout that runs past midnight now shows the same date, the day it started, in both lists of the Health import. Once imported it showed the day it ended.
- Rowing, surfing, open water swims, skiing, snowboarding, snowshoeing and ice skating workouts imported from Apple Health or Health Connect now keep their type instead of becoming "Other". Some still become "Other" because the type does not say which sport it was: any skiing on Android, skating on the iPhone, and paddle sports.
- Starting a recording while the app is still restoring a finished one, for example right after it was closed while saving, no longer turns off the spoken announcements of the new recording.
- When Apple Watch stops a workout during the start countdown, for example because another app started one, the countdown now ends and the watch tells you. It went on counting down, although the workout could no longer start.
- When something other than you ends a Wear OS workout, the watch now says why (another app started a workout, a permission was turned off, or it was paused for too long) and sends a "Workout ended early" notification. It showed the summary as if you had ended the workout yourself.
- On Wear OS, when another app starts a workout during the start countdown, the countdown now ends and the watch tells you. It went on and ended the other app's workout without asking.
- When another app starts a workout and ends the one on your Apple Watch, the watch now says so, and it sends a "Workout ended early" notification whenever a running workout ends without you ending it. The message only said that the session stopped unexpectedly, and you could miss it while the other app was open.
- On Android, a Bluetooth heart rate, power or cadence sensor now reconnects when Bluetooth is turned off and on again during a recording, or turned on after it started. The rest of the recording had no readings from it until you paused and resumed.
- A saved Bluetooth heart rate, power or cadence sensor now connects whenever you switch it on, also during an iPhone recording. The app stopped looking for it about a minute and a half after it was opened. While it looks, you can still scan for another sensor in the sensor settings.
- The Wear OS tile and complication now switch between kilometres and miles when you change the units on the phone. They kept the old units until your next workout.
- When auto-pause is on but your Wear OS watch cannot auto-pause the activity you started, the workout now says so, and the auto-pause settings on the phone mention it. The clock went on while you stood still, without a word.
- Many hours of watch workouts waiting to reach the phone, such as those of a multi-day hike, no longer crash the Android app each time you open it. The phone now takes them in one at a time, on Android and iPhone.
- Wear OS and Apple Watch no longer delete a workout the phone has not confirmed after 90 days. It was gone without a warning, even when it had never reached the phone. To remove one the phone will never take, tap "Waiting for Endurain on your phone" on the watch's start screen, then the workout, and confirm.
- TalkBack and VoiceOver now read a recording error as soon as it appears, for example when the location updates stop, and again when another try fails for the same reason. You had to find the message on the screen yourself. On Wear OS, TalkBack now also reads the message of a workout that could not start or stopped.
- TalkBack and VoiceOver now also read how the upload of a finished recording goes: that it is uploading, that it is uploaded or waits for you to sign in, or that it failed and why.
- Tapping Done, or starting another recording, while a long recording is still being saved no longer cuts its end off. Done and Delete now wait until the recording is on the phone, and if it cannot be saved it stays there so you can try again.
- On the iPhone, a recording now gets its GPS points when you lock the phone during the start countdown. iOS stopped its location updates in the background, because the recording only asked for them once the phone was locked.
- Apple Health and Health Connect now get the pauses you or auto-pause made in a phone recording. Losing GPS, for example in a tunnel, or standing still with auto-pause off was saved as a pause too. Recordings made before this update are saved as before.
- A phone recording that comes back paused after a problem, for example because the location updates stopped or the app was closed by the system, no longer says "Auto-paused" when it was auto-paused before. It waited for you to move, but nothing was tracking movement any more; it now waits for you to tap Resume. Its pause is also saved from the moment it began.
- On the iPhone, a power loss or a crash of the phone during a recording can no longer leave the app unable to read it. The file that describes the recording is now written fully to storage each time, as on Android.
- Apple Watch no longer loses GPS points around a pause: points the watch delivers late are kept, in the part of the track they belong to, and those taken during a pause are left out, as on Wear OS.
- Opening Endurain on a Wear OS watch during a workout now brings back its indicator on the watch face, and keeps Android from closing the app, when Android had not allowed that while the app was closed. The workout itself went on, but showed no sign of it outside the app.
- The map now shows your location once you turn on location or allow it in the system settings and come back to the app or the map, or finish a recording. It stayed without your location until you restarted the app.
- The map no longer uses GPS while you are on another tab or on a page that covers it, which saves battery. A recording is not affected.
- Ending an Apple Watch workout just as it pauses no longer says that something else stopped it.
- Auto-pause no longer pauses a phone or Apple Watch recording while you are moving, when GPS is inaccurate or does not report your speed. Time in which the app cannot tell whether you move no longer counts as standing still, so a stop where GPS stays very inaccurate is not paused either. ([#121](https://github.com/endurain-project/endurain-flutter/issues/121))
- Changing the auto-pause settings now applies to the phone recording in progress, and turning auto-pause off resumes a recording it had paused. The change only applied to the next recording, without a word. A watch workout in progress keeps the settings it started with, and the settings now say so. ([#121](https://github.com/endurain-project/endurain-flutter/issues/121))
- On the iPhone with iOS 26 or later, starting a recording no longer ends a workout running in another app unless you agree. Before the first recording that could use heart rate from Apple Health, such as from AirPods Pro 3, the app asks whether to use it, because iOS then ends the other app's workout. You can change this in Settings > Sensors. It is never used while a Bluetooth heart rate sensor is connected when you start. ([#122](https://github.com/endurain-project/endurain-flutter/issues/122))
- On the iPhone, when another app starts a workout during a recording, Endurain now leaves the heart rate to it for the rest of that recording. It ended the other workout to get the heart rate back. The recording itself goes on. ([#122](https://github.com/endurain-project/endurain-flutter/issues/122))
- Spoken announcements now say times and paces in words, such as "45 minutes, 10 seconds" and "5 minutes, 30 seconds per kilometer". Some voices read "45:10" as 45 hours and 10 minutes. ([#120](https://github.com/endurain-project/endurain-flutter/issues/120))
- Opening the app while automatic Health import runs in the background can no longer sign you out. Both could renew your sign-in at the same moment, and the server can end a sign-in that is renewed twice. Now one waits for the other.
- When your server asks the app to wait before the next upload, for example because it is busy, the app now waits that long, up to six hours, before it uploads anything to it on its own. It forgot any wait of more than a minute. You can still upload an activity yourself from the history.
- While your server is down or your connection fails, the app no longer tries to upload every waiting activity, one after the other. It stops at the first and sends them all once that one works again.
- Turning off saving to Apple Health or Health Connect, or deleting the local data, now stops at once when several recordings are waiting to be saved. The app went on through the ones it had already read. Only a recording being saved at that moment still goes through.
- On Android, a Bluetooth heart rate, power or cadence sensor that is lost during a recording is now looked for until the recording ends, as on the iPhone. After eight failed tries in a row the app gave up on it, and the rest of the recording had no readings from it until you paused and resumed.
- On Wear OS, TalkBack now names the time, pace or speed, distance and calories of a workout and of the running lap, and reads times and distances in words, as VoiceOver does on Apple Watch. It read bare numbers.
- When iOS restarts the app in the background during a recording, the Lock Screen and Dynamic Island now keep updating the distance and pace or speed. They showed the old values until you opened the app, although the recording went on.
- Apple Watch now shows the distance of snowshoeing, sailing, surfing, windsurfing and "Other" workouts, measured with GPS, and saves it to Apple Health. It stayed at zero, so their distance splits never alerted either.
- On Wear OS watches that support it, the watch itself now tells the app when a split ends. The app looked for the end of a split only when new measurements arrived, which can take minutes while the screen is off, so an alert could come late.
- "Logout and delete local data" now also deletes the map tiles saved on the phone and, on Android, the copy of the last track you shared. Both could show where you had been.
- On iPhone, if signing you out of the previous account fails after you reinstall the app, the app now tries again the next time it starts. It tried only once and then kept the old account signed in.
- When the app cannot read the map settings after you switch servers, the map now uses OpenStreetMap. It kept loading tiles from the previous server, which could see the area you were looking at.
- Backups no longer include the last workout shown on the watch face of your Apple Watch. Moving to a new Wear OS watch no longer copies any of the app's data; the phone sends its settings again.
- Recording for many hours no longer makes the map slower with every new GPS point.
- Importing workouts from Apple Health or Health Connect no longer keeps the full route of every listed workout in memory, which adds up when you list years of history. A workout you deleted from Health after listing it is now reported as failed instead of imported.
- On Android, a Bluetooth sensor that turns out not to offer the heart rate, power or cadence it was added for is no longer kept connected during a recording, so another device can use it.
- Corrected wrong and mixed wording in all 29 translations. Among others, Finnish said "download" where it meant upload, the Stop button in Estonian had the same label as Pause, Ukrainian called a track run a treadmill run, French said "ignore" for discarding a recording, and Portuguese mixed in Brazilian terms. German, Catalan, Romanian, Estonian, Hungarian, Turkish and Chinese now address you the same way everywhere. The example server address no longer starts with "https://", because you choose that separately.
- With large text, the Settings list no longer disappears behind the version and trademark notice at the bottom of the screen. The notice is now at the end of the list.
- On iPhone with large text, the sign-in screen shows "HTTPS" and "HTTP" in full. Both were cut to the same letters.

## [v0.15.1+32] - 2026-12-23

### Fixed

- The live pace and speed of a phone recording, on the recording screen, the iPhone Live Activity and the Android notification, now come from the distance covered over the last ten seconds. They showed the speed the phone reported with its latest GPS fix, which could be far off, for example 8:04 min/km while running at 6:00. Saved activities were not affected.
- The live pace and speed of a phone recording no longer stay at their last value after you stop: they show "-" while the recording is paused or once no movement was recorded for ten seconds.
- Heart rate, power and cadence of an Android recording, and Apple Health heart rate (such as from AirPods Pro 3) of an iPhone recording, now keep updating while you stand still. They only changed when the phone moved a few metres.
- Heart rate, power and cadence of a phone recording no longer stay at their last value after a sensor drops out: they show "-" once no reading arrived for ten seconds, and while the recording is paused.
- The pace or speed of a Wear OS workout no longer stays at its last value when the watch stops measuring it: it shows dashes after ten seconds. A ride without a speed, for example while paused, shows dashes instead of 0.0.
- On a round Wear OS watch, the last button of the start screen and of the "More activities" list is no longer cut off by the edge of the screen when you scroll to the end.
- On a round Wear OS watch, activity names, questions, messages and notes at the top or bottom of a screen are no longer cut off by its edge, in any language, and the summary shows the whole line of a lap over an hour long.
- On Wear OS, long words no longer break between any two letters: they break where the language allows it, with a hyphen. Cancel is now a cross that TalkBack names, and the OK button of a message reads as the message calls it in every language.

## [v0.15.0+31] - 2026-12-20

### Added

- Manual laps on Wear OS and Apple Watch: during a workout, double-tap the metrics or press the Lap button to close the running lap and start the next one. Lap sits on its own row above Pause and End, so a press meant for one does not land on another. A Laps page shows the running lap's time, distance and pace and the last lap's time, and the summary lists every lap. The laps are saved with the activity and upload with it.
- On a Wear OS watch with a spare button free for apps, pressing it marks a lap.
- On an Apple Watch Ultra with Endurain chosen for the Action button's Workout action, the Action button starts a workout and then marks laps; pressing it with the side button pauses and resumes.
- Wear OS and Apple Watch record every activity type the phone does, not only run, ride, walk and hike. A pace shows for the activities on foot and a speed for the others, and the default split of every cycling type is 5 km or 5 mi, as on the phone. The Apple Watch shows the live distance of a swim, a ski or snowboard run and, from watchOS 11, of rowing, paddling, cross-country skiing and skating, so Health asks once more for access to those distances.
- A "Favorite activities" setting to choose the four activities listed first when you pick one. The phone's activity picker shows them with a "More activities" entry that opens every type grouped by sport, and the Wear OS and Apple Watch start screens show them with a "More activities" screen. The watches follow the phone's choice and list run, ride, walk and hike until the phone has sent it.

### Changed

- The local activity history shows only the activities of the account signed in and those recorded while no account was. Another account's activities stay on the phone and show again when that account signs back in. A history left open when the account signs out, or when its session ends, drops that account's activities at once.

### Fixed

- A Wear OS or Apple Watch workout now uploads to the account that was signed in on the phone when the workout started, even if you switch accounts before the watch syncs.
- An upload the server accepted without naming a job to follow is no longer marked as uploaded, and its file is no longer deleted when you do not keep uploaded files. It shows as failed and can be retried.
- An upload whose server answer stalls partway no longer holds up the uploads queued after it.
- An Apple Watch workout recovered after the app stopped while it was paused no longer ends before its pause started.
- On a small round Wear OS watch, the workout, countdown, question and summary screens no longer cut off lines and buttons at the edge of the screen: a screen that does not fit scrolls, with the crown or bezel too (swipe to turn the workout pages), and its last button (Cancel, OK or Done) follows the curve of the bottom edge. Pause, Resume and End are now icons that TalkBack names, so their labels no longer break mid-word in any language.

### Security

- When the device's secure storage cannot delete the account's credentials, logging out now says so and keeps you signed in. Before, the app looked signed out while the credentials stayed on the device, and uploads, new recordings and the watch went on using that account.
- Going back from the sign-in step to change the server address now clears the password, so it is never sent to a server other than the one it was typed for.

## [v0.14.0+30] - 2026-12-18

### Added

- Server discovery: enter your domain at sign-in and the app finds the server when the domain publishes `{"url": "https://endurain.example.com"}` at `/.well-known/endurain`. The address found is shown before you sign in.
- A large stats view for recording: distance, time, pace or speed, heart rate and, once a reading arrives, power and cadence, in large type. On a narrow screen a button switches between the stats and the map while recording; on a wide window the stats fill the panel beside the map.
- Splits on the recording screen: the time of the split in progress and of the last one for a distance split, or the distance for a time split.
- A "Recording screen" setting to choose whether a recording opens on the stats or the map.
- Split alerts on Wear OS and Apple Watch: at the end of each split the watch vibrates and briefly shows the split's time, or its distance for a time split. The splits follow the phone's Splits settings.
- Manual laps: a Lap button while recording closes the running lap and starts the next one. The recording screen shows the running and last laps, a spoken announcement reads out each lap when announcements are on, and the summary after a recording and the activity details list the laps. A recording with laps uploads with exactly those laps; one without keeps the server's automatic laps. Not yet on Wear OS and Apple Watch.
- A hint at the top of the app while no server is signed in: activities are saved on the phone, and tapping the hint opens sign-in. It can be hidden until the app next starts.

### Changed

- The first tab is now called Record and has a record icon.
- The split length for each activity type is set on a new Splits page in Settings and is shared by the on-screen splits and the spoken announcements, which are spoken at the end of each split. The Audio Announcements page keeps the master switch, ducking and a per-activity on/off. Your existing announcement intervals are kept.
- Spoken announcements now measure distance the way the recording screen does, so a spoken split falls where the on-screen split ends.

## [v0.13.1+29] - 2026-12-17

### Added

- More activity types to record: sailing, trail run, track run, gravel ride, mountain bike ride, commuting ride, e-bike ride, e-mountain bike ride, snowshoeing, rowing, kayaking, stand-up paddling, surfing, windsurfing, open water swim, alpine skiing, cross-country skiing, snowboarding, ice skating and inline skating. They are saved to Health Connect and Apple Health as the matching workout type, and an imported sailing workout keeps its type.

### Changed

- The activity type picker lists the types in sections by sport (running, cycling, walking and hiking, water sports, winter sports and other).

### Fixed

- The cadence of a walk, hike or snowshoe recording is stored in steps per minute, like a run's, as Endurain server v0.22 does. It was half the value before.
- A TCX upload of a trail run, track run or any cycling variant now gets its type set on the server instead of staying a plain run or ride.

## [v0.13.0+28] - 2026-12-16

### Changed

- The map's tile credit (for example "© OpenStreetMap contributors") is now a small translucent label in the corner instead of a solid bar across the bottom of the map.

### Fixed

- Settings opens Health Sync directly again. Signed in, a "Health sync" row sits below "Health access", so importing workouts no longer goes through the Health access screen.

## [v0.13.0+27] - 2026-12-16

This release includes changes on v0.13.0+26 plus the below.

### Changed

- Health access is in one place. Settings has a single "Health access" row, shown when signed out too, replacing "Save to health" and the separate Health Sync row. Its screen has a "Saving" section, with the save toggle and what Endurain may save (workouts, routes, heart rate, distance and, on iPhone, energy burned), and an "Importing" section, with what Endurain may read and a link to Health Sync. Signed out, it says that importing needs an account. Device Access → Health opens the same screen and shows its status signed out too.
- The app asks for Apple Health and Health Connect access once, for reading and writing together, the first time either saving or importing needs it. The iPhone's live heart rate during a recording and the Apple Watch app ask for that same access, so no request can narrow what another one allowed. On iPhone, once iOS no longer shows the access sheet, the screen explains how to change access in the Health app instead of a button that does nothing.
- "Disconnect" on the Health access screen is now "Stop importing" on the Health Sync screen. It stops the import but leaves the Health access in place, so saving keeps working.
- Importing starts only from "Start importing" on the Health Sync screen. Allowing Health access elsewhere no longer turns a stopped import back on.
- The Apple Health permission texts say what Endurain reads and saves, and why.

### Fixed

- On iPhone in dark mode, the message on an empty Health Sync list, and the tip on allowing Endurain to read workouts in the Health app, were drawn in near-black text and were barely readable.
- Saving a recording to Health no longer needs every optional kind of data allowed. Only saving workouts is required, so a refused heart rate or distance no longer drops the recordings waiting to be saved.
- On Android, the Health access screen shows the real status of reading workout routes. Health Connect allows it only in its own settings, and the screen points there.
- Recordings waiting for Health access are saved as soon as access is allowed from any screen.
- On iOS 27, when Endurain may read only recent Apple Health history, Health Sync stops at the oldest workout it can read and says how to allow the rest in the Health app. Before, older workouts were missing without explanation.
- Allowing "Save to health" could leave the import without a way to ask for read access again. Saving and importing now share one request, and the Health access screen says where to turn on access that iOS or Health Connect no longer asks for.
- On phones, the map tile credit (for example "© OpenStreetMap contributors") was hidden behind the activity type selection. The recording controls and the location button now sit just above it.

## [v0.13.0+26] - 2026-12-15

This release requires Endurain server v0.22 or newer, and shows the activity numbers the server computes. It saves recorded workouts to Apple Health and Health Connect, imports health workouts in the background, uploads workouts without a GPS route, and adds signing up, account deletion and a Live Activity on iPhone. The Apple Watch and Wear OS apps gain pace, auto-pause, complications and status notes, and the app adapts to tablets and foldables. The minimum iOS version is now 17.0. Older app versions cannot upload activities to a v0.22 server.

### Added

- The app checks the Endurain server's version. Logging in to a server older than v0.22 stops at the server step with a message that the server needs an update. When the logged-in server is older, for example after updating the app before the server, a banner at the top of the app says so. Activities then stay on the phone and upload automatically once the server is updated, instead of failing. The banner goes away by itself after the update.
- Signing up from the app: when the server accepts new accounts, the login step shows a "Sign up" button under the login button. The form asks for a name, username and email address, and for a password unless the server verifies the email address first; the password is then chosen from the emailed link. Afterwards the app says whether the account can sign in now, waits for a verification email, or needs an administrator's approval, can send the verification email again, and fills in the username on the login form.
- "Delete account" in the server settings deletes the account on the server and everything it keeps for it, then logs out and deletes the local data as "Logout and delete local data" does. The account's password confirms the deletion, with an MFA code (or a backup code) when MFA is on. An account that signs in only through an identity provider is sent to the server's web app, which confirms the deletion with a new sign-in. The deletion is refused while a recording is in progress, before anything is deleted.
- "Logout and delete local data" in the server settings, for a shared device. After logging out, it deletes the local activities and their activity files, the health-import records and every account's Health Sync settings, the stored username, the diagnostics report, and the watch sessions waiting on the phone. The watch is also told to delete its queued copies. Device settings (language, units, map tiles, sensors, recording preferences) and the server URL are kept. It is refused while a recording is in progress. A plain logout still keeps the local data.
- A "Privacy policy" entry under Privacy & support, and a link on the Health Connect permission rationale screen in every language, open the [mobile app privacy policy](https://docs.endurain.com/privacy/mobile-app-privacy-policy/).
- Workouts recorded in Endurain are saved to Apple Health on iPhone and to Health Connect on Android, with their route, distance, pauses and heart rate. Workouts recorded on Wear OS are saved by the phone; the Apple Watch app saves its own. The app asks for access once, after the first recording, and "Save to health" in Settings turns saving on or off and shows when access is missing. A save that fails is retried later, and the recording's GPX file is kept until its save is done. Heart rate is saved only when Health has none for that time, so readings a watch already saved are not added twice.
- Health Sync can import new workouts in the background, without the app being opened. The "Import automatically" toggle (formerly "Auto-sync on resume") also covers background imports.
  - On Android, turning it on asks for Health Connect's background read permission (`READ_HEALTH_DATA_IN_BACKGROUND`). With the permission, WorkManager checks for new workouts about once an hour, when the phone has a network connection, so the imported workouts upload straight away. An import that does not finish within five minutes is stopped and tried again at the next check. Without the permission, workouts still import when the app opens.
  - On iPhone, HealthKit wakes the app when a new workout or workout route is saved (background delivery).
  - Each automatic import reads only the workouts added or changed since the last one: Health Connect changes tokens on Android, HealthKit anchored queries on iOS. The first import, or one after a token expires, reads the window since the last sync.
- On iPhone, an empty Health Sync list suggests checking that Endurain may read workouts in the Health app, with a button that shows the steps. iOS does not tell an app when that access is off: workouts from other apps are just missing.
- Health Sync imports workouts without a GPS route, such as a treadmill or indoor workout, or one another app saved without a route. Endurain server v0.22 accepts activity files without GPS coordinates. These workouts are listed with "No GPS route", can be selected, and are imported by "Import all" and by automatic import. They upload as a TCX file with the heart rate, the distance from Apple Health or Health Connect and the moving time, and have no map on the server. Workouts with a route still upload as GPX. On iPhone, automatic import waits up to an hour after an outdoor workout ends for Apple Health to save its route; a workout Apple Health marks indoor is imported at once, and selecting it or "Import all" imports it right away. When the hour is up, a background app refresh (or a timer while the app is open) runs the import again. Because Apple Health never says whether Workout Routes access was denied, the list shows a hint on how to allow it when it holds outdoor workouts without a route.
- The Health access screen opens the Health Connect permission screen when Android no longer shows the permission dialog. The sensor screens, and a new Bluetooth row on Device Access, open the system settings when Bluetooth access is blocked.
- On iPhone, a recording in progress shows its elapsed time, distance and pace (or speed) on the Lock Screen and in the Dynamic Island, and whether it is paused. If the app stops updating it for two minutes, for example after iOS ends the app, it says to open Endurain to keep recording. It can be turned off in the iPhone's Settings for Endurain under Live Activities.
- When Precise Location is off, the iPhone and Apple Watch apps ask for temporary precise location while recording. Recording continues if the user declines.
- Workouts recorded on Wear OS and Apple Watch follow the phone app's auto-pause setting, which the auto-pause settings screen mentions. Both watches show "Auto-paused" and vibrate when a workout pauses or resumes itself.
  - Wear OS uses Health Services auto-pause, which pauses as soon as you stop, without the delay.
  - The Apple Watch app pauses after the chosen delay and resumes when you move again. The pause starts from when you stopped moving, as on the iPhone, so the delay does not count as workout time, and the uploaded duration is the one the watch showed. It also pauses when the watch stops getting GPS fixes while you stand still, and keeps the fix that resumes the workout in the route.
- Both watch apps show the current pace, or the speed for a ride, and show neither while a workout is paused. The Apple Watch works it out from the GPS speed of the last few seconds.
- Complications on both watches, and a Smart Stack widget on Apple Watch, show how many workouts are waiting for the phone, or otherwise the last workout. With no workout yet, the Apple Watch ones offer to start one. Tapping one opens the app.
- A Wear OS tile, in the Material 3 tile layout, that shows the last workout and how many workouts are waiting to sync with the phone, with a button that opens the app to start one.
- During a Wear OS workout, the ongoing activity on the watch face and in recents shows the elapsed time, distance and heart rate, and whether the workout is paused.
- Both watch apps post a notification when they find a workout the user did not end, for example after the watch restarted: "Workout ended early" when it was saved and will be sent to the phone. On Wear OS, a workout that keeps running in Health Services after Android stopped the app's service shows "Workout interrupted", which opens the app to return to it. The Apple Watch app asks for permission to notify when the first workout starts.
- Starting a workout on Wear OS while another app is recording one asks for confirmation first, because Health Services ends the other app's workout.
- During the countdown and the workout, the Apple Watch shows "Acquiring GPS…", "GPS signal lost" or "Heart rate unavailable", as Wear OS does. It also says when location is off, and when no heart rate arrives at all, which usually means Health access to heart rate is off.
- Wear OS and Apple Watch workouts recorded without GPS (no fix, location off, or indoors) no longer stay queued on the watch: the phone stores them and uploads them as TCX files with the watch's heart rate, distance and pauses. The watch summary says "No GPS route was recorded" and that the workout is uploaded without a map the next time Endurain opens on the phone. A GPS-free Wear OS workout is also saved to Health Connect by the phone, with its heart rate and pauses but no route.
- On the server, the TCX file names the sport as Running, Biking or Other, so a GPS-free run or ride keeps its type, and other workouts are created as the server's "Workout" type. After uploading a GPS-free walk or hike, the app sets its type to Walk or Hike on the server, unless the server activity already has another type; if that fails, the upload queue tries again later. The app still shows its own activity type. Calories are not written to the file, so the server estimates them.
- Every map shows its tile source's credit in the bottom-left corner: the OpenStreetMap credit, with a link a keyboard can reach, for the default source, and the server's attribution (or the host name) for a custom one. The credit follows the light or dark theme.
- On a tablet, an unfolded foldable or a phone in landscape (840 dp or wider):
  - The activity details show the route map in a column of its own beside the summary.
  - The map screen docks the recording controls in a panel beside the map instead of floating them over it.
- Screen readers announce the map and the route preview, read each live recording stat as its name and value together, and announce when a recording pauses itself.
- On Android, the recording notification shows the elapsed time, distance and pace or speed, as the iPhone Live Activity does, and says when the recording is paused.
- The Wear OS and Apple Watch apps show the calories burned on the workout screen and in the summary: the total since the start, resting and active, as Health Services and HealthKit estimate it. The Apple Watch app asks once for read access to active and resting energy in Health.
- GitHub releases attach an Android APK for phones without Google Play Services, `app-release-no-play-services.apk`, next to `app-release.apk`. It is the same app with the same version and signing key, without the Wear OS link (`--android-project-arg=endurain.wearable=false`). That build no longer packages `play-services-location`, which `geolocator_android` brought, and its map reads the position from Android's location service instead of Google's fused location provider. `app-release.apk` and the Google Play bundle keep the Wear OS link and are unchanged.

### Changed

- The summary after a recording, the activity history and the details show the numbers an Endurain v0.22 server computes from the same activity, for recordings and Health Sync imports. Activities already on the phone keep their numbers, and the live values during a recording are still estimates.
  - The duration is the time spent moving. The time from start to end, pauses included, shows as "Elapsed time" when it is different.
  - Standing still adds no distance, and the average speed is the distance over the time spent moving.
  - The details show the average pace for a run, walk or hike, as the summary after a recording does, and the average speed for other activities.
  - The average heart rate, power and cadence in the summary are averages over time, and the cadence leaves out the time without pedalling or steps.
  - After an upload, the app reads the activity back and stores the server's values. They are the same, unless the server already had a better recording of the same workout, such as one from a Garmin device: the app then shows the values of that recording. If the activity cannot be read, the app keeps its own.
- While the server upgrades its data after an update to v0.22, the app says so and asks to try again later. Waiting uploads are retried once the upgrade finishes, and the session is kept.
- Recording needs precise location on Android and iPhone. With only approximate location, the app asks for precise location and, if it is still approximate, does not start and offers to open the settings; before, the recording started but saved no route. Turning Precise Location off during a recording ends it with a "precise location required" message. Device Access shows when only approximate location is allowed.
- On Android, a workout whose route Health Connect withholds until exercise routes are allowed for Endurain is still not importable, because its route would be lost for good. Its row shows a "Non-importable" badge and "Route access needed", and the guidance says to open Health Connect, then Permissions, and allow exercise routes for Endurain.
- The Wear OS and Apple Watch apps show distance, pace and speed in the units chosen in the phone app, on the workout screens, complications, tile and widget. Before the phone app has sent its units, each watch uses its own region's.
- Both watch apps keep every heart-rate reading, not only those attached to GPS fixes, in a log that survives a crash and is recovered with the workout. The Apple Watch also keeps the last distance of a workout that was cut short. GPS-free workouts already waiting from older watch versions are imported with their duration only, without heart rate and with a distance of 0.
- The watch workout payload is now version 2. The phone still reads version 1. Because the same version guards the settings the phone sends to the watch, a watch app that is not yet updated ignores the phone's settings, and a phone app that is not yet updated keeps version 2 workouts queued, until both are updated.
- The Apple Watch app starts a workout only with precise location, as the Wear OS app does. The first start asks for location access, and while it is off or approximate the start screen says so; before, the workout started and recorded no route.
- On iPhone, recording needs location access only while using the app; it no longer asks for "Always". The recorder keeps a recording going in the background and with the screen locked under "While Using the App", so the two dialogs that asked for "Always" before a recording are gone.
- The iPhone recorder uses the Core Location live updates. After iOS terminates the app during a recording, iOS relaunches it by resuming those updates instead of by a significant location change. With auto-pause on, a recording still auto-pauses when the iPhone stops reporting fixes because it is standing still.
- The minimum iOS version is now 17.0. The Apple Watch app still needs watchOS 10.0.
- Long recordings stay responsive. The app no longer keeps every recorded point in memory, the live stats update with each new point instead of being recalculated over the whole track, and the map redraws only the newest part of the route. The recorder channel reads stored points in pages, and on iPhone the points file is indexed, as on Android, so finishing a recording streams the GPX file page by page.
- The recorders do their file and sensor work off the main thread on Android, Wear OS and iPhone, where one queue keeps fixes, heart-rate samples and commands in order. The phone recorders keep the active session in memory instead of reading it from disk on every GPS fix. The Apple Watch app saves the workout state and points, and queues the finished workout for the iPhone, through one queue off the main thread, as Wear OS does, so ending a long workout no longer holds up the screen.
- Pace now shows for a walk or hike in the phone app too, not only for a run. The phone, Wear OS and Apple Watch apps share the same pace rules: no pace below 0.25 m/s, and hours from an hour per kilometre or mile (for example "1:02:05 min/km"). Voice announcements say "No pace" for a lap or overall pace slower than that.
- On iPhone, a bike cadence sensor keeps reporting 0 rpm while you coast, as on Android, so the points recorded while coasting carry 0 rpm instead of no cadence.
- An upload waiting out a retry delay is retried by a timer while the app stays open, instead of waiting for a resume or a connectivity change.
- The two-factor sign-in step shows one box per character. An authenticator code takes six digits only, and "Use a backup code" switches to eight boxes of letters and digits, which the app sends as `XXXX-XXXX`. Pasted or autofilled codes with spaces or a dash fill the boxes, and password managers can still fill authenticator codes. The code is sent as soon as the last box is filled. If the server rejects it, the boxes clear and the reason shows under them, so the user can type the next code straight away.
- A wrong username or password at sign-in is reported in the app's language, and the message adds that a recently created account may still be waiting for email verification or an administrator's approval, since the server answers both the same way.
- The iPhone privacy manifest declares the name, email address and user ID that signing up and signing in send to the Endurain server, and the crash and diagnostic data that opt-in crash reporting sends.
- Diagnostics record a Health Sync read that skipped every workout it found, with the number skipped and the Endurain app ids they were saved under.
- Both watch apps show the workout in four large lines, in the order the built-in workout apps use: elapsed time, pace or speed, heart rate and distance, with at most one note below them.
- In the Wear OS app:
  - In ambient mode the workout screen shows only the elapsed time. Heart rate and distance arrive in batches while the screen is dimmed, so they could be out of date.
  - The workout pager shows a page indicator, so the pause and end page is easier to find, and the crown or bezel turns the pages.
  - TalkBack reads heart rate as "Heart rate, N beats per minute".
  - The workout note follows the Apple Watch order: a missing location permission shows right after auto-pause, and the GPS and heart-rate notes show only while the workout runs. The start countdown shows the missing-permission note first, then "Acquiring GPS…" while Health Services warms up.
  - When location is denied, the start screen says precise location is needed. If Android will no longer ask, it offers an "Open settings" button.
  - When heart rate or motion access is denied, the workout screen says which metrics are not recorded instead of showing empty values.
  - The app uses Material 3 components with a transforming list, and the round-screen margins scale with the screen size instead of a fixed 24 dp padding.
- In the Apple Watch app:
  - The Digital Crown moves between the workout pages, and the activity name sits next to the clock.
  - VoiceOver reads each metric with its label.
  - With the always-on display dimmed, the metrics refresh once a minute and the countdown once a second.
  - The countdown number scales with Dynamic Type.
  - A workout the iPhone has not confirmed is resent after 10 minutes, then twice as long each time, up to 24 hours, instead of every 10 minutes forever. A workout the iPhone never confirms is deleted from the watch after 90 days, as on Wear OS.
- On Android:
  - The notification permission is requested right before the first recording or start countdown instead of at launch. Recording does not depend on the answer.
  - The recording notification shows as soon as a recording starts, with a monochrome status-bar icon.
  - The app uses the Android 12+ splash screen. Its launcher icon is a transparent glyph with a monochrome layer, so Android 13+ themed icons show the logo, and the splash uses a matching icon.
  - Spoken announcements use the same audio attributes as the request that lowers other apps' audio.
- The activity history and Health Sync lists build rows as they scroll into view, and long lists are grouped into cards of 20 rows.
- The app loads its language, units, audio and crash-reporting settings in parallel at startup.
- Selected rows on the language and units screens are announced as selected, and the units screen no longer shows a disclosure arrow on iPhone.
- "Share GPX file" is now "Share activity file", "Keep uploaded GPX files" is "Keep uploaded activity files", and the "GPX file" row on the details screen is "Activity file"; the error messages say "activity file". The shared file is a .gpx or .tcx file with the matching type.
- On iPad and foldables the share sheet for "Share activity file" points at its row instead of the middle of the screen.
- The README, CONTRIBUTING, SECURITY, the localization guide and the contributor instructions match the code, including project structure, schema version, HealthKit write access, build commands, CI checks, minimum OS versions and architecture rules. `dart-defines.json` is git-ignored as documented.
- CI changes:
  - CI lints the Android phone app (`:app:lintDebug`), as it already did for the Wear OS app.
  - The iOS workflow also runs on pull requests that change iOS, watchOS, `lib/` or the shared test vectors, runs the Apple Watch unit tests (`ios/EndurainWatchTests`), and runs the iOS integration tests in a job of their own.
  - The coverage gate counts every file in `lib/`, so a file no test loads counts as 0%, and the Test job keeps its coverage report (`lcov.info`) as an artifact for seven days.
  - A dead-code check (`tool/check_dead_code.dart`) fails when a public declaration in `lib/` is referenced nowhere in `lib/`. Justified exceptions are listed, each with a reason, in `.github/dead-code-allowlist.txt`.
  - The GitLab mirror runs only for `main` and `v*` tags, and pushes only branches and tags.
  - Release builds keep their Dart debug symbols and attach them to the GitHub release as `app-release-debug-info.zip`, so crash reports from a release can be symbolicated.
  - CI checks that the Android build without the Wear OS link depends on no Google Play Services library.
- Internal changes:
  - Code moved to where it belongs: audio announcement settings into the activity feature, `MapSettingsRepository` to `lib/core/services`, the retry backoff to `lib/core`, the unit-preference scope to `lib/shared`, auto-pause handling out of the recording service, import and discovery out of the Health Sync service, and the launch steps from `lib/main.dart` to `lib/app/app_startup.dart`, which is tested.
  - Shared code replaces duplicates: typed preference helpers for the settings repositories, a map tile layer, an adaptive choice picker, one single-flight helper for the upload queue and watch sync, one open helper for the databases, and one refresh-and-retry path after a `401` for JSON requests and uploads.
  - Files over the size limit are split, including the Android recorder service, the Wear OS main screen and recorder, the Apple Watch workout manager and the health platform adapter. The file-size guard checks the native sources too, and a legacy cap must match its file's size, so a file that shrank cannot grow back.
  - Architecture tests stop the sign-in feature from importing the map feature, the settings feature from importing activity code or health internals, the activity feature from importing the map feature, and any feature from importing the composition root (`lib/app`). They also pin which activity files the map, health, watch and account migration features import. Every notifier in a feature, not only controllers, uses the guarded `SafeNotifier`.
  - The three local databases no longer keep a `schema_version` table of their own; SQLite's version is the one the migrations follow. The local activity table is indexed for the history list and the connection-profile lookups.
  - More of the logic the native apps each implement is pinned by shared test vectors in `test/fixtures`: GPS fix filtering, the recorder channel contract, the watch handoff payload, the watch workout note, the start countdown, activity types, and RSC and crank cadence. Constants written on several sides are compared with `shared_constants.json`.
  - Dart, Android and iOS read a watch handoff by the same version rule: one without a version is read as the first version, and a newer one stays queued for an app update.
  - The Android recorder and the Wear OS app append points through one helper, and so do the iPhone recorder and the Apple Watch app.
  - The Wear OS `PhoneLink` reaches the Data Layer through an interface, so its outbox and the handoff flow have JVM tests. The Wear OS screens have Compose UI tests that run on Robolectric in the existing unit-test task.
  - The Apple Watch app uses the Observation framework (`@Observable`) instead of `ObservableObject`.
  - Only the location adapter uses `geolocator` and its types; the rest of the app uses its own location types (`LocationAccess`, `LocationPrecision`, `LocationFix`), and an architecture test checks it.
  - `android/watch_shared` is split into `common` (compiled by the phone and Wear OS builds) and `watch` (Wear OS only). Android and Wear OS dependencies, the Android Gradle plugin and the Kotlin version are declared once, in the Gradle version catalog `android/gradle/libs.versions.toml`.
  - Dependency updates:
    - Flutter 3.50.3 for builds, in the CI builder image and the workflows.
    - `material_ui` 1.13.0, `cupertino_ui` 1.1.8, `flutter_map` 8.4.0, `geolocator` 14.2.0, `go_router` 18.2.0, `http` 1.7.0, `sentry` 10.8.0, `sqflite` 2.4.7 and `universal_ble` 3.4.2, plus their transitive updates. The dead-code checker builds on `analyzer` 14.
    - Gradle 9.9.4 and Kotlin 2.5.0 for the phone and Wear OS builds.
    - Compose BOM 2026.12.00 and `wear-ongoing` 1.1.1 for the Wear OS app.

### Fixed

- Activities upload to an Endurain v0.22 server, which refuses the `Idempotency-Key` header as earlier app versions sent it. Uploads that a server refused are retried once automatically after the app is updated.
- An upload no longer fails for good when the server answers a check on its processing with "too many requests" (429) or a request timeout (408): the app keeps checking. An upload refused with either status, or with a 5xx, is retried later whatever message the server sends with it.
- A ride faster than 28 m/s (about 100 km/h) no longer loses GPS points. The speeds above which a point counts as a GPS error are now the server's: 12 m/s on foot, 35 m/s for a ride and 50 m/s for other activities.
- The server shows the cadence of a run recorded with a foot pod as the app does, in steps per minute, instead of twice that value. Runs already on the server keep the doubled cadence. If your foot pod's cadence looks like half your real one, please report its model.
- Android and Wear OS no longer lose the first point written after a crash cut the last line of the recording file short. The Android, Wear OS and Apple Watch apps sync each batch of points to disk, as the iPhone already did.
- When a write to a recording's log on the phone or a watch fails, it is undone, so the retry no longer saves the same points or heart-rate readings twice.
- A crash or power loss while the Wear OS or Apple Watch app saves its workout state, or while a phone or watch stores a workout handoff, no longer leaves an empty file. On Wear OS such a file cleared the workout's saved route on the next launch.
- On Android, a Wear OS workout too large for the phone to accept is no longer read again each time the app checks for workouts from the watch.
- GPX files are written atomically, so an interrupted write can no longer leave a truncated file.
- Going back to an older version of the app, for example a TestFlight build, no longer leaves the activity and health databases unreadable once the newer version is installed again. The older version now says the data was saved by a newer version of Endurain and leaves it untouched.
- On Android, a Bluetooth sensor's new connection can no longer be closed by a late failure report from the connection it replaced.
- An upload of a large activity on a slow connection is no longer cancelled after 2 minutes. It is cancelled only when no data has been sent for 2 minutes, or when the server has not answered 2 minutes after the upload.
- A `403` from the server or a proxy while the app renews the session no longer signs you out. Only a `401` ends the session.
- When several requests find the session expired at once, the app renews it only once. Renewing it a second time with the token the first renewal had just replaced could sign you out.
- An error page from a proxy no longer shows as the error message. Only a plain-text answer from the server does.
- On Android, a recording that cannot be saved when it starts reports a save error instead of a read error, as on iPhone.
- On iPhone, resuming a recording without location access keeps it paused, as on Android, so it can be resumed once access is back. Before, the recording failed.
- On Android, resuming a recording no longer leaves the saved session marked as recording when the system refuses to restart the recorder. The session stays paused and can be resumed again.
- Pausing or stopping a recording that had failed no longer adds the time since the failure to its duration, on Android and iPhone.
- Opening the map while a finished recording is being saved no longer saves it twice, which could corrupt its GPX file or mark it as failed.
- After finishing an activity while signed out, the summary no longer leaves the map without a way to start a new recording. It says the activity is saved on the device and uploads after sign-in, and every settled upload state (including a failed one) offers Done, View history and Delete. Starting a new recording also dismisses a finished activity's summary.
- The map's location spinner and the device access screen no longer stay loading forever when a location check fails.
- A BLE sensor scan stops when it times out, including when the scan is cancelled while it is still starting, and a second tap or leaving the screen no longer starts a scan that is never stopped.
- Returning to the app no longer collapses the activity history to its first page, and an activity opened from further down the list no longer shows as missing. Loading more activities while the list refreshes no longer duplicates or skips activities.
- The server settings screen no longer shows the previous account's username after logging out or after the session expires.
- After signing in with SSO, the server settings screen shows the account's username instead of "Not logged in". The username comes from the server profile on every sign-in.
- When the server cannot be reached, the app shows "Could not reach the server. Check your connection and the server address" in the app's language, instead of a raw error such as `SocketException`. When the secure connection fails instead, because the server's certificate is not trusted (self-signed, expired or issued for another host) or the device's date and time are wrong, the app says so. Uploads keep retrying in both cases, so they go through once the network or the certificate is fixed.
- While the server imports an upload, a status check it refuses with a time to wait (`Retry-After`), for example during a server upgrade, is repeated after that time, up to 10 seconds, instead of after 2 seconds.
- An upload the server is still processing from an earlier attempt, for example one sent just before the app was closed, is sent again a moment later and gets that attempt's outcome. Before, the app showed that too many uploads were in progress and waited for the next automatic retry.
- A request that times out is cancelled instead of being left running in the background, including uploads, which also release their connection when the server's answer is not read.
- Two parts of the app opening the same database at once share one connection.
- Health Sync no longer imports a workout recorded with the Endurain Apple Watch app when Health lists it under another Endurain app id than the watch app's. Such a workout could end up in Endurain twice, because the watch also sends it to the iPhone directly.
- The activity type picker opens from anywhere in its box, not only from the value line, and the start row grows with large text instead of cutting it off.
- The recording control buttons and the start button are read once by screen readers, without their tooltip repeating the name.
- In the Wear OS app:
  - A workout no longer stays on "Saving…" when Health Services never reports that it ended. The app finishes with what it recorded after 20 seconds.
  - When Health Services cannot send the workout's updates, the workout ends and is sent to the phone with what it recorded, and the watch says the workout session stopped unexpectedly, as the Apple Watch app does when its session fails. During the countdown, the countdown stops. Before, the workout stayed on screen without recording anything.
  - A recording that cannot be read after a crash is cleared instead of being left on the watch to fail the same way on every launch.
  - A long unfinished workout no longer slows the app's launch. It is loaded off the main thread.
  - The app requests approximate location together with precise location. Some Android 12 releases ignore a request for precise location on its own.
  - A GPS fix whose accuracy Health Services reports as negative is dropped, as the Apple Watch drops one, instead of being recorded without an accuracy.
- In the Apple Watch app:
  - A workout whose HealthKit session fails ends and is sent to the iPhone with what it recorded, instead of staying on screen with GPS on until the next launch. Ending a workout finishes after 20 seconds when HealthKit never reports the end, as on Wear OS.
  - A workout that ends while the watch is locked keeps its GPS route in Health.
  - A workout cut short by a crash or a restart of the watch is saved to Health, with its route, pauses and distance, as well as sent to the iPhone.
  - The workout summary says when a workout could not be saved to Health. Before, nothing showed it, and a workout without a GPS route was always said to be in Health.
  - When the app cannot check whether HealthKit still runs a workout left from before, it tries again for a few seconds, then says so and tries again when you tap OK, as on Wear OS. Before, it only gave up silently until the next launch.

### Security

- Reinstalling the iPhone app starts signed out. iOS keeps keychain items after an app is uninstalled, so a reinstall used to restore the previous session. Upgrades stay signed in.
- Diagnostics and crash reports redact email addresses, host names and IP addresses in socket errors, and the credentials of `Authorization` values (`Bearer`, `Basic` and `Digest`).
- A single sign-on callback, success or error, is ignored when no sign-in is in progress, so another app can no longer cancel or reset a sign-in that hasn't started.
- The GitLab mirror passes its tokens in request headers instead of in remote URLs.
- App settings, including the server address, are no longer in device backups on Android and iPhone. They are kept in the app's private folder, which backups leave out, and move there on the first launch after the update. A restored device starts with default settings, as it already started signed out.
- When the server redirects a request to another host, the device ID is dropped along with the credentials.
- The app refuses a server answer larger than 8 MB instead of reading it all into memory.
- On iPhone, the error text of HealthKit failures is logged as private, so it no longer shows in device logs.
- Release builds no longer print app errors to the device log, where their text skipped the redaction diagnostics apply. Diagnostics and opt-in crash reports still record them.
- The Android app turns off backup, as the Wear OS app already did. Its own files were already left out, so a backup only carried files the app's libraries keep, such as the background job database. Device-to-device transfer, which some Android 12 and later devices still run, keeps leaving out the activity, health and secure-storage files.

### Removed

- Unused code in the app: the `AppScope` widget, `ActivityGpxFileWriter`, unused theme tokens and constants, the client's unused PUT and DELETE requests, the legacy token setters, the unused geolocator background-location settings, and getters and members that only tests read.
- Unused or duplicated code in the native apps: unused status and reason constants in the Android and iOS recorders, including the `unsupportedPlatform` failure reason; the duplicate Android launch background; a second elapsed-time calculation in the phone recorders and a second distance formula in the Android recorder; the Wear OS app's stored auto-pause delay and point speed, which Health Services never provides; the Wear OS handoff's health workout ID parameter; and two Apple Watch outbox reads only tests used.

## [v0.12.3+25] - 2026-11-26

This release requests only the health data the apps use, after Google Play rejected 0.12.2 under its Health Connect minimum-scope policy, and updates the dependencies.

### Changed

- Health Sync on Android no longer asks for step counts or calories, which no feature used. It still imports workouts, routes, heart rate and distance. The Health Connect privacy text no longer lists steps or calories in any language.
- The Apple Watch app no longer asks to read workouts or active energy. It reads only heart rate and distance, which the workout screen shows, and still saves energy with the workout. The Health read description no longer mentions energy in any language.
- A manifest test fails if the Android app declares a Health Connect permission outside the expected set.
- Dependency updates:
  - `universal_ble` 3.4.1, `connectivity_plus` 7.3.2 and `flutter_svg` 2.5.1. A `dbus` override lets them resolve alongside `geolocator_linux`, whose latest release still requires `dbus` 0.7; the app does not build for Linux.
  - Android Gradle plugin 9.5.3 for the phone and Wear OS builds.
  - Compose BOM 2026.11.01 for the Wear OS app, which now compiles against SDK 37.1. The CI builder image installs that platform.

### Removed

- The `READ_STEPS` and `READ_TOTAL_CALORIES_BURNED` Health Connect permissions, and the unused calories field of imported workouts.

## [v0.12.2+24] - 2026-11-26

This release adapts the app to large screens and fixes the findings of a full review of the app, its native code and CI. Recording stays smooth on long activities, watch workouts are safer, and the iOS app meets App Store privacy requirements.

### Added

- Privacy manifests (`PrivacyInfo.xcprivacy`) for the iPhone and Apple Watch apps, which App Store Connect requires. They declare the required-reason APIs the apps use (file timestamps, system boot time and `UserDefaults`), and the health and location data they collect.
- Ambient (always-on) mode in the Wear OS app. During a workout the dimmed screen shows only the metrics and updates on each ambient tick instead of every second.
- The Wear OS workout screen shows when GPS is acquiring or lost, and when heart rate is unavailable.
- Settings shows "Not secure (HTTP)" for a server that uses plain HTTP, under the account and in Server settings.
- Shared test vectors (`test/fixtures/*_vectors.json`) for logic implemented on more than one platform. They cover distance, session timing, audio announcement thresholds, scheduling and speech, and BLE sensor parsing, and the Dart, Kotlin and Swift tests load the same files.
- Architecture tests that:
  - stop features from reaching into `AppServices`;
  - limit what the map imports from the activity feature;
  - cap source file size, so large files can only shrink.

### Changed

- Screens fit large displays such as an unfolded iPhone Duo, a tablet or a phone in landscape. Settings, sign-in, health and activity screens keep their content at most 640pt wide and centred instead of stretching edge to edge, and the side margins still scroll.
- When there is room for both (840pt or wider, such as an unfolded iPhone Duo in landscape), the activity history shows the list and the selected activity side by side. Narrower windows open an activity on its own page as before, and the list keeps its scroll position when the device is folded, unfolded or rotated.
- The iOS workflow builds and tests with Xcode 27.2 on GitHub's Xcode 27 runner image and runs on an iPhone Duo simulator when one is available. The macOS 26 image only has Xcode 26, and from April 2027 App Store uploads must be built with the iOS 27 SDK.
- The map no longer rebuilds every second during a recording. Only the stats update each second, and the route is redrawn when it gains points. New points are appended without copying the whole track, so long recordings stay smooth.
- Large GPX files are built and parsed off the UI thread. Route parsing accepts track point attributes in any order and with either quote style.
- Health Sync's auto-sync on resume reads only workouts since the last successful sync, with a 48-hour overlap, instead of the whole default range.
- Failed uploads wait before retrying: 1 minute at first, doubling up to 6 hours. The retry state survives restarts (database schema version 10), and a manual retry is never delayed.
- The map stops its location updates while the app is in the background.
- Changing units updates only the screens that show units, instead of rebuilding the whole app.
- On Android:
  - The recorder service renews its wake lock every few minutes instead of holding one with no timeout.
  - BLE sensors reconnect with backoff after a connection error.
  - The app declares support for predictive back.
  - The stop-recording dialog lists its buttons in the same order as on iPhone.
- The diagnostics file moved into the app's private folder, which is excluded from device backups. An existing file is moved there on first launch.
- The native iOS and watchOS code builds in Swift 6 language mode, with strict concurrency checks.
- Internal changes:
  - Screens receive their dependencies through their constructors.
  - The BLE clients, dialogs, API requests and diagnostics each share one implementation instead of copies.
  - The largest files are split.
  - The geolocator recorder, used only by tests, moved to test helpers.
- CI changes:
  - Every job has a timeout.
  - Android builds cache Gradle dependencies.
  - Dependabot also updates the Wear OS build.
  - The Flutter version lives in `.flutter-version`, and the coverage exclusions in `.github/coverage-excludes.txt`, each with one source of truth.
  - The Gradle wrapper is checked against its checksum.
  - The iOS workflow pins Flutter to a commit.
  - The `discarded_futures` and `only_throw_errors` lints are on.
- The README says the iOS workflow runs only on pushes to `main` and on manual runs, not on pull requests.

### Fixed

- A Wear OS workout is no longer cut short when Health Services reports a temporary error while the watch app relaunches. The app retries, keeps the saved workout, and does not let a new workout replace it.
- Workouts no longer stay on the watch when a confirmation from the phone was missed. The Wear OS app checks for the phone's confirmations when it launches, and both watch apps accept confirmations from a newer phone app.
- Spoken distances and speeds round the same way on Android and iPhone. For 1.25 km, Android said "1.3 km" and iPhone said "1.2 km".
- On Android, a BLE heart-rate packet whose energy field is cut short is now rejected, as the app's other parser already did.
- On Android, destructive confirmations show their action in the error colour.
- On iPhone, a watch confirmation is no longer lost if the app stops while sending it.
- Health Connect being missing or unavailable is reported as such, not as permission denied.
- A route that fails to load, or a failure while processing the upload queue, is recorded in diagnostics instead of failing silently or as an unhandled error.

### Security

- Release builds pass the signing passwords only to the steps that sign, check out without saved credentials, and attach APKs from a separate job that is the only one allowed to write to the repository.
- Diagnostics redact server hostnames and ids in URL paths, and more credential keys such as `session_id` and `code_verifier`.
- Watch payloads larger than 32 MB are dropped instead of being read into memory. Payloads from a newer watch protocol version stay on the watch until the phone app can read them.

### Removed

- The legacy `NSLocationAlwaysUsageDescription` key on iPhone.
- `android:usesCleartextTraffic` from the Android manifest. The network security config still allows HTTP for self-hosted servers.
- Unused helpers and the Wear OS app's unused `lifecycle-service` dependency.

## [v0.12.1+23] - 2026-11-25

This release fixes how the Wear OS app is built and how the iOS workflow runs. The apps behave the same as in 0.12.0.

### Fixed

- The iOS workflow passes again. Since the Apple Watch app was added, rebuilding the app for the simulator takes about two minutes longer, which pushed the integration-test step past its 12-minute limit while the app was launching. The step now allows 20 minutes, and checks the booted simulator with `xcrun simctl list devices booted` instead of `flutter devices`, whose search for wireless devices took over three minutes on the runner.

### Changed

- The Wear OS app builds with the Kotlin support built into Android Gradle Plugin 9, without the `org.jetbrains.kotlin.android` plugin. Its standalone build no longer sets `android.builtInKotlin=false` and `android.newDsl=false`, which it had copied from the phone build, so it builds without deprecation warnings. The phone build keeps both settings, because the Flutter Gradle plugin still uses the legacy variant API.
- The README says the Wear OS bundle goes on a Wear OS track of the Play listing; Google Play rejects a watch bundle on a phone track.

## [v0.12.0+22] - 2026-11-24

This release adds watch apps for Apple Watch and Wear OS. Each records outdoor workouts on the watch and hands them to Endurain on the phone, which uploads them like any other activity. It also adds an optional countdown before a recording starts, on the phone and on both watches.

### Added

- An Apple Watch app (watchOS 10 or newer), installed with the iPhone app. It records outdoor runs, rides, walks and hikes with GPS, heart rate and distance, and saves each workout and its route to Health. Pausing starts a new track segment.
  - The finished workout is sent to the iPhone in the background, even if the phone is out of range when the workout ends. Endurain stores it as a local activity and uploads it like a workout recorded on the phone.
  - A workout interrupted by a crash or a forced quit is resumed when the app relaunches. If watchOS ended it, the app finishes and sends what was recorded instead.
  - The watch app, its permission prompts included, is available in all the app's languages.
- A Wear OS app (Wear OS 3 or newer), built with Health Services and Compose for Wear OS. It records outdoor runs, rides, walks and hikes with GPS, heart rate and distance, and shows the workout as an ongoing activity on the watch face. Pausing starts a new track segment.
  - The finished workout is sent to the phone over the Wearable Data Layer, which delivers it whenever the devices connect, even if Endurain is not running.
  - A workout interrupted by a killed process is picked up again when the app relaunches. If Health Services ended it, the app finishes and sends what was recorded instead.
  - The Wear OS app is available in all the app's languages. It is a separate build (`android/wear`) published under the same Play listing. GitHub releases attach it as `wear-release.apk`, next to the phone's `app-release.apk`, signed with the same key.
- Phone-side support for companion watch apps. A watch app hands finished workouts to the phone over a platform channel (`endurain/watch_transport`). It is served by a WatchConnectivity bridge on iPhone and a Wearable Data Layer bridge on Android. Each keeps every received workout in a durable inbox until it has been stored.
- A watch session is confirmed back to the watch only once the phone has stored it. These sessions stay queued on the watch instead:
  - sessions that are not finished yet;
  - sessions whose points this app version cannot read;
  - workouts with a duration but no GPS route, such as one recorded with location turned off. The server does not accept a GPX without track points yet.
  - The Apple Watch keeps every workout until the iPhone confirms it, and sends a delivered workout again if the iPhone has not confirmed it within 10 minutes. On Wear OS, a workout the phone never confirmed is dropped from the watch after 90 days, since the phone keeps its own copy.
- Duplicate protection for watch workouts:
  - The app remembers the last 1,000 sessions it received. A session the watch sends again is not uploaded twice, even if its local copy was deleted.
  - Health Sync never offers or imports a workout the Endurain watch app saved to Health, even when it reaches Health before the watch's own transfer arrives. It also skips any HealthKit or Health Connect workout that a received watch session already covers.
- Watch sync runs when the app starts, when it returns to the foreground, and when the watch signals new sessions. Only one sync runs at a time, with one extra pass for sessions that arrive during a sync.
- Local diagnostics breadcrumbs for watch syncs that have pending sessions, and for sessions left on the watch. Builds without a watch record none.
- An optional countdown before a recording starts, to put the phone away or get into the saddle first ([#47](https://github.com/endurain-project/endurain-flutter/issues/47)). Turn it on under Settings → Recording → Start countdown and pick 3, 5, 10, 15 or 30 seconds. It is off by default.
  - The countdown screen shows the seconds left, with buttons to start now, add 10 seconds or cancel.
  - The last three seconds are spoken, followed by "Recording started" once recording begins. The voice can be turned off, and it uses the language and ducking settings of audio announcements.
  - Location updates run during the countdown and are thrown away, so GPS has a fix for the first point. They also keep the app running in the background, so the countdown does not stall:
    - On iPhone, this covers a locked screen.
    - On Android, it runs in the recorder's foreground service, which also covers switching to another app. The recording then starts inside that same service, so it starts on time even with another app in front.
  - Location permission is settled before the countdown starts, so a permission prompt never appears after the phone is put away.
- A start countdown on the Apple Watch and Wear OS apps, set on the watch itself: Off, 3, 5 or 10 seconds. It is off by default.
  - The watch taps the wrist for the last three seconds and once more when recording starts. The countdown screen has Start now and Cancel buttons.
  - The workout session is prepared during the countdown (`HKWorkoutSession.prepare()` on Apple Watch, `prepareExerciseAsync` on Wear OS). This keeps the app running with the wrist lowered and warms up GPS and heart rate. Nothing is recorded or saved until the countdown ends, and cancelling leaves nothing behind.

### Fixed

- A temporary health-platform read error no longer disconnects Health Sync. That covers a rate limit, Health Connect being busy, and a locked iPhone. Since `health` 14 these errors are raised instead of returning an empty list of workouts. Only a permission error now disconnects Health Sync; other read errors are shown without disconnecting.
- Health Sync on iPhone now imports every heart rate reading of a workout, not one value per ~5 minutes ([#39](https://github.com/endurain-project/endurain-flutter/issues/39)). HealthKit stores heart rate from some recordings, such as Apple Workout, as condensed series, and the `health` plugin read each series as a single value. Endurain now reads each workout's readings with `HKQuantitySeriesSampleQuery` over its own platform channel (`endurain/health_heart_rate`), and falls back to the plugin read if that fails.
- A route point now takes the heart rate reading whose time interval covers it, or the nearest reading within 10 seconds (was 5 seconds, measured from the reading's start only). Short gaps between readings no longer leave route points without heart rate, on iPhone and Android.
- The `health.read_workouts` diagnostics breadcrumb now records the number of heart rate readings, where they came from, and how many route points got one. A failed series read records `health.heart_rate_series_failed`.
- **Sign-in:** a storage error during a token refresh no longer signs you out, and a late refresh failure can no longer end a newer sign-in. When the server ends a session, the app switches to guest mode right away. Sign-out errors are shown, and a sign-in no longer reports failure after it succeeded.
- **Uploads:** an expired sign-in no longer leaves pending activities stuck; they upload after the next sign-in. HTTP 408 and 429 are retried. An activity that was already saved is no longer uploaded again after recovery.
- **Recording:**
  - A recording is no longer marked failed when a sensor reading, a pause or an auto-pause arrives at the wrong moment.
  - Tapping Pause during an auto-pause now pauses for real.
  - Long recordings no longer slow the app down over time.
  - On iPhone, a recording continues after iOS terminates the app. Resuming from auto-pause restarts time announcements, and cached or invalid GPS fixes no longer add distance.
  - On Android, a recording interrupted in the background shows a notification and no longer counts the gap as moving time. The recorder no longer starts without location permission, and the GPS warm-up stops when the app is closed during a countdown.
- **Health Sync:**
  - Returning to the app no longer replaces the workout list you are browsing, and a selected workout that cannot be found is reported as failed.
  - On iPhone, back-to-back workouts no longer share GPS routes.
  - A failed heart-rate read no longer imports workouts without heart rate.
  - On Android, loading older workouts stops once Health Connect history access is declined, with a message explaining why, instead of asking again on every page.
- **Sensors:**
  - A Bluetooth sensor that drops out reconnects automatically.
  - Two reconnect attempts at launch no longer cancel each other.
  - Cadence shows 0 while coasting, and stale heart-rate and power readings are no longer recorded on Android.
- **Settings:** Settings shows the current server after signing in to another one.
- **Watches:**
  - The Wear OS app starts a workout when only some permissions are granted.
  - Its workout notification no longer stays up after a restore, and a failed start no longer leaves the exercise running.
  - The Apple Watch no longer creates a duplicate workout when session recovery fails, or loses a point after a crash.
- **Privacy:** diagnostics redact JSON-quoted secrets and bare tokens, and redirects to another server no longer resend request bodies.
- **Android 8:** reading the device's unit system no longer crashes the app on Android 8.x, which lacks the API it used.

### Changed

- Settings is now grouped into sections: Account, General, Recording, Devices & integrations, Data, and Privacy & support. Before, every entry was in one long list.
- The "Keep uploaded GPX files" switch moved from the main Settings list to the top of Settings → Activity history. It is shown even when the history is empty.
- The map tile server URL moved from Settings → Server to its own Settings → Map tiles screen, so the Server screen only shows the account and Log out. The URL is still stored per server, so Map tiles is hidden in guest mode. Signing in again replaces it with the server's tile setting only when the server has one, so a custom URL is no longer cleared by an empty server setting. The URL must contain `{z}`, `{x}` and `{y}`, and only supported placeholders. The map picks up a new URL without restarting.
- On iPhone, recording works with While Using location access. Always access is only needed to continue a recording after iOS terminates the app; switching from Always to While Using mid-recording keeps recording.
- Uploads wait for the server's `Retry-After` (up to a minute) before retrying; a longer wait leaves the activity queued for the next automatic upload.
- Text shown by the system outside the Flutter UI is now translated into all the app's languages: Android notifications and the Health Connect explanation, iPhone permission prompts, and the Wear OS and Apple Watch apps. On Android 13 and newer the app's languages appear in the system's per-app language setting. Devices set to Brazilian Portuguese get the Portuguese text.
- Translations were reviewed in every language. Health Sync and device-access text that had been machine-translated now reads naturally (for example, "Clear" a selection no longer reads as "obvious"), brand names such as Health Connect are no longer translated or transliterated, each language uses one consistent form of address, and second counts use proper plural forms.
- The Android app now includes Google Play Services' Wearable Data Layer (`play-services-wearable`) for the Wear OS link. Builds can leave it out with `--android-project-arg=endurain.wearable=false`; the watch link then reports "unsupported" and nothing else changes. The app still contains `play-services-location`, which `geolocator` already brought in.
- Updated dependencies: `health` 14.0.0, `sentry` 10.6.0 and `flutter_svg` 2.5.0, plus their transitive updates.
- Android builds now use Gradle 9.9.2 and Android Gradle Plugin 9.5.2.
- The CI builder image and workflows use Flutter 3.50.1, on a refreshed Java 25 base image.

## [v0.11.1+21] - 2026-11-24

### Fixed

- Single sign-on now finishes signing in. Flutter's built-in deep linking also handed the SSO callback to the app's router, which sent it to the home screen and closed the login screen before the sign-in could complete. The app now leaves incoming links to `app_links` alone, on Android and iOS.
- Local diagnostics no longer turn themselves off after the app is closed and opened again. Closing the app could interrupt a write of the report, leaving a file the next launch could not read, and the opt-in is stored in that file. The report is now written atomically, so an interrupted write keeps the previous one.

### Added

- A header in the local diagnostics report with the app version, build mode, platform, OS version, and device model, read with `device_info_plus`. The device's name and identifiers are never read into the report.
- More local diagnostics breadcrumbs: each step of a single sign-on, screen changes and router redirects, tab changes, session changes with their reason (signed in, signed out, session ended, unreadable storage), failed token refreshes, failed HTTP requests by endpoint template and status, and every error shown to the user. Failure breadcrumbs now include the error code, HTTP status, and cause instead of only the error type.

### Changed

- The local diagnostics report keeps 150 breadcrumbs instead of 40, and up to 10 errors instead of 8. Consecutive lifecycle changes are folded into one breadcrumb, so a trip to the background no longer pushes out six older entries.
- The diagnostics report format is now version 2, which adds the header.
- Auth, SSO, server settings and API requests share one HTTP client.
- The README documents the `com.endurain.endurain:/auth/sso/callback` address and the diagnostics report's contents.

## [v0.11.0+20] - 2026-11-17

This release requires Endurain server v0.21 or newer, and older app versions cannot sign in to a v0.21 server. If your server sets `ALLOWED_REDIRECT_URIS`, it must include `com.endurain.endurain:/auth/sso/callback` for single sign-on to work.

### Security

- Crash reports sent to Sentry now drop request data, user information, extras and breadcrumbs, and redact event messages and tags, keeping only device, OS, app and runtime context.
- Error text from an SSO sign-in callback is no longer shown to the user, since any app can trigger that deep link. A generic localized error is shown instead, or a specific one when the link carries one of the server's documented failure codes.
- The refresh token is sent in the request body instead of the `Authorization` header, as Endurain v0.21 requires.
- Secure storage is configured with explicit hardened options: Keychain items are available after first unlock and stay on the device, and a transient Android Keystore failure no longer silently erases the stored server and session.

### Fixed

- Remembered heart rate sensors now reconnect reliably on Android. Native Bluetooth addresses are normalized so they match the stored device IDs, and cold starts and returning to the foreground retry the reconnect instead of trying once (#38).
- The configured server URL now survives a secure storage failure or reset thanks to a non-secret mirror. Falling back to the mirror is recorded in diagnostics.
- A missing multi-factor session now shows its own error instead of an unrelated one.
- Activity uploads no longer poll a finished job until they give up and retry, and the app now waits the interval the server asks for between checks.
- Failed uploads and sign-in steps now say why: the file is too large or of an unsupported type, an administrator requires two-step verification the account has not set up, or there were too many sign-in attempts.

### Changed

- Compatibility with Endurain server v0.21: sign-in follows the server's steps (including a second factor after single sign-on), uses the new token exchange route and PKCE form fields, accepts UUID account and provider ids, reads the paged provider list and the renamed public settings route, loads uploaded provider icons, and stores and sends the device id so a sign-in from this app is not reported as a new device each time. Uploads follow the new `/jobs/{id}` API, and an upload refused because the server already has 10 in progress is retried later.
- The single sign-on callback is now `com.endurain.endurain:/auth/sso/callback` on Android and iOS, and the app checks the server allows it before opening the browser. Links to the old `endurain://` address no longer open the app.
- Android release builds no longer need the temporary ProGuard rules. `shared_preferences_android` is now required at 2.5.2 or newer, which ships its own consumer rules.
- Internal restructuring: the app wiring and navigation moved to `lib/app/`, the core services were split into `auth`, `network`, `diagnostics` and `location` packages, and the recording service and map screen were broken into smaller focused components. There are no user-visible changes.
- Stricter lint rules (`avoid_dynamic_calls`, `directives_ordering`, `unnecessary_lambdas`) and sorted imports.
- Updated localized error and health access strings.
- Updated dependencies and raised the minimum to Flutter 3.50.0 (Dart 3.14.0); the CI builder image and workflows use it. Android builds now use Gradle 9.9.1, Android Gradle Plugin 9.5.1 and Kotlin 2.4.21, and the Flutter build image uses Java 25.

### Added

- Activities and health imports saved before the server moved to Endurain v0.21 follow their account to its new id. They are moved silently when the username matches, and the user is asked when it cannot be matched, so queued uploads still go out and no health workout is imported twice.
- A "choose a new password" step at sign-in, for accounts whose password an administrator set.
- Live heart rate from HealthKit during iOS recordings (iOS 26+). Sources such as AirPods Pro 3 now fill heart rate on recorded points; readings from a connected Bluetooth sensor still take priority (#23).
- On-device login flow smoke tests (`integration_test/`), run in CI on an Android emulator and an iOS simulator, plus Dependabot configuration.
- Unit tests for the recording clock, permission gate and sensor session.

## [v0.10.2+19] - 2026-10-21

### Fixed

- Wrong max speed and pace spikes (#11). GPS fixes that imply a speed the activity cannot reach (for example 80 km/h while running), including a poor first fix after a pause, are now dropped before the GPX is uploaded and before on-device stats are computed. Max speed is also taken from a short median window so a single glitch can no longer set it.
- Android release builds getting stuck on a blank splash screen at launch, and language, units, audio and sensor settings failing to load. R8 minification renamed the Kotlin classes that `shared_preferences_android` 2.5 (introduced with v0.10.0) looks up by name over JNI, so every preferences read failed (flutter/flutter#194649). ProGuard rules now keep those classes (temporary, until `shared_preferences_android` 2.5.2 ships its own), a failing or stalled crash-reporting start can no longer prevent the app from starting, and launch no longer waits on the network to confirm a stored session: the session is restored immediately and verified in the background.
- The app no longer hangs on the splash screen when secure storage cannot be read at launch. It starts in guest mode and restores the signed-in session when the storage becomes readable again. Signing in recovers from an unusable store (for example an invalidated Android Keystore key), logout still clears local data when the stored session cannot be read, and queued activity uploads retry instead of failing (#27).

### Changed

- Stronger elevation smoothing (9-sample median, 21-sample moving average) for the elevation gain shown on the device, matching the updated Endurain server so both report the same value (#17).

## [v0.10.1+18] - 2026-10-20

### Fixed

- Added vertical padding to iOS list tiles with subtitles so wrapped subtitle text no longer touches the top and bottom edges (for example in Audio Announcements settings).

## [v0.10.0+17] - 2026-10-20

### Added

- Auto-pause and auto-resume for recordings. Recording pauses automatically when you stop moving and resumes when you start again, with a configurable delay and optional audio announcements (localized).

### Changed

- Compatibility with Endurain v0.20.0: uploads now wait for the server to finish importing the activity before marking it as uploaded, so failed imports are no longer reported as successful. Import errors are shown as localized messages.
- Updated dependencies, including `sentry` 10.1.0 and `universal_ble` 3.1.0.

## [v0.9.2+16] - 2026-10-07

### Fixed

- Reconnect to active native recordings after reopening the app without pausing them or creating a replacement activity. Restart interrupted collection within the same session and keep explicit pauses unchanged.
- Preserve recordings before their first GPS fix and after recorder failures. Failed recordings require an explicit stop before saving or uploading, and remain available for resume or discard.
- Replay persisted and live GPS points once using session-scoped offsets, retain connection ownership, and support retrying local finalization without replacing the recording.
- Preserve captured iOS heart-rate, power, and cadence readings across recording relaunches using a session-scoped durable sensor log.
- Reject unsuccessful iOS recording-state writes instead of acknowledging failed start, pause, resume, or stop transitions.

### Changed

- Show Resume and Stop controls for recoverable failed recordings, and allow the stop confirmation (save or discard) to open for them.
- Updated `cupertino_icons` to 2.0.0, refreshed locked dependencies, and bumped `actions/upload-artifact` to v7.0.2 in the Android APK workflow.
- Added Robolectric-based Android native recorder tests, expanded iOS recorder tests, and documented the active recording recovery contract and manual relaunch QA in the README.

## [v0.9.1+15] - 2026-09-11

### Fixed

- Corrected distance announcement interval options and snapping so 0.5 is available instead of 0.6.
- Prevented an audio announcement preview crash when no `ScaffoldMessenger` is available.
- Aligned Flutter and Dart versions to Flutter 3.47.3 and Dart 3.13.3 across the app, Docker builder, and CI workflows.

## [v0.9.0+14] - 2026-09-04

### Added

- Added configurable activity auto-pause and auto-resume with movement detection, resume hysteresis, and process-recovery support.
- Added localized, on-device audio announcements for distance or elapsed-time milestones during foreground and background activity recording, including distance, duration, lap plus overall pace or speed, and automatic pause or resume cues.
- Added audio announcement settings with a master switch, per-activity enablement and distance/time intervals, metric/imperial defaults, optional audio ducking, and an audible per-activity preview.
- Added durable milestone tracking and privacy-safe native failure logging so delayed updates and recorder restarts do not replay stale milestones, while speech failures cannot interrupt activity recording.
- Added a contributor license agreement, pull request attestation, and required-status workflow for relicensing rights over accepted external contributions.

## [v0.8.2+13] - 2026-08-30

### Fixed

- Unified the duration shown in completion, history, and activity details, and calculated running pace from total time over distance.
- Kept the HealthKit connection marker device-local so restored preferences cannot be mistaken for authorization on another device.

### Changed

- Moved the "keep uploaded GPX files" and health auto-sync settings out of the platform keychain into the regular preference store. These two preferences reset to their defaults once on upgrade.
- Updated `go_router` to 18.0.0, `material_ui` to 1.1.0, `cupertino_ui` to 1.0.1, and `androidx.core:core-ktx` to 1.19.0.

### Security

- Added build-time managed-cloud HTTPS policy and tile-server host allowlist configuration, with Android and iOS transport-policy parity checks.

## [v0.8.1+12] - 2026-08-26

### Fixed

- Activity metrics calculations, including elevation, speed, and average speed, with expanded test coverage.

### Changed

- Updated `flutter_secure_storage` to 11.0.0 and adjusted Android SDK compile options accordingly.
- Updated the Android Gradle Plugin to 9.1.1 and the Android platform/`compileSdk` version, with related Dockerfile updates for additional platform support.

## [v0.8.0+11] - 2026-08-21

### Changed

- Upgraded to Flutter 3.47.x and migrated the adaptive UI layer to the `material` and `cupertino` design libraries.
- Updated localization delegates and test imports to match the migration.
- Removed the unused `Podfile` and related CocoaPods configuration.
- Cleaned up build configuration, dependencies, and Dockerfile comments/directory naming.

### Fixed

- `flutter_secure_storage_darwin` checksum in `Podfile.lock`.
- Release tagging logic in the CI workflow.

## [v0.7.3+10] - 2026-08-12

### Fixed

- Diagnostics remote-enable subtitle localization consistency across languages.

### Changed

- Added `.dockerignore` and updated the CI workflow to respect it.

## [v0.7.2+9] - 2026-08-12

### Added

- `AdaptiveListTileSubtitle` widget for consistent subtitle styling in adaptive list tiles.
- `DeviceMeasurementSystemChannel` for locale-based measurement system (metric/imperial) resolution.

### Fixed

- Device measurement system service integration with app infrastructure.

## [v0.7.1+8] - 2026-08-11

### Added

- Imperial units support.
- CI workflows for validating Conventional Commits and building the CI Docker image.
- `FUNDING.yml`.
- GitLab mirror workflow for repository synchronization.

### Fixed

- Recording blockers preventing activity recording in certain conditions (#14).
- Missing `ITSAppUsesNonExemptEncryption` key and unclear HealthKit usage description in `Info.plist`.
- GitHub repository/GPX documentation links after migrating the project from Codeberg to GitHub.

### Changed

- Updated Android build configuration and Dockerfile for improved compatibility.
- Migrated project URLs and localization strings from Codeberg to GitHub.

## [v0.7.0+7] - 2026-07-23

### Added

- Remote crash diagnostics with opt-in reporting (#13).

## [v0.6.0+6] - 2026-07-21

### Added

- Recording of power and cadence from external Bluetooth sensors (#12).

## [v0.5.2+5] - 2026-07-20

### Added

- Health Connect permissions and enhanced health data handling.

## [v0.5.1+4] - 2026-07-19

### Added

- Autofill support in the login form.

## [v0.5.0+3] - 2026-07-17

### Added

- Bluetooth heart rate sensor support (#11).

## [v0.4.0+2] - 2026-07-15

### Added

- Richer post-recording activity summary, persisted metrics, and route map (#10).

### Fixed

- `apksigner` path resolution using `ANDROID_SDK_ROOT` in the Android release workflow.

## [v0.3.0+1] - 2026-07-14

### Added

- Health data integration (read/write) with permission handling.
- Regression tests for Android 15 edge-to-edge enforcement in `AdaptiveScaffold`.
- Guest recordings now bind to the active connection on sign-in.

### Changed

- Modernized the Android CI pipeline and enhanced the Android release workflow with version inputs and signing checks (#9).

### Fixed

- CI runner memory tuning for build stability.
- Profile fetch retry after PKCE token exchange.

## [v0.2.0] - 2026-06-29

### Added

- Language selection with locale persistence, including European Portuguese and additional language support.
- Offline guest mode and session management.
- Diagnostics on/off switch with translations.
- Comprehensive tests for map features and settings.

### Changed

- `CupertinoListSection` now uses a transparent background.

## [v0.1.0] - 2026-06-01

### Added

- Core activity recording: GPS tracking, stats calculation, GPX generation, and direct upload to the Endurain server.
- Background location tracking during recording, including low-accuracy fix filtering on Android.
- Local SQLite-backed activity store (`SqfliteActivityStore`) with pagination, migration from the legacy manifest format, and schema versioning.
- Durable upload recovery with retry and idempotency handling, including automatic retries on app resume and network restoration.
- GPX export/share for recorded activities.
- Diagnostics screen with local report sections.
- Adaptive UI components (Material/Cupertino) for cross-platform consistency.
- Managed transport policy: rejects insecure HTTP and validates tile-server/API hosts in managed deployments.
- CI workflows for automated builds, Android APK signing, and a prebuilt Docker builder image.

### Fixed

- Distance creep across paused recording segments in `ActivityStatsCalculator`.
- Various secure storage, refresh-token, and Android provider-disabled recording edge cases.
- iOS share sheet position origin for the GPX share sheet.

### Security

- Bound `ApiResponse.errorDetail` to prevent arbitrary server text from being rendered in the UI.
- Single-flight refresh token mechanism in `AuthService`.

## [v0.0.1] - 2025-12-11

### Added

- Initial Flutter mobile app scaffold for Endurain, including SSO/PKCE authentication, server settings, and README documentation.
