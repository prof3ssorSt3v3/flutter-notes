# notify

A Flutter project to demonstrate using `flutter_local_notifications`.

## Getting Started

The following steps need to be followed to use the local notifications package on iOS and Android.

### Packages to add to pubspec

- flutter_local_notifications: ^19.5.0
- timezone: ^0.10.1
- flutter_timezone: ^5.0.1

### Android specific

Starting with the `android/app/src/main/AndroidManifest.xml` file, inside the `<manifest>` element, add `<uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />`.

Inside the `<application>` element, add:

```xml
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
<service
android:name="com.dexterous.flutterlocalnotifications.ForegroundService"
android:exported="false"
android:stopWithTask="false"
android:foregroundServiceType="<foreground service types>">
```

Then, in the `android/settings.gradle.kts` file, inside the `plugins { }` section, make sure the `id("com.android.application")` line uses a version of gradle that is 8.6 or above.

```kts
plugins {
  id("com.android.application") version "8.11.1" apply false
  //above line must be version 8.6+
}
```

Finally, in the `android/app/build.gradle.kts` file, we need to "desugar". Look for the `compileOptions` block inside of the `android` block. The `isCoreLibraryDesugaringEnabled` property needs to be set to `true`. For the source and target versions, make sure that they are version 11 or higher and that they match the version on your computer.

```kts
android {
  compileOptions {
    isCoreLibraryDesugaringEnabled = true
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
  }
}
```

Also, inside the `build.gradle.kts` add the following, outside the android block.

```kts
dependencies {
  coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

### iOS specific

In the `ios/Runner/AppDelegate.swift` file, add the import for the flutter notifications.

```swift
import flutter_local_notifications
```

Then, inside the `application` function, add the following:

```swift
if #available(iOS 10.0, *) {
  UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
}
FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
  GeneratedPluginRegistrant.register(with: registry)
}
```

## Coding

Best practice is to create a notification service in a separate dart file that can be imported. It should initialize the notification plugin and define the methods to call for either immediate or scheduled notifications.

It is important to note that the flutter local notification plugin uses the `flutter_timezone` package, NOT the standard `DateTime` object.
