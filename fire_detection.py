import os
import io
import cv2
import glob
import time
import shutil
import threading
import winsound
from contextlib import asynccontextmanager

import numpy as np
import torch
from ultralytics import YOLO

# ── FastAPI (only imported when needed; keeps the standalone detector unaffected) ─
try:
    from fastapi import FastAPI, UploadFile, File
    from fastapi.responses import JSONResponse
    import uvicorn
    _FASTAPI_AVAILABLE = True
except ImportError:
    _FASTAPI_AVAILABLE = False

# ── PyTorch 2.6+ security fix ────────────────────────────────────────────────
_original_torch_load = torch.load
def _safe_torch_load(*args, **kwargs):
    kwargs.setdefault('weights_only', False)
    return _original_torch_load(*args, **kwargs)
torch.load = _safe_torch_load
# ─────────────────────────────────────────────────────────────────────────────


# ═══════════════════════════════════════════════════════════════════════════════
#  STEP 1 — Dataset Scanner & Negative-Sample Bootstrapper
# ═══════════════════════════════════════════════════════════════════════════════

def scan_and_fix_dataset(dataset_yaml_path: str) -> None:
    """
    Scans the dataset directory for negative (non-fire red-object) samples.
    Creates the folder structure and data.yaml comment block if missing.
    Warns when fewer than 200 negative samples are present.
    """
    print("\n╔══ STEP 1 — Dataset Negative-Sample Audit ══════════════════════╗")

    dataset_dir = os.path.dirname(os.path.abspath(dataset_yaml_path))
    images_neg  = os.path.join(dataset_dir, "images",  "negative")
    labels_neg  = os.path.join(dataset_dir, "labels",  "negative")

    # ── Create folders if absent ──────────────────────────────────────────────
    created = False
    for folder in (images_neg, labels_neg):
        if not os.path.exists(folder):
            os.makedirs(folder, exist_ok=True)
            created = True

    if created:
        print(f"  [+] Created negative sample folders:")
        print(f"        images  → {images_neg}")
        print(f"        labels  → {labels_neg}")
        print()
        print("  ► ACTION REQUIRED — Add red-object images into:  images/negative/")
        print("        Examples: red clothes, walls, toys, vehicles, traffic lights")
        print("  ► For each image, create an EMPTY .txt file in:  labels/negative/")
        print("        (empty label = no bounding box = background / not fire)")
    else:
        print(f"  [✓] Negative sample folders already exist.")

    # ── Annotate / patch data.yaml with class comment ────────────────────────
    _ensure_yaml_has_neg_comment(dataset_yaml_path)

    # ── Count empty label files (proxy for negative samples) ─────────────────
    all_label_txts = glob.glob(os.path.join(dataset_dir, "labels", "**", "*.txt"), recursive=True)
    neg_count = sum(1 for f in all_label_txts if os.path.getsize(f) == 0)

    print(f"\n  [*] Negative (empty-label) images found: {neg_count}")
    if neg_count < 200:
        print(f"  [⚠] WARNING — Only {neg_count}/200 negative samples present.")
        print("       Your model is at high risk of false-positives on red objects.")
        print("       Add more images before the next training run.")
    else:
        print("  [✓] Negative sample count is sufficient (≥ 200).")

    print("╚═══════════════════════════════════════════════════════════════════╝\n")


def _ensure_yaml_has_neg_comment(yaml_path: str) -> None:
    """Injects a class-rule comment block into data.yaml if not already present."""
    header = (
        "# ── Class definitions ─────────────────────────────────────────────\n"
        "# Class 0 = fire  (actual flames ONLY — no red objects)\n"
        "# Negative samples: images with EMPTY label files teach the model\n"
        "#   what is NOT fire (red clothes, walls, toys, lights, vehicles).\n"
        "# ────────────────────────────────────────────────────────────────────\n"
    )
    with open(yaml_path, "r") as f:
        content = f.read()
    if "Class 0 = fire" not in content:
        with open(yaml_path, "w") as f:
            f.write(header + content)
        print("  [+] Patched data.yaml with class-rule comments.")


