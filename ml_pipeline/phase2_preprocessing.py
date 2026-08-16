"""
PHASE 2: Data Preprocessing & Augmentation
Preprocesses, augments, balances, and splits the cleaned dataset.
Run: python phase2_preprocessing.py --dataset_path dataset_cleaned --output_dir dataset_processed
"""

import os
import sys
import argparse
import warnings
import random
import shutil
warnings.filterwarnings("ignore")

import numpy as np
import tensorflow as tf
from pathlib import Path
from tqdm import tqdm
from PIL import Image, ImageEnhance, ImageFilter
from sklearn.model_selection import train_test_split

# ── Config ─────────────────────────────────────────────────────────────────────
TARGET_SIZE = (224, 224)
TARGET_PER_CLASS = 1000   # balance to this number per class (adjust as needed)
TRAIN_RATIO = 0.80
VAL_RATIO   = 0.10
TEST_RATIO  = 0.10
SEED = 42
random.seed(SEED)
np.random.seed(SEED)


# ── Preprocessing ──────────────────────────────────────────────────────────────
def preprocess_image(img: Image.Image) -> Image.Image:
    """Resize, normalize brightness/contrast, reduce noise."""
    img = img.convert("RGB")
    img = img.resize(TARGET_SIZE, Image.LANCZOS)

    # Auto-contrast enhancement
    enhancer = ImageEnhance.Contrast(img)
    img = enhancer.enhance(1.2)

    # Brightness normalization (mild)
    enhancer = ImageEnhance.Brightness(img)
    img = enhancer.enhance(1.05)

    # Noise reduction (mild blur)
    img = img.filter(ImageFilter.SMOOTH_MORE)

    return img


# ── Augmentation ──────────────────────────────────────────────────────────────
def augment_image(img: Image.Image) -> Image.Image:
    """Apply random augmentation to a PIL image."""
    augmentations = []

    # Rotation ±30°
    if random.random() > 0.5:
        angle = random.uniform(-30, 30)
        img = img.rotate(angle, expand=False, fillcolor=(0, 0, 0))

    # Horizontal flip
    if random.random() > 0.5:
        img = img.transpose(Image.FLIP_LEFT_RIGHT)

    # Vertical flip
    if random.random() > 0.3:
        img = img.transpose(Image.FLIP_TOP_BOTTOM)

    # Random zoom (crop center)
    if random.random() > 0.5:
        zoom = random.uniform(0.8, 1.0)
        w, h = img.size
        nw, nh = int(w * zoom), int(h * zoom)
        left = (w - nw) // 2
        top  = (h - nh) // 2
        img = img.crop((left, top, left + nw, top + nh))
        img = img.resize((w, h), Image.LANCZOS)

    # Brightness shift
    if random.random() > 0.5:
        factor = random.uniform(0.7, 1.3)
        img = ImageEnhance.Brightness(img).enhance(factor)

    # Contrast shift
    if random.random() > 0.5:
        factor = random.uniform(0.8, 1.4)
        img = ImageEnhance.Contrast(img).enhance(factor)

    # Color jitter (saturation)
    if random.random() > 0.5:
        factor = random.uniform(0.7, 1.3)
        img = ImageEnhance.Color(img).enhance(factor)

    # Gaussian noise
    if random.random() > 0.5:
        arr = np.array(img).astype(np.float32)
        noise = np.random.normal(0, 8, arr.shape)
        arr = np.clip(arr + noise, 0, 255).astype(np.uint8)
        img = Image.fromarray(arr)

    # Gaussian blur
    if random.random() > 0.7:
        img = img.filter(ImageFilter.GaussianBlur(radius=random.uniform(0.5, 1.5)))

    return img


# ── Balancing ──────────────────────────────────────────────────────────────────
def balance_class(src_images: list, target_count: int, dst_dir: Path):
    """Copy/augment images until dst_dir has target_count images."""
    dst_dir.mkdir(parents=True, exist_ok=True)
    existing_count = 0

    # Copy all originals first (preprocessed)
    for i, img_path in enumerate(tqdm(src_images, desc=f"  Preprocess {dst_dir.name}", leave=False)):
        try:
            img = Image.open(img_path)
            img = preprocess_image(img)
            img.save(dst_dir / f"orig_{i:05d}.jpg", quality=95)
            existing_count += 1
        except Exception:
            continue

    # Augment until we reach target_count
    aug_i = 0
    while existing_count < target_count:
        src = random.choice(src_images)
        try:
            img = Image.open(src)
            img = preprocess_image(img)
            img = augment_image(img)
            img.save(dst_dir / f"aug_{aug_i:05d}.jpg", quality=95)
            aug_i += 1
            existing_count += 1
        except Exception:
            continue


