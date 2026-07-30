# WorkManager keep rules
-keep class androidx.work.impl.WorkDatabase_Impl {
    public <init>(...);
}

# Room keep rules
-keep class * extends androidx.room.RoomDatabase {
    <init>(...);
}

# General WorkManager
-keep class androidx.work.impl.background.systemalarm.SystemAlarmService { *; }
-keep class androidx.work.impl.background.systemjob.SystemJobService { *; }
-keep class androidx.work.impl.foreground.SystemForegroundService { *; }
-keep class androidx.work.impl.diagnostics.DiagnosticsReceiver { *; }
-keep class androidx.work.impl.utils.ForceStopRunnable$BroadcastReceiver { *; }
-keep class androidx.work.impl.background.systemalarm.ConstraintProxy$BatteryChargingProxy { *; }
-keep class androidx.work.impl.background.systemalarm.ConstraintProxy$BatteryNotLowProxy { *; }
-keep class androidx.work.impl.background.systemalarm.ConstraintProxy$StorageNotLowProxy { *; }
-keep class androidx.work.impl.background.systemalarm.ConstraintProxy$NetworkStateProxy { *; }
-keep class androidx.work.impl.background.systemalarm.RescheduleReceiver { *; }
-keep class androidx.work.impl.background.systemalarm.ConstraintProxyUpdateReceiver { *; }

# Flutter Workmanager plugin might need these
-keep class com.baseflow.googleapiavailability.* { *; }
-keep class com.baseflow.permissionhandler.* { *; }

# Handle obfuscation of WorkManager classes
-dontwarn androidx.work.impl.**
