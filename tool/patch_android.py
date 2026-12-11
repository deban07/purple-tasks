"""Adds alarm permissions and build settings to the Android project.

GitHub Actions runs `flutter create` first (which makes the standard Android
folder), then runs this script to add what the alarm feature needs.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"

PERMISSIONS = [
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.RECEIVE_BOOT_COMPLETED",
    "android.permission.VIBRATE",
    "android.permission.WAKE_LOCK",
    "android.permission.SCHEDULE_EXACT_ALARM",
    "android.permission.USE_FULL_SCREEN_INTENT",
]

RECEIVERS = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
"""


def patch_manifest() -> None:
    text = MANIFEST.read_text(encoding="utf-8")

    if "SCHEDULE_EXACT_ALARM" not in text:
        perms = "".join(
            f'    <uses-permission android:name="{p}"/>\n' for p in PERMISSIONS
        )
        text = text.replace("<application", perms + "    <application", 1)

    if "ScheduledNotificationReceiver" not in text:
        idx = text.rfind("</application>")
        if idx == -1:
            sys.exit("Could not find </application> in AndroidManifest.xml")
        text = text[:idx] + RECEIVERS.lstrip("\n") + "    " + text[idx:]

    # App name shown under the icon.
    text = re.sub(r'android:label="[^"]*"', 'android:label="Purple Tasks"', text, count=1)

    # Let the alarm show over the lock screen.
    if "android:showWhenLocked" not in text:
        text = text.replace(
            'android:name=".MainActivity"',
            'android:name=".MainActivity"\n            android:showWhenLocked="true"\n            android:turnScreenOn="true"',
            1,
        )

    MANIFEST.write_text(text, encoding="utf-8")
    print("Patched", MANIFEST)


def patch_gradle() -> None:
    kts = ROOT / "android" / "app" / "build.gradle.kts"
    groovy = ROOT / "android" / "app" / "build.gradle"

    if kts.exists():
        path = kts
        enable = "isCoreLibraryDesugaringEnabled = true"
        dep = 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
    elif groovy.exists():
        path = groovy
        enable = "coreLibraryDesugaringEnabled true"
        dep = "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'"
    else:
        sys.exit("Could not find android/app/build.gradle(.kts)")

    text = path.read_text(encoding="utf-8")

    if "oreLibraryDesugaringEnabled" not in text:
        if re.search(r"compileOptions\s*\{", text):
            text = re.sub(
                r"compileOptions\s*\{",
                lambda m: m.group(0) + "\n        " + enable,
                text,
                count=1,
            )
        else:
            text = re.sub(
                r"android\s*\{",
                lambda m: m.group(0)
                + "\n    compileOptions {\n        "
                + enable
                + "\n    }",
                text,
                count=1,
            )

    if "desugar_jdk_libs" not in text:
        text = text.rstrip() + "\n\ndependencies {\n    " + dep + "\n}\n"

    path.write_text(text, encoding="utf-8")
    print("Patched", path)


if __name__ == "__main__":
    patch_manifest()
    patch_gradle()
