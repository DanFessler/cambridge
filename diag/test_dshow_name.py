"""Confirm device order and test DirectShow capture paths for ZV-E10M2."""
import cv2
from pygrabber.dshow_graph import FilterGraph

g = FilterGraph()
devices = g.get_input_devices()
for i, d in enumerate(devices):
    print(f"dshow index {i}: {d}", flush=True)

idx = devices.index("ZV-E10M2")
print(f"\nZV-E10M2 is DirectShow index {idx}", flush=True)

# Test 1: default negotiation (OpenCV inserts decompressor, asks RGB24)
cap = cv2.VideoCapture(idx, cv2.CAP_DSHOW)
ok, frame = cap.read()
print(f"default negotiation: opened={cap.isOpened()} frame={ok}", flush=True)
if ok:
    cv2.imwrite("diag/confirm_sony_dshow.png", frame)
cap.release()

# Test 2: force MJPG fourcc (compressed passthrough request)
cap = cv2.VideoCapture(idx, cv2.CAP_DSHOW)
cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*"MJPG"))
ok, frame = cap.read()
fourcc = int(cap.get(cv2.CAP_PROP_FOURCC))
fc = "".join(chr((fourcc >> (8 * k)) & 0xFF) for k in range(4))
print(f"forced MJPG: opened={cap.isOpened()} frame={ok} fourcc={fc!r}", flush=True)
cap.release()

# Test 3: force NV12 (what OBS picked)
cap = cv2.VideoCapture(idx, cv2.CAP_DSHOW)
cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*"NV12"))
ok, frame = cap.read()
fourcc = int(cap.get(cv2.CAP_PROP_FOURCC))
fc = "".join(chr((fourcc >> (8 * k)) & 0xFF) for k in range(4))
print(f"forced NV12: opened={cap.isOpened()} frame={ok} fourcc={fc!r}", flush=True)
cap.release()