# ═══════════════════════════════════════════════════════════════════════════════
#  STEP 2 — Model Setup / Hard-Negative-Mining Retrain
# ═══════════════════════════════════════════════════════════════════════════════

V3_MODEL_PATH = os.path.abspath(
    os.path.join("runs", "detect", "fire_model_v3_no_red", "weights", "best.pt")
)
FALLBACK_MODEL = os.path.abspath("best.pt")


def load_or_train_model() -> YOLO:
    """
    Priority order:
      1. Existing V3 model  (fire_model_v3_no_red/weights/best.pt)
      2. Fallback best.pt in the project root
      3. Full retrain from yolov8n.pt using discovered dataset
    """
    print("\n╔══ STEP 2 — Model Loading / Training ═══════════════════════════╗")

    if os.path.exists(V3_MODEL_PATH):
        print(f"  [✓] Loaded V3 model: {V3_MODEL_PATH}")
        print("╚═══════════════════════════════════════════════════════════════════╝\n")
        return YOLO(V3_MODEL_PATH)

    if os.path.exists(FALLBACK_MODEL):
        print(f"  [✓] V3 not found — loaded fallback: {FALLBACK_MODEL}")
        print("╚═══════════════════════════════════════════════════════════════════╝\n")
        return YOLO(FALLBACK_MODEL)

    # ── Discover dataset ──────────────────────────────────────────────────────
    print("  [*] No model file found — scanning for dataset to retrain ...")
    dataset_yaml = _discover_dataset_yaml()

    if dataset_yaml is None:
        raise FileNotFoundError(
            "No best.pt and no dataset YAML found.\n"
            "Place best.pt in the project root OR provide a data.yaml / dataset.yaml."
        )

    scan_and_fix_dataset(dataset_yaml)

    print(f"  [*] Starting hard-negative-mining retrain from: {dataset_yaml}")
    base = YOLO("yolov8n.pt")
    base.train(
        data        = dataset_yaml,
        epochs      = 80,
        imgsz       = 640,
        batch       = 8,
        patience    = 15,
        mosaic      = 1.0,
        mixup       = 0.3,
        copy_paste  = 0.1,
        hsv_h       = 0.01,   # tight hue variation — prevents over-generalising orange hues
        hsv_s       = 0.9,
        hsv_v       = 0.5,
        degrees     = 15,
        translate   = 0.1,
        scale       = 0.5,
        flipud      = 0.3,
        fliplr      = 0.5,
        conf        = 0.65,
        iou         = 0.45,
        name        = "fire_model_v3_no_red",
    )

    if not os.path.exists(V3_MODEL_PATH):
        raise FileNotFoundError("Training finished but best.pt was not created at expected path.")

    print(f"  [✓] Training complete — loading: {V3_MODEL_PATH}")
    print("╚═══════════════════════════════════════════════════════════════════╝\n")
    return YOLO(V3_MODEL_PATH)


def _discover_dataset_yaml() -> str | None:
    for yf in glob.glob("**/*.yaml", recursive=True):
        lower = yf.lower()
        if ("data" in lower or "dataset" in lower) \
                and "ultralytics" not in lower \
                and "venv" not in lower:
            return os.path.abspath(yf)

    # Fallback: try to auto-build from train/ val/ folders
    for root, dirs, _ in os.walk("."):
        if "train" in dirs and "val" in dirs:
            train_abs = os.path.abspath(os.path.join(root, "train"))
            val_abs   = os.path.abspath(os.path.join(root, "val"))
            auto_yaml = os.path.abspath("auto_data.yaml")
            with open(auto_yaml, "w") as f:
                f.write(f"path: {os.path.dirname(train_abs)}\n")
                f.write(f"train: {train_abs}\n")
                f.write(f"val:   {val_abs}\n")
                f.write("nc: 1\nnames: ['fire']\n")
            print(f"  [+] Auto-created dataset config: {auto_yaml}")
            return auto_yaml

    return None


# ═══════════════════════════════════════════════════════════════════════════════
#  STEP 3 — Fire Region Validator
#  Three checks that block red objects but never block real fire
# ═══════════════════════════════════════════════════════════════════════════════

