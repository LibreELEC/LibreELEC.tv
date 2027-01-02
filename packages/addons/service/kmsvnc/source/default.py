# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026-present Eugeniusz-Gienek
"""VNC Server (kmsvnc): Kodi's screen in any VNC app, while Kodi runs.

For remote apps (Kinopilot's Live view), what's needed to connect is on Kodi's home window:
Window(Home).Property(kmsvnc.port), kmsvnc.password (when sharing it is on), kmsvnc.running, kmsvnc.error.
Anything allowed to control Kodi can read them; nothing else can.
"""

import os
import sys

import xbmc
import xbmcaddon
import xbmcgui
import xbmcvfs

ADDON = xbmcaddon.Addon()
ADDON_PATH = xbmcvfs.translatePath(ADDON.getAddonInfo("path"))
DATA = xbmcvfs.translatePath(ADDON.getAddonInfo("profile"))
sys.path.insert(0, os.path.join(ADDON_PATH, "resources", "lib"))

import kmsvnc_service  # noqa: E402

HOME = xbmcgui.Window(10000)
PROP = "kmsvnc."


def log(message, level=xbmc.LOGINFO):
    xbmc.log("[service.kmsvnc] " + message, level)


def setting_bool(addon, key, default):
    try:
        return addon.getSettingBool(key)
    except Exception:
        return default


def setting_int(addon, key, default):
    try:
        return addon.getSettingInt(key)
    except Exception:
        return default


def read_settings():
    addon = xbmcaddon.Addon()
    use_password = setting_bool(addon, "use_password", True)
    password = addon.getSetting("password")
    if use_password and not password:
        # First start (or emptied): one made here, kept in the settings
        password = kmsvnc_service.new_password()
        addon.setSetting("password", password)
        log("made a new VNC password")
    return kmsvnc_service.Settings(
        enabled=setting_bool(addon, "enabled", True),
        port=setting_int(addon, "port", 5900),
        use_password=use_password,
        password=password,
        pointer=addon.getSetting("pointer") or "mouse",
        fps=setting_int(addon, "fps", 30),
    ), setting_bool(addon, "share_password", True)


def publish(runner, settings, share):
    """What remote apps need to connect, on Kodi's home window"""
    running = runner.running()
    HOME.setProperty(PROP + "running", "true" if running else "")
    HOME.setProperty(PROP + "port", str(settings.port) if settings.enabled else "")
    HOME.setProperty(PROP + "password", settings.password if (share and settings.use_password) else "")
    HOME.setProperty(PROP + "auth", "password" if settings.use_password else "none")
    HOME.setProperty(PROP + "pointer", settings.pointer)
    HOME.setProperty(PROP + "version", ADDON.getAddonInfo("version"))
    HOME.setProperty(PROP + "error", "" if running else runner.error)


def clear():
    for key in ("running", "port", "password", "auth", "pointer", "version", "error"):
        HOME.clearProperty(PROP + key)


class Service(xbmc.Monitor):
    def __init__(self):
        super(Service, self).__init__()
        self.changed = True

    def onSettingsChanged(self):
        self.changed = True


def main():
    if not os.path.isdir(DATA):
        os.makedirs(DATA)
    log_path = os.path.join(DATA, "kmsvnc.log")
    kmsvnc_service.trim_log(log_path)
    runner = kmsvnc_service.Runner(os.path.join(ADDON_PATH, "bin"), log_path, log=log)
    monitor = Service()
    settings, share = read_settings()
    told = ""
    try:
        while not monitor.abortRequested():
            if monitor.changed:
                monitor.changed = False
                settings, share = read_settings()
                runner.apply(settings)
            runner.tick()
            publish(runner, settings, share)
            # Said once on the TV when it can't run; not again for the same reason
            if runner.error and runner.failures >= 3 and runner.error != told:
                told = runner.error
                xbmcgui.Dialog().notification(ADDON.getAddonInfo("name"), runner.error,
                                              xbmcgui.NOTIFICATION_WARNING, 8000)
            if monitor.waitForAbort(1):
                break
    finally:
        runner.stop()
        clear()


if __name__ == "__main__":
    main()