# ── Split ──────────────────────────────────────────────────────────────────────
def split_class(src_dir: Path, train_dir: Path, val_dir: Path, test_dir: Path,
                class_name: str):
    images = list(src_dir.glob("*.jpg"))
    random.shuffle(images)

    n = len(images)
    n_test  = max(1, int(n * TEST_RATIO))
    n_val   = max(1, int(n * VAL_RATIO))
    n_train = n - n_val - n_test

    splits = {
        train_dir / class_name: images[:n_train],
        val_dir   / class_name: images[n_train:n_train + n_val],
        test_dir  / class_name: images[n_train + n_val:],
    }

    for dst, files in splits.items():
        dst.mkdir(parents=True, exist_ok=True)
        for f in files:
            shutil.copy2(f, dst / f.name)


# ── TFRecord generation ────────────────────────────────────────────────────────
def images_to_tfrecord(image_dir: Path, output_path: Path, class_names: list):
    """Convert a directory of class sub-dirs to a TFRecord file."""
    def _bytes_feature(value):
        return tf.train.Feature(bytes_list=tf.train.BytesList(value=[value]))

    def _int64_feature(value):
        return tf.train.Feature(int64_list=tf.train.Int64List(value=[value]))

    writer = tf.io.TFRecordWriter(str(output_path))
    total = 0
    for cls_dir in sorted(image_dir.iterdir()):
        if not cls_dir.is_dir():
            continue
        label = class_names.index(cls_dir.name)
        for img_path in cls_dir.glob("*.jpg"):
            raw = img_path.read_bytes()
            feature = {
                "image/encoded": _bytes_feature(raw),
                "image/label":   _int64_feature(label),
                "image/class":   _bytes_feature(cls_dir.name.encode()),
            }
            example = tf.train.Example(features=tf.train.Features(feature=feature))
            writer.write(example.SerializeToString())
            total += 1
    writer.close()
    print(f"[TFRecord] Wrote {total} records → {output_path}")


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Phase 2: Preprocessing & Augmentation")
    parser.add_argument("--dataset_path", required=True)
    parser.add_argument("--output_dir",   default="dataset_processed")
    parser.add_argument("--target_per_class", type=int, default=TARGET_PER_CLASS)
    parser.add_argument("--tfrecord", action="store_true", help="Also generate TFRecord files")
    args = parser.parse_args()

    dataset_path = Path(args.dataset_path)
    output_dir   = Path(args.output_dir)
    balanced_dir = output_dir / "balanced"
    train_dir    = output_dir / "train"
    val_dir      = output_dir / "val"
    test_dir     = output_dir / "test"

    class_dirs = [d for d in sorted(dataset_path.iterdir()) if d.is_dir()]
    class_names = [d.name for d in class_dirs]
    print(f"[Phase 2] {len(class_names)} classes found: {class_names}")

    # Save class names
    (output_dir / "class_names.txt").parent.mkdir(parents=True, exist_ok=True)
    with open(output_dir / "class_names.txt", "w") as f:
        f.write("\n".join(class_names))

    # Step 1: Balance & preprocess each class
    print("\n[Phase 2] Balancing and preprocessing classes...")
    for cls_dir in class_dirs:
        images = [p for p in cls_dir.iterdir() if p.suffix.lower() in {".jpg", ".jpeg", ".png", ".bmp"}]
        print(f"  {cls_dir.name}: {len(images)} → {args.target_per_class}")
        balance_class(images, args.target_per_class, balanced_dir / cls_dir.name)

    # Step 2: Train/Val/Test split
    print("\n[Phase 2] Splitting into train/val/test...")
    for cls_name in class_names:
        split_class(balanced_dir / cls_name, train_dir, val_dir, test_dir, cls_name)
        t = len(list((train_dir / cls_name).glob("*.jpg")))
        v = len(list((val_dir   / cls_name).glob("*.jpg")))
        te= len(list((test_dir  / cls_name).glob("*.jpg")))
        print(f"  {cls_name}: train={t}, val={v}, test={te}")

    # Step 3: Optional TFRecord
    if args.tfrecord:
        print("\n[Phase 2] Generating TFRecord files...")
        for split_name, split_dir in [("train", train_dir), ("val", val_dir), ("test", test_dir)]:
            images_to_tfrecord(split_dir, output_dir / f"{split_name}.tfrecord", class_names)

    print(f"\n[Phase 2] Done! Processed dataset at: {output_dir}")
    print(f"  Train: {train_dir}")
    print(f"  Val  : {val_dir}")
    print(f"  Test : {test_dir}")


if __name__ == "__main__":
    main()
