# SPDX-License-Identifier: Apache-2.0
# Copyright (C) 2026-present Eugeniusz-Gienek
"""Runs kmsvnc for Kodi: the right binary for this machine, with the add-on's settings, again when it stops.

Nothing here imports Kodi, so it can be tried out anywhere; service.py brings Kodi in.
"""

import os
import platform
import secrets
import signal
import stat
import string
import subprocess
import time

# What the kernel calls the CPU -> the binary built for it (static, so any userland works)
ARCHES = {
    "x86_64": ["x86_64"],
    "amd64": ["x86_64"],
    "aarch64": ["aarch64", "armv7"],
    "arm64": ["aarch64", "armv7"],
    "armv8l": ["armv7"],
    "armv7l": ["armv7"],
    "armv7": ["armv7"],
}

# VNC passwords: only the first 8 characters count
PASSWORD_LENGTH = 8
PASSWORD_CHARS = string.ascii_letters + string.digits

# It stopped sooner than this after starting: something's wrong, wait longer before trying again
QUICK_EXIT = 10
BACKOFF = [2, 5, 15, 30, 60]


def new_password():
    """A random password, made here on the box"""
    return "".join(secrets.choice(PASSWORD_CHARS) for _ in range(PASSWORD_LENGTH))


def binaries(bin_dir, machine=None):
    """The binaries that could run here, best first (a plain bin/kmsvnc, built for this very system, first)"""
    machine = (machine or platform.machine() or "").lower()
    names = ARCHES.get(machine, [])
    found = []
    plain = os.path.join(bin_dir, "kmsvnc")
    if os.path.isfile(plain):
        found.append(plain)
    for arch in names:
        path = os.path.join(bin_dir, "kmsvnc-" + arch)
        if os.path.isfile(path):
            found.append(path)
    return found


def make_executable(path):
    """Unpacked from a zip, it isn't executable yet"""
    mode = os.stat(path).st_mode
    wanted = mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH
    if mode != wanted:
        os.chmod(path, wanted)


class Settings(object):
    def __init__(self, enabled=True, port=5900, use_password=True, password="", pointer="mouse", fps=30):
        self.enabled = enabled
        self.port = int(port)
        self.use_password = use_password
        self.password = password or ""
        self.pointer = pointer if pointer in ("mouse", "touch") else "mouse"
        self.fps = max(1, min(60, int(fps)))

    def key(self):
        return (self.enabled, self.port, self.use_password, self.password, self.pointer, self.fps)


def command(binary, settings):
    """The command line, and the environment (the password stays out of the process list)"""
    args = [binary, "--port", str(settings.port), "--fps", str(settings.fps), "--pointer", settings.pointer]
    env = dict(os.environ)
    env.pop("KMSVNC_PASSWORD", None)
    if settings.use_password and settings.password:
        env["KMSVNC_PASSWORD"] = settings.password
    return args, env


class Runner(object):
    """Keeps kmsvnc running while wanted: started, watched, started again after a pause if it stops"""

    def __init__(self, bin_dir, log_path, log=None, machine=None, clock=time.monotonic):
        self.bin_dir = bin_dir
        self.log_path = log_path
        self.log = log or (lambda message: None)
        self.machine = machine
        self.clock = clock
        self.process = None
        self.settings = None
        self.started_at = 0.0
        self.next_try = 0.0
        self.failures = 0
        self.binary = None
        self.error = ""

    def running(self):
        return self.process is not None and self.process.poll() is None

    def apply(self, settings):
        """New settings: restarted with them (or stopped, when turned off)"""
        changed = self.settings is None or settings.key() != self.settings.key()
        self.settings = settings
        if changed:
            self.stop()
            self.failures = 0
            self.next_try = 0.0
            self.error = ""

    def tick(self):
        """Called every second or so: starts it when it should run and doesn't"""
        if self.settings is None or not self.settings.enabled:
            self.stop()
            return
        if self.running():
            if self.failures and self.clock() - self.started_at > QUICK_EXIT:
                self.failures = 0
                self.error = ""
            return
        if self.process is not None:
            # It stopped by itself
            code = self.process.poll()
            lasted = self.clock() - self.started_at
            self.process = None
            self.error = self.last_log_line() or "exit code %s" % code
            self.log("kmsvnc stopped (code %s after %.0f s): %s" % (code, lasted, self.error))
            if lasted < QUICK_EXIT:
                self.failures += 1
            wait = BACKOFF[min(self.failures, len(BACKOFF) - 1)]
            self.next_try = self.clock() + wait
        if self.clock() < self.next_try:
            return
        self.start()

    def start(self):
        candidates = binaries(self.bin_dir, self.machine)
        if not candidates:
            self.error = "no kmsvnc for this CPU (%s)" % (self.machine or platform.machine())
            self.log(self.error)
            self.next_try = self.clock() + BACKOFF[-1]
            return
        for binary in candidates:
            try:
                make_executable(binary)
                args, env = command(binary, self.settings)
                log_file = open(self.log_path, "ab")
                try:
                    self.process = subprocess.Popen(args, env=env, stdout=log_file, stderr=subprocess.STDOUT,
                                                    stdin=subprocess.DEVNULL, close_fds=True)
                finally:
                    log_file.close()
                self.binary = binary
                self.started_at = self.clock()
                self.log("kmsvnc started: %s, port %d" % (os.path.basename(binary), self.settings.port))
                return
            except OSError as e:
                # Not runnable here (a 64-bit binary on a 32-bit system, say): the next one
                self.log("can't run %s: %s" % (binary, e))
                self.error = str(e)
        self.failures += 1
        self.next_try = self.clock() + BACKOFF[min(self.failures, len(BACKOFF) - 1)]

    def stop(self, timeout=3.0):
        process = self.process
        self.process = None
        if process is None or process.poll() is not None:
            return
        process.send_signal(signal.SIGTERM)
        end = time.monotonic() + timeout
        while process.poll() is None and time.monotonic() < end:
            time.sleep(0.05)
        if process.poll() is None:
            process.kill()
            process.wait()
        self.log("kmsvnc stopped")

    def last_log_line(self):
        """The last thing kmsvnc said: what went wrong, usually (colour codes left out)"""
        try:
            with open(self.log_path, "rb") as f:
                f.seek(0, os.SEEK_END)
                size = f.tell()
                f.seek(max(0, size - 4096))
                lines = f.read().decode("utf-8", "replace").splitlines()
        except OSError:
            return ""
        for line in reversed(lines):
            line = strip_ansi(line).strip()
            if line:
                return line[-300:]
        return ""


def strip_ansi(text):
    out = []
    i = 0
    while i < len(text):
        if text[i] == "\x1b" and i + 1 < len(text) and text[i + 1] == "[":
            i += 2
            while i < len(text) and not ("@" <= text[i] <= "~"):
                i += 1
            i += 1
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def trim_log(path, keep=256 * 1024):
    """The log is kept short: only its end, at each start"""
    try:
        size = os.path.getsize(path)
    except OSError:
        return
    if size <= keep:
        return
    with open(path, "rb") as f:
        f.seek(size - keep)
        tail = f.read()
    with open(path, "wb") as f:
        f.write(tail)