class FireValidator:
    """
    Validates a single detected bounding-box region.
    Returns (score: int, debug: dict, mean_brightness: float).
    Max score without flicker bonus = 5.
    """

    # ── HSV zone definitions ─────────────────────────────────────────────────
    # Zone A — deep orange core  (H 0-20, S>150, V>120)
    _ZA_LO = np.array([  0, 150, 120], np.uint8)
    _ZA_HI = np.array([ 20, 255, 255], np.uint8)
    # Zone B — yellow flame tips (H 15-35, S>100, V>180)
    _ZB_LO = np.array([ 15, 100, 180], np.uint8)
    _ZB_HI = np.array([ 35, 255, 255], np.uint8)
    # Zone C — white-hot centre  (H any,  S<80,  V>220)
    _ZC_LO = np.array([  0,   0, 220], np.uint8)
    _ZC_HI = np.array([180,  80, 255], np.uint8)

    LAPLACIAN_HARD_REJECT = 350   # variance above this = sharp edges = not fire

    def __init__(self, rejection_log: list):
        self._log = rejection_log   # shared list managed by the detector

    # ── public interface ─────────────────────────────────────────────────────

    def validate(self, frame: np.ndarray, x1, y1, x2, y2):
        roi = frame[y1:y2, x1:x2]
        if roi.size == 0:
            return 0, {}, 0.0

        hsv  = cv2.cvtColor(roi, cv2.COLOR_BGR2HSV)
        gray = cv2.cvtColor(roi, cv2.COLOR_BGR2GRAY)

        score  = 0
        debug  = {}

        # ── Check A+B+C zones ─────────────────────────────────────────────
        score, debug = self._zone_check(hsv, roi, score, debug)
        if score == 0 and debug.get('_hard_reject'):
            return 0, debug, 0.0        # Zone A only → hard reject as red object

        # ── Edge softness check ───────────────────────────────────────────
        lap_var = cv2.Laplacian(gray, cv2.CV_64F).var()
        debug['Edge Var'] = int(lap_var)
        if lap_var > self.LAPLACIAN_HARD_REJECT:
            self._add_rejection(f"sharp edge — Laplacian {int(lap_var)} > {self.LAPLACIAN_HARD_REJECT}")
            return 0, debug, 0.0
        score += 1

        # ── Brightness check ──────────────────────────────────────────────
        mean_b = float(np.mean(gray))
        debug['Brightness'] = int(mean_b)
        if mean_b >= 80:
            score += 1

        # ── Solidity (shape irregularity) ─────────────────────────────────
        mask_fire = cv2.bitwise_or(
            cv2.inRange(hsv, self._ZA_LO, self._ZA_HI),
            cv2.inRange(hsv, self._ZB_LO, self._ZB_HI),
        )
        contours, _ = cv2.findContours(mask_fire, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        solidity = 0.0
        if contours:
            cnt       = max(contours, key=cv2.contourArea)
            hull_area = cv2.contourArea(cv2.convexHull(cnt))
            if hull_area > 0:
                solidity = cv2.contourArea(cnt) / hull_area
        debug['Solidity'] = round(solidity, 2)
        if 0.25 <= solidity <= 0.90:
            score += 1

        return score, debug, mean_b

    # ── private helpers ──────────────────────────────────────────────────────

    def _zone_check(self, hsv, roi, score, debug):
        """
        Multi-zone colour check — Step 3 requirement.
        Red objects: Zone A only (H 0-15 red, no yellow tips).
        Real fire:   Zone A + Zone B  OR  Zone C (white-hot).
        """
        total = roi.shape[0] * roi.shape[1]
        if total == 0:
            return score, debug

        px_a = cv2.countNonZero(cv2.inRange(hsv, self._ZA_LO, self._ZA_HI))
        px_b = cv2.countNonZero(cv2.inRange(hsv, self._ZB_LO, self._ZB_HI))
        px_c = cv2.countNonZero(cv2.inRange(hsv, self._ZC_LO, self._ZC_HI))

        fire_ratio = (px_a + px_b) / float(total)
        debug['HSV%']   = int(fire_ratio * 100)
        debug['px_b']   = px_b
        debug['px_c']   = px_c

        # ── Hard reject: Zone A present but No Zone B and No Zone C ──────
        # This is the signature of red clothing / paint (saturated red, no yellow/white)
        if px_a > 0 and px_b == 0 and px_c == 0:
            self._add_rejection("red object — Zone A only, no yellow tips (Zone B) or white core (Zone C)")
            debug['_hard_reject'] = True
            return 0, debug

        # ── Score: base points ────────────────────────────────────────────
        if fire_ratio >= 0.08:
            score += 1
            if px_b > 0:   score += 1   # yellow tips confirm fire
            if px_c > 0:   score += 1   # white centre = very hot

        return score, debug

    def _add_rejection(self, reason: str):
        now = time.time()
        self._log[:] = [r for r in self._log if now < r['expire']]
        self._log.append({'msg': f"REJECTED: {reason}", 'expire': now + 2.0})
        if len(self._log) > 3:
            self._log.pop(0)


# ═══════════════════════════════════════════════════════════════════════════════
#  STEP 4 — Severity / Score System
# ═══════════════════════════════════════════════════════════════════════════════

def get_severity(score: int):
    """
    Returns (label, bgr_color, triggers_alarm).
    Score 2 and below → None (completely ignored).
    """
    if score >= 5: return "CRITICAL FIRE",  (0,   0, 220), True
    if score >= 4: return "HIGH FIRE",      (0, 100, 255), True
    if score >= 3: return "LOW FIRE",  (0, 200, 255), False
    return None, None, False   # score <= 2 → silently ignored


# ═══════════════════════════════════════════════════════════════════════════════
#  Helper — IoU
# ═══════════════════════════════════════════════════════════════════════════════

def box_iou(a, b) -> float:
    ax1, ay1, ax2, ay2 = a
    bx1, by1, bx2, by2 = b
    ix1, iy1 = max(ax1, bx1), max(ay1, by1)
    ix2, iy2 = min(ax2, bx2), min(ay2, by2)
    inter = max(0, ix2 - ix1) * max(0, iy2 - iy1)
    if inter == 0:
        return 0.0
    return inter / float(
        (ax2-ax1)*(ay2-ay1) + (bx2-bx1)*(by2-by1) - inter
    )


# ═══════════════════════════════════════════════════════════════════════════════
#  Main Detector Class
# ═══════════════════════════════════════════════════════════════════════════════

class AdvancedFireDetector:

    DISPLAY_HOLD   = 3      # seconds to hold banner after last detection
    YOLO_CONF      = 0.40   # YOLO confidence gate — downstream filters handle FPs
    YOLO_IOU       = 0.40
    FLICKER_FRAMES = 5      # frames of brightness history before flicker check
    FLICKER_REJECT = 3.0    # std below this → static object → reject
    FLICKER_BONUS  = 8.0    # std above this → definite fire → +1 score bonus
    STATIC_DIST    = 5      # pixels — centre movement below this = "not moving"
    STATIC_LIMIT   = 25     # frames stationary before track is silently ignored
    CONFIRM_FRAMES = 2      # consecutive passing frames to show a bounding box
    IOU_MATCH      = 0.30   # minimum IoU to associate detection with existing track

    def __init__(self):
        self.rejection_log   = []           # Step 5 — shared log
        self.tracked_objects = []
        self.validator       = FireValidator(self.rejection_log)
        self.model           = load_or_train_model()

        # Persistent banner state
        self.last_det_time = 0.0
        self.last_score    = 0
        self.last_conf     = 0.0
        self.frozen_debug  = {}
        self.det_history   = []             # list of "{ts} — {label} — {score}/5"

    # ── Core loop ────────────────────────────────────────────────────────────

    def run(self):
        cap = cv2.VideoCapture(0, cv2.CAP_DSHOW)
        if not cap.isOpened():
            cap = cv2.VideoCapture(0)
        cap.set(cv2.CAP_PROP_FRAME_WIDTH,  1280)
        cap.set(cv2.CAP_PROP_FRAME_HEIGHT,  720)

        print("🔴 Fire detection live — press Q to quit.\n")

        while True:
            ret, frame = cap.read()
            if not ret:
                print("[!] Camera read failed — exiting.")
                break

            # ── YOLO inference ────────────────────────────────────────────
            results = self.model.predict(
                frame,
                conf    = self.YOLO_CONF,
                iou     = self.YOLO_IOU,
                verbose = False,
            )

            raw_detections = []
            if results and results[0].boxes is not None:
                for box in results[0].boxes:
                    x1, y1, x2, y2 = map(int, box.xyxy[0].cpu().numpy())
                    conf            = float(box.conf[0].cpu().numpy())
                    score, dbg, mb  = self.validator.validate(frame, x1, y1, x2, y2)
                    if score > 0:
                        raw_detections.append(dict(
                            bbox=(x1, y1, x2, y2), conf=conf,
                            score=score, debug=dbg, mean_b=mb,
                        ))

            # ── Tracking + flicker check ──────────────────────────────────
            self._update_tracks(raw_detections)

            # ── Determine best confirmed detection ────────────────────────
            now = time.time()
            best_score, best_conf, best_debug = 0, 0.0, {}

            for trk in self.tracked_objects:
                if trk['ignored']: continue
                s = trk['score']
                if s >= 3 and trk['confirmed'] >= self.CONFIRM_FRAMES:
                    if s > best_score:
                        best_score  = s
                        best_conf   = trk['conf']
                        best_debug  = trk['debug']

            label, color, alarm = get_severity(best_score)
            if label is not None:
                stale = (now - self.last_det_time) > self.DISPLAY_HOLD
                if best_score > self.last_score or stale:
                    self.last_score   = best_score
                    self.last_conf    = best_conf
                    self.frozen_debug = best_debug
                    ts = time.strftime("%H:%M:%S")
                    self.det_history.append(f"{ts} — {label} — {best_score}/5")
                    if len(self.det_history) > 4:
                        self.det_history.pop(0)
                    if alarm:
                        self._beep(best_score)
                self.last_det_time = now

            # ── Draw UI ───────────────────────────────────────────────────
            self._draw_banner(frame, now)
            self._draw_boxes(frame)
            self._draw_rejection_log(frame)   # Step 5
            self._draw_history(frame)

            cv2.imshow("Advanced Fire Pipeline  [Q = quit]", frame)
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break

        cap.release()
        cv2.destroyAllWindows()
        print("[*] Detection stopped.")

    # ── Tracking ─────────────────────────────────────────────────────────────

    def _update_tracks(self, detections: list):
        new_tracks   = []
        matched_dets = set()

        for trk in self.tracked_objects:
            best_iou, best_i = 0.0, -1
            for i, dt in enumerate(detections):
                if i in matched_dets: continue
                iou = box_iou(trk['bbox'], dt['bbox'])
                if iou > best_iou:
                    best_iou, best_i = iou, i

            if best_iou < self.IOU_MATCH:
                continue    # track lost — drop it

            dt = detections[best_i]
            matched_dets.add(best_i)

            # ── brightness history & flicker check (Step 3) ───────────────
            hist = trk['brightness_history']
            hist.append(dt['mean_b'])
            if len(hist) > 8:
                hist.pop(0)

            final_score = dt['score']
            if len(hist) >= self.FLICKER_FRAMES:
                b_std = float(np.std(hist))
                dt['debug']['Flicker'] = round(b_std, 1)
                if b_std < self.FLICKER_REJECT:
                    self.rejection_log.append({
                        'msg':    f"REJECTED: static object — flicker std = {b_std:.1f}",
                        'expire': time.time() + 2.0,
                    })
                    if len(self.rejection_log) > 3:
                        self.rejection_log.pop(0)
                    final_score = 0
                elif b_std > self.FLICKER_BONUS:
                    final_score = min(5, final_score + 1)   # bonus for heavy flicker
            else:
                dt['debug']['Flicker'] = 0.0

            # ── static-position suppression ───────────────────────────────
            cx_old = (trk['bbox'][0] + trk['bbox'][2]) / 2
            cy_old = (trk['bbox'][1] + trk['bbox'][3]) / 2
            cx_new = (dt['bbox'][0]  + dt['bbox'][2])  / 2
            cy_new = (dt['bbox'][1]  + dt['bbox'][3])  / 2
            moved  = np.hypot(cx_new - cx_old, cy_new - cy_old)

            static = trk['static_frames'] + 1 if moved < self.STATIC_DIST else 0
            ignored = trk['ignored'] or (static > self.STATIC_LIMIT)

            confirmed = (
                trk['confirmed'] + 1
                if (final_score >= 3 and dt['conf'] >= 0.45)
                else max(0, trk['confirmed'] - 1)
            )

            new_tracks.append(dict(
                bbox             = dt['bbox'],
                conf             = dt['conf'],
                score            = final_score,
                debug            = dt['debug'],
                static_frames    = static,
                ignored          = ignored,
                confirmed        = confirmed,
                brightness_history = hist,
            ))

        # ── New unmatched detections ───────────────────────────────────────
        for i, dt in enumerate(detections):
            if i not in matched_dets:
                new_tracks.append(dict(
                    bbox             = dt['bbox'],
                    conf             = dt['conf'],
                    score            = dt['score'],
                    debug            = dt['debug'],
                    static_frames    = 0,
                    ignored          = False,
                    confirmed        = 1 if (dt['score'] >= 3 and dt['conf'] >= 0.45) else 0,
                    brightness_history = [dt['mean_b']],
                ))

        self.tracked_objects = new_tracks

    # ── Drawing helpers ───────────────────────────────────────────────────────

    def _draw_banner(self, frame, now: float):
        elapsed = now - self.last_det_time
        W = frame.shape[1]

        if elapsed < self.DISPLAY_HOLD and self.last_score >= 3:
            label, color, alarm = get_severity(self.last_score)
            cv2.rectangle(frame, (0, 0), (W, 70), color, -1)

            txt = f"{label}  |  Score {self.last_score}/5  |  Conf {self.last_conf:.0%}"
            if not alarm:
                txt += "  (NO ALARM)"
            cv2.putText(frame, txt, (18, 48),
                        cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 255, 255), 3)

            # Countdown bar
            bar_w = int(W * (1 - elapsed / self.DISPLAY_HOLD))
            cv2.rectangle(frame, (0, 70), (bar_w, 82), color, -1)
            cv2.rectangle(frame, (0, 70), (W,     82), (70, 70, 70), 1)

            # Debug panel (top-right)
            dbg = self.frozen_debug
            lines = [
                f"HSV%:      {dbg.get('HSV%',    0)}%",
                f"Flicker:   {dbg.get('Flicker', 0)}",
                f"Edge Var:  {dbg.get('Edge Var',0)}",
                f"Solidity:  {dbg.get('Solidity',0)}",
                f"Bright:    {dbg.get('Brightness',0)}",
            ]
            for k, ln in enumerate(lines):
                cv2.putText(frame, ln, (W - 275, 108 + k * 24),
                            cv2.FONT_HERSHEY_SIMPLEX, 0.52, (255, 255, 0), 2)
        else:
            if elapsed >= self.DISPLAY_HOLD:
                self.last_score = 0
            cv2.rectangle(frame, (0, 0), (W, 70), (0, 170, 0), -1)
            cv2.putText(frame, "ALL CLEAR — No Fire Detected", (18, 48),
                        cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 255, 255), 3)

    def _draw_boxes(self, frame):
        for trk in self.tracked_objects:
            if trk['ignored']: continue
            s = trk['score']
            if s >= 3 and trk['confirmed'] >= self.CONFIRM_FRAMES:
                label, color, _ = get_severity(s)
                x1, y1, x2, y2  = trk['bbox']
                cv2.rectangle(frame, (x1, y1), (x2, y2), color, 3)
                cv2.putText(frame,
                            f"{label}  {trk['conf']:.0%}",
                            (x1, max(y1 - 10, 85)),
                            cv2.FONT_HERSHEY_SIMPLEX, 0.55, color, 2)

    def _draw_rejection_log(self, frame):
        """STEP 5 — show last 3 rejections for 2 seconds each (bottom-right)."""
        now = time.time()
        self.rejection_log[:] = [r for r in self.rejection_log if now < r['expire']]
        W  = frame.shape[1]
        ry = frame.shape[0] - 20
        for r in reversed(self.rejection_log):
            cv2.putText(frame, r['msg'], (W - 500, ry),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.46, (90, 90, 255), 1)
            ry -= 22

    def _draw_history(self, frame):
        H = frame.shape[0]
        cv2.rectangle(frame, (0, H - 120), (490, H), (18, 18, 18), -1)
        cv2.putText(frame, "Detection Log", (10, H - 104),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.48, (170, 170, 170), 1)
        y = H - 18
        for entry in reversed(self.det_history):
            cv2.putText(frame, entry, (10, y),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.42, (210, 210, 210), 1)
            y -= 20

    # ── Sound alerts ─────────────────────────────────────────────────────────

    @staticmethod
    def _beep(score: int):
        if score >= 5:
            threading.Thread(target=winsound.Beep, args=(1000, 500), daemon=True).start()
        elif score >= 4:
            threading.Thread(target=winsound.Beep, args=(700, 300), daemon=True).start()


