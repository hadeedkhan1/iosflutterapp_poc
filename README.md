# time_tracker

A new Flutter project.


Things that were good resources:

Notifications: https://github.com/orgs/community/discussions/160398 




Notifications:
   build.gradle.kts:
       Added coreLibraryDesugaring Dependency at the bottom
       Added isCoreLibraryDesugaringEnabled = true in CompileOptions
   AndroidManifest.xml:
       Added user permissions
       Updated service and intent blocks for notification permissions and handling
    main.dart:
        Added a lot of stuff to listen to events and post to the notification widget. 
        Added handling
        other small tweaks
    Home.dart: 
        Added a palce next to where it updates app UI to also update notification 
        small tweaks