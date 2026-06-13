"""System-tray controller for the Sony ZV-E10M2 -> OBS Virtual Camera relay.

Lives in the Windows system tray with a Start/Stop menu so the relay is easy to
find and control. The relay runs in a background thread; the tray icon turns
green while running and grey while stopped.

Launch silently (no console window) with:  pythonw relay/tray_app.py
or via the start-tray.vbs launcher in the project root.
"""
import os
import socket
import sys
import threading
from datetime import datetime

from PIL import Image, ImageDraw
import pystray

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import zv_relay  # noqa: E402

APP_NAME = "ZV-E10M2 Webcam Relay"
LOG_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "relay.log")

# Shared state between the tray (main thread) and the relay (worker thread).
_state = {"thread": None, "stop": None, "status": "stopped"}
_lock = threading.Lock()
_icon = None


def _logline(msg):
    stamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    try:
        with open(LOG_PATH, "a", encoding="utf-8") as f:
            f.write(f"{stamp}  {msg}\n")
    except OSError:
        pass


def _set_status(msg):
    with _lock:
        _state["status"] = msg
    _logline(f"[status] {msg}")
    if _icon is not None:
        _icon.title = f"{APP_NAME} - {msg}"
        _icon.icon = _make_icon(running=msg.startswith("running"))
        _icon.update_menu()


def _make_icon(running):
    """A simple camera-dot icon: green when running, grey when stopped."""
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body = (40, 170, 70, 255) if running else (110, 110, 110, 255)
    d.rounded_rectangle([8, 20, 56, 50], radius=6, fill=body)
    d.polygon([(44, 28), (58, 22), (58, 48), (44, 42)], fill=body)  # lens horn
    d.ellipse([20, 28, 36, 44], fill=(245, 245, 245, 255))          # lens
    return img


def is_running():
    with _lock:
        t = _state["thread"]
        return t is not None and t.is_alive()


def _worker(stop_event):
    zv_relay.run_relay(stop_event=stop_event, status=_set_status, log=_logline)
    # If run_relay returns on its own (e.g. camera not found), clear state.
    with _lock:
        _state["thread"] = None
        _state["stop"] = None


def start_relay(icon=None, item=None):
    if is_running():
        return
    stop_event = threading.Event()
    t = threading.Thread(target=_worker, args=(stop_event,), daemon=True)
    with _lock:
        _state["thread"] = t
        _state["stop"] = stop_event
    _logline("[action] start requested")
    t.start()


def stop_relay(icon=None, item=None):
    with _lock:
        stop_event = _state["stop"]
        t = _state["thread"]
    if stop_event is not None:
        _logline("[action] stop requested")
        stop_event.set()
    if t is not None:
        t.join(timeout=5)
    with _lock:
        _state["thread"] = None
        _state["stop"] = None
    _set_status("stopped")


def restart_relay(icon=None, item=None):
    stop_relay()
    start_relay()


def _status_text(item=None):
    with _lock:
        return f"Status: {_state['status']}"


def open_log(icon=None, item=None):
    if not os.path.exists(LOG_PATH):
        _logline("[action] log opened")
    os.startfile(LOG_PATH)  # noqa: S606 - intended on Windows


def quit_app(icon, item=None):
    stop_relay()
    icon.stop()


def _acquire_single_instance():
    """Return a bound socket if we're the only instance, else None.

    Binding a fixed loopback port is an atomic, reboot-safe lock: a second
    launch fails to bind and exits, so the camera is never double-grabbed.
    """
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    try:
        s.bind(("127.0.0.1", 49774))
        s.listen(1)
        return s
    except OSError:
        s.close()
        return None


def main():
    global _icon

    _guard = _acquire_single_instance()
    if _guard is None:
        _logline("[action] another instance is already running; exiting")
        return
    menu = pystray.Menu(
        pystray.MenuItem(_status_text, None, enabled=False),
        pystray.Menu.SEPARATOR,
        pystray.MenuItem("Start relay", start_relay,
                         enabled=lambda i: not is_running()),
        pystray.MenuItem("Stop relay", stop_relay,
                         enabled=lambda i: is_running()),
        pystray.MenuItem("Restart relay", restart_relay),
        pystray.Menu.SEPARATOR,
        pystray.MenuItem("Open log", open_log),
        pystray.MenuItem("Quit", quit_app),
    )
    _icon = pystray.Icon("zv_relay", _make_icon(running=False), APP_NAME, menu)

    # Auto-start the relay when the tray app launches.
    start_relay()
    _icon.run()


if __name__ == "__main__":
    main()
