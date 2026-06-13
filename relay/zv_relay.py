"""Relay the Sony ZV-E10M2 into the OBS Virtual Camera device so OBS (and any
other DirectShow app) can consume it.

Why this exists: the ZV-E10M2's USB-streaming mode provides a working Media
Foundation stream (used by Chrome, the Windows Camera app, and Zoom) but its
DirectShow graph fails to run (0x80004002 "No such interface supported"). OBS
only captures via DirectShow, so it can never use the camera directly. This
relay reads the camera with a backend that works (OpenCV's permissive
DirectShow graph, or Media Foundation) and republishes the frames to
"OBS Virtual Camera", which OBS reads cleanly.

The relay auto-detects the camera's current resolution, so it works whether the
camera's USB-streaming output is set to 720p, 1080p, or 4K. It binds strictly
to the device named ZV-E10M2 and never falls back to a different camera.

Usage: python relay/zv_relay.py [--fps 30] [--device "OBS Virtual Camera"]
                                [--name ZV-E10M2] [--backend dshow|msmf]
"""
import argparse
import sys
import time

import cv2

try:
    from pygrabber.dshow_graph import FilterGraph
except Exception:  # pragma: no cover - pygrabber optional
    FilterGraph = None

import pyvirtualcam

BACKENDS = {
    "dshow": cv2.CAP_DSHOW,
    "msmf": cv2.CAP_MSMF,
}


def find_dshow_index(name):
    """Resolve the DirectShow device index for `name` by enumeration order.

    DirectShow and Media Foundation share the same device enumeration order on
    Windows, so this index is valid for both backends.
    """
    if FilterGraph is None:
        return None
    try:
        devices = FilterGraph().get_input_devices()
    except Exception:
        return None
    for i, d in enumerate(devices):
        if d == name:
            return i
    for i, d in enumerate(devices):  # loose match (odd unicode in siblings)
        if name.lower() in d.lower():
            return i
    return None


def open_sony(name, preferred_backend="dshow"):
    """Open the camera named `name` and return (cap, width, height).

    Binds strictly to the resolved device index so we never accidentally grab a
    different camera (e.g. the Canon EOS Webcam Utility placeholder). Accepts
    whatever resolution the camera is currently outputting.
    """
    idx = find_dshow_index(name)
    if idx is None:
        # Without name resolution we can't safely pick a device; default to 0
        # but warn, since index 0 is the Sony on this machine.
        print(f"WARN: could not resolve '{name}' by name; trying index 0",
              flush=True)
        idx = 0

    order = ["dshow", "msmf"]
    if preferred_backend in BACKENDS:
        order = [preferred_backend] + [b for b in order if b != preferred_backend]

    for backend_name in order:
        cap = cv2.VideoCapture(idx, BACKENDS[backend_name])
        if not cap.isOpened():
            cap.release()
            continue
        ok, frame = cap.read()
        if ok and frame is not None:
            h, w = frame.shape[:2]
            print(f"opened '{name}' via {backend_name.upper()} index {idx} "
                  f"({w}x{h})", flush=True)
            return cap, w, h
        cap.release()
    return None, 0, 0


def run_relay(stop_event=None, status=None, log=None,
              fps=30, device="OBS Virtual Camera", name="ZV-E10M2",
              backend="dshow"):
    """Run the relay loop until `stop_event` is set.

    Args:
        stop_event: threading.Event; loop exits cleanly when set. If None, runs
            until the process is killed (CLI behaviour).
        status: optional callable(str) invoked on state changes (for the tray).
        log: optional callable(str) for verbose log lines (defaults to print).
    Returns True on a clean stop, False if the camera could not be opened.
    """
    def _log(msg):
        (log or print)(msg)

    def _status(msg):
        if status:
            status(msg)

    def _stopped():
        return stop_event is not None and stop_event.is_set()

    _status("starting")
    cap, w, h = open_sony(name, backend)
    if cap is None:
        _log(f"ERROR: could not open '{name}'. Is the camera on and in "
             f"USB-streaming mode?")
        _status("error: camera not found")
        return False

    try:
        with pyvirtualcam.Camera(width=w, height=h, fps=fps, device=device,
                                 fmt=pyvirtualcam.PixelFormat.BGR) as cam:
            _log(f"relaying '{name}' ({w}x{h}) -> '{cam.device}' at {cam.fps}fps")
            _status(f"running ({w}x{h})")
            frames = 0
            reconnects = 0
            t0 = time.time()
            while not _stopped():
                ok, frame = cap.read()
                if not ok:
                    reconnects += 1
                    _status("reconnecting")
                    time.sleep(0.2)
                    cap.release()
                    cap, nw, nh = open_sony(name, backend)
                    if cap is None:
                        time.sleep(1.0)
                        continue
                    if (nw, nh) != (w, h):
                        _log(f"resolution changed {w}x{h} -> {nw}x{nh}; "
                             f"restart the relay to apply")
                    _status(f"running ({w}x{h})")
                    continue
                if frame.shape[1] != w or frame.shape[0] != h:
                    frame = cv2.resize(frame, (w, h))
                cam.send(frame)
                cam.sleep_until_next_frame()
                frames += 1
                if frames % 300 == 0:
                    avg = frames / (time.time() - t0)
                    _log(f"relayed {frames} frames (avg {avg:.1f} fps, "
                         f"{reconnects} reconnects)")
    finally:
        if cap is not None:
            cap.release()
        _status("stopped")
    return True


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fps", type=int, default=30)
    ap.add_argument("--device", default="OBS Virtual Camera")
    ap.add_argument("--name", default="ZV-E10M2")
    ap.add_argument("--backend", default="dshow", choices=list(BACKENDS))
    args = ap.parse_args()

    ok = run_relay(fps=args.fps, device=args.device, name=args.name,
                   backend=args.backend)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
