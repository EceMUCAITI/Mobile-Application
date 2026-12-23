# Weather Spot
#### An app where you can save your favourite spots, check them on the map and see their weather

------

## This project contains:
* Map kit for the map and Core Location for location services.
* Local Notifications which is scheduled using UserNotifications framework.
* The camera or gallery to add a picture of the location.
* Face id to protect the settings page.
* A call to the OpenWeather Current Weather Data API to get the weather information of the location.
* A heart animation.
* Has three views.
* Uses swift data for persistant application state.
  
------
## [The Map View](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/MapView.swift)
------

I used the Map kit by apple, when you open the map view, you are welcomed with a page showing all the saved locations. The locations are saved using SwiftData and Query. They are shown as markers in the map. Any time a location is saved, the map is updated. The camera is set to automatic, so it fits all the saved locations in one screen.
There is a user location button, which using user annotation, shows your current location once you click it and grand permission. When the screen appears the app requests users location through LocationFetcher.
The map is in the Hybrid style which mixes the satellite image and the roads and place names.

  <img src="Weather_app_photos/current_location.png" alt="current location" width="250"> <img src="Weather_app_photos/Map.png" alt="the map" width="250">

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

<img src="Weather_app_photos/Test_notification.png" alt="Test Notification" width="250">

------
## The camera, gallery and location
------
In the application, you can add a picture to each location, you can either take a photo or you can choose one from the gallery. 
In the [camera view](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/CameraView.swift), I wrapped `UIImagePickerController` with `UIViewControllerRepresentable`. The first function is `makeUIViewController()` which creates a picker and assigns it to the camera. The `updateUIViewController()` function is only required by the protocol, that's why it is empty. The `makeCoordinator()` function creates Coordinator, which receives the events from the picker. 
When a photo is taken, `@Binding` sends the photo back, and the view is closed. If user cancels, and doesn't take a photo, `imagePickerControllerDidCancel()` closes the camera without changing the image. 

<img src="Weather_app_photos/camera.png" alt="Camera" width="250">

For picking a photo from the gallery, we use the PhotosUI framework in the [`LocationInputView`](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/LocationInput.swift). Tapping the Select Photo button opens the systems photo picker. The selected photo is stored in the `SelectedItem` as a `PhotosPickerItem`.The `.onChange` detects the selection and loads the image data asynchronously with `loadTransferable`, keeping the interface responsive. 
The save location button compresses the image to jpegData and saves it with the Location using SwiftData.

<img src="Weather_app_photos/gallery.png" alt="Gallery" width="250">

### Location

Here we can either put in the coordinates ourselves or get out current location. The [`Location Fetcher`](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/LocationFetcher.swift) uses the `CoreLocation` framework. 
The `request()` function checks if we have permission. If it is not set yet, ios asks for permission. After the permission is granted the `requestLocation()` function and gets users current location as Last Location. If permission is denied, an error message is set. 
The location button in the [`LocationInputView`](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/LocationInput.swift) sets the location to the LastLocation if there is one, if not it sends a request. Then the save location button saves the coordinates.

<img src="Weather_app_photos/location_input.png" alt="Location Input" width="250">

----
## [FaceId and the settings page](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/Settings.swift)

The settings page is protected by a faceId. It is using the `LocalAuthentication` framework. 
When the page starts the `isAuthenticated` is set to false, so you only see the Unlock button. When you tap it `authenticateWithBiometrics()` function is called. This function creates a LAContext. `canEvaluatePolicy` checks if the phone has faceId or touchId. `evaluatePolicy` asks ios to identify you and sets the isAuthenticated to true if the identification is successful, and you can see the settings. If it can't identify you, it sends an error. In this function, we use DispatchQueue, because the result arrives on a background thread and UI must update the main one.

In the settings there is a Lock Settings button which locks the settings again, by setting the isAuthenticated to false.

<img src="Weather_app_photos/locked_settings.png" alt="Locked Settings" width="250"> <img src="Weather_app_photos/settings.png" alt="Settings" width="250">

-----

## [The OpenWeather API](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/JSONWeatherData.swift)

------

This application shows the real time weather of the saved locations using the [OpenWeather Current Weather Data API](https://openweathermap.org/current).

The data is fetched from the `https://api.openweathermap.org/data/2.5/weather`. The needed parameters are the coordinates(longitude and latitude), appid (the api key), and the units.
The api key is in the Secrets.plist so that it isn't in our source code. 
The JSON response is decoded using CurrentWeather which is a Decodable struct. And it gets everything we need to add in our detail view.

In the [`LocationDetailView`](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/LocationDetailView.swift) the `loadWeather()` function calls the `fetchCurrent` function with longitude and latitude. Then downloads the data asynchronously. 
The LocationDetailView shows the location's name and saved photo, the current temperature, description and weather icon (loaded with `AsyncImage`) and feels like, min/max, humidity, wind and pressure in a grid.
The weather loads automatically when the screen appears using `.task`. 

<img src="Weather_app_photos/details.png" alt="Details Page" width="250">


------

## [Location List View](https://github.com/EceMUCAITI/Mobile-Application/blob/main/Weather_spot/LocationListView.swift) and heart animation

------
The `LocationListView` shows all saved locations, newest first, loaded from SwiftData with `@Query`. Each row has the photo, name and coordinates, and clicking the location opens the detail screen. Swipe to delete a location, or tap **+** to add one. An empty-state message appears when there are none.

Next to the title, I have added a throbbing heart animation using SwiftUI's keyframeAnimator. It is a loop of an animation where I use a SpringKeyframe first and CubicKeyframes next to make it look like it grows and keep the movement smooth. 

<img src="Weather_app_photos/empty_location_list.png" alt="Empty Locations" width="250"> <img src="Weather_app_photos/Locations.png" alt="Locations" width="250">

------

## How to run the app

-----
To run the app, you only need to add an [OpenWeather Current Weather Data API](https://openweathermap.org/current). Get a free api and add it to the `Secrets.plist` of the Weather_spot folder. And name it `OPENWEATHER_API_KEY`.
