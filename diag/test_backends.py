"""Probe the ZV-E10M2 via both Media Foundation and DirectShow backends."""
import sys
import time

import cv2

TARGET = "ZV-E10M2"

BACKENDS = [
    ("MSMF (Media Foundation)", cv2.CAP_MSMF),
    ("DSHOW (DirectShow)", cv2.CAP_DSHOW),
]


def find_and_test(backend_name, backend):
    print(f"--- Backend: {backend_name}", flush=True)
    for idx in range(8):
        cap = cv2.VideoCapture(idx, backend)
        if not cap.isOpened():
            cap.release()
            continue
        w = cap.get(cv2.CAP_PROP_FRAME_WIDTH)
        h = cap.get(cv2.CAP_PROP_FRAME_HEIGHT)
        name = ""
        try:
            name = cap.getBackendName()
        except Exception:
            pass
        print(f"  index {idx}: opened ({int(w)}x{int(h)}, backend={name})", flush=True)
        ok, frame = cap.read()
        if ok and frame is not None:
            mean = frame.mean()
            print(f"  index {idx}: FRAME OK shape={frame.shape} mean_pixel={mean:.1f}", flush=True)
            out = f"diag/frame_{backend_name.split()[0].lower()}_{idx}.png"
            cv2.imwrite(out, frame)
            print(f"  saved {out}", flush=True)
        else:
            print(f"  index {idx}: frame read FAILED", flush=True)
        cap.release()
    print(flush=True)


if __name__ == "__main__":
    for bn, b in BACKENDS:
        start = time.time()
        find_and_test(bn, b)
        print(f"  ({bn} scan took {time.time()-start:.1f}s)", flush=True)
