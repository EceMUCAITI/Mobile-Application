# Weather Spot
## An app where you can save your favourite spots, check them on the map and see their weather
------
## This project contains:
* Map kit for the map and Core Location for location services.
* Local Notifications which is scheduled using UserNotifications framework.
* The camera or gallery to add a picture of the location.
* Face id to protect the settings page.
* A call to the OpenWeather Current Weather Data API to get the weather information of the location.
* A heart animation.
* Has three views.
* Uses swift data for persistant application state
------
## [The Map View](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/MapView.swift)
------
I used the Map kit by apple, when you open the map view, you are welcomed with a page showing all the saved locations. The locations are saved using SwiftData and Query.They are shown as markers in the map. Any time a location is saved, the map is updated. The camera is set to automatic, so it fits all the saved locations in one screen.
There is a user location button, which using user annotation, shows your current location once you click it and grand permission. When the screen appears the app requests users location through LocationFetcher.
The map is in the Hybrid style which mixes the satellite image and the roads and place names.
------
## [The Notification Manager](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/NotificationManeger.swift)
------
I used local notifications, which is the UserNotification framework. The local notifications means that they are scheduled on the device, so no server is needed to push the notifications.
There is two kinds of notifications in the app. One is scheduled notification to remind you to check the weather everyday. The other is to schedule notifications in one minute to test the notifications. For these to work, firstly you need to give permission to the notifications. 
First lets start from the notification permission. The permission is granted through `requestNotificationPermission()` function. It first reads the current authorization status through UNUserNotificationCenter. The first case scenario is that, the permission is not determined, so it requests permission and if you decline, it throws a `permission denied`. 
Second case is where the permission is denied, this case directly throws `permission denied`.
The third case is authorized, provisional or ephemeral, which returns without doing anything. 
The final case is `@unknown default` which checks for any unknown status and throws an unknown error.

For sending the notifications there are two functions.
The first one is `scheduleNotificationIn()` which schedules a one time notification. The `UNMutableNotificationContent()` function defines the title, and body of the notification. The `UNTimeIntervalNotificationTrigger()` function tells in how many seconds the notification appears. `UNNotificationRequest()` function bundles the content and trigger with an identifier. `UNUserNotificationCenter()` is an asynchronous function that gives the notification to ios to send it.
The second notification function schedules daily notifications `scheduleNotificationAt()`. It is almost the same but uses `UNCalendarNotificationTrigger()` as trigger, which takes a DateComponent as input to schedule notifications. and here we set the repeat to true to send the notification everyday. 