# ═══════════════════════════════════════════════════════════════════════════════
#  FastAPI  — /detect endpoint
#  Loaded ONCE at startup; returns {"label": "high_fire"} (or other labels).
# ═══════════════════════════════════════════════════════════════════════════════

# ── Module-level singletons (populated at FastAPI startup) ───────────────────
_api_model: YOLO | None = None
_api_validator: "FireValidator | None" = None


if _FASTAPI_AVAILABLE:

    @asynccontextmanager
    async def _lifespan(app: FastAPI):
        """Load the YOLO model ONCE when the server starts."""
        global _api_model, _api_validator
        print("[startup] Loading fire-detection model …")
        _api_model     = load_or_train_model()      # uses existing priority logic
        _api_validator = FireValidator(rejection_log=[])
        print("[startup] Model ready. Listening on 0.0.0.0:8000")
        yield
        print("[shutdown] Fire-detection API stopped.")

    app = FastAPI(title="Fire Detection API", lifespan=_lifespan)

    @app.post("/detect")
    async def detect(file: UploadFile = File(...)):
        """
        POST /detect
        Body : multipart/form-data  — field name "file" (JPEG / PNG image)
        Returns: {"label": "high_fire"|"medium_fire"|"low_fire"|"no_fire"}
        """
        if _api_model is None or _api_validator is None:
            return JSONResponse(status_code=503, content={"error": "Model not loaded yet"})

        # ── Decode uploaded image ─────────────────────────────────────────────
        raw = await file.read()
        arr = np.frombuffer(raw, np.uint8)
        frame = cv2.imdecode(arr, cv2.IMREAD_COLOR)
        if frame is None:
            return JSONResponse(status_code=400, content={"error": "Invalid image"})

        # ── YOLO inference ────────────────────────────────────────────────────
        results = _api_model.predict(
            frame,
            conf    = 0.40,
            iou     = 0.40,
            verbose = False,
        )

        max_score = 0
        max_conf  = 0.0

        if results and results[0].boxes is not None:
            for box in results[0].boxes:
                x1, y1, x2, y2 = map(int, box.xyxy[0].cpu().numpy())
                conf            = float(box.conf[0].cpu().numpy())

                # ── FireValidator (HSV zone + edge + brightness + solidity) ──
                score, _dbg, _mb = _api_validator.validate(frame, x1, y1, x2, y2)

                # Stateless single-frame: grant +1 to compensate for missing
                # temporal flicker check (which would normally add this point).
                score += 1

                if score > max_score:
                    max_score = score
                    max_conf  = conf

        # ── Map score → label ─────────────────────────────────────────────────
        if max_score >= 5:
            label = "high_fire"
        elif max_score == 4:
            label = "medium_fire"
        elif max_score == 3:
            label = "low_fire"
        else:
            label = "no_fire"

        return JSONResponse(content={"label": label})


# ═══════════════════════════════════════════════════════════════════════════════
if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1 and sys.argv[1] == "--server":
        if not _FASTAPI_AVAILABLE:
            print("[ERROR] fastapi / uvicorn are not installed.")
            print("        Run:  pip install fastapi uvicorn python-multipart")
        else:
            uvicorn.run(
                "fire_detection:app",
                host   = "0.0.0.0",
                port   = 8000,
                reload = False,
            )
    else:
        AdvancedFireDetector().run()