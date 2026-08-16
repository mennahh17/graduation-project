"""
PlantX — Full ML Pipeline (Phases 1-8)
Run this end-to-end on Kaggle/Colab.

Usage:
    python full_pipeline.py --dataset /path/to/dataset --output_dir ./output
"""

import os
import sys
import json
import argparse
import warnings
import random
import shutil
import time
warnings.filterwarnings("ignore")

# Install required packages if not present
REQUIREMENTS = [
    "numpy", "pandas", "matplotlib", "seaborn", "tqdm",
    "Pillow", "scikit-learn", "tensorflow>=2.15",
]

import numpy as np
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers, Model, callbacks
from tensorflow.keras.applications import MobileNetV2, EfficientNetB0
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter
from sklearn.metrics import classification_report, confusion_matrix, f1_score, roc_auc_score
from sklearn.preprocessing import label_binarize
import matplotlib.pyplot as plt
import seaborn as sns

# ── Constants ──────────────────────────────────────────────────────────────────
IMG_SIZE    = 224
BATCH_SIZE  = 32
EPOCHS_HEAD = 15
EPOCHS_FINE = 30
SEED        = 42
random.seed(SEED); np.random.seed(SEED); tf.random.set_seed(SEED)


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 1: Dataset Analysis
# ════════════════════════════════════════════════════════════════════════════════
def phase1_analyze(dataset_path: Path, output_dir: Path):
    print("\n" + "="*60)
    print("  PHASE 1: Dataset Analysis")
    print("="*60)

    class_dirs = sorted([d for d in dataset_path.iterdir() if d.is_dir()])
    class_names = [d.name for d in class_dirs]
    print(f"  Classes found: {len(class_names)}")

    class_counts = {}
    corrupted = []
    for cls_dir in class_dirs:
        images = list(cls_dir.glob("*.[jJ][pP][gG]")) + list(cls_dir.glob("*.png"))
        valid = []
        for img_path in images:
            try:
                with Image.open(img_path) as img:
                    img.verify()
                valid.append(img_path)
            except Exception:
                corrupted.append(str(img_path))
        class_counts[cls_dir.name] = len(valid)
        print(f"    {cls_dir.name}: {len(valid)} images")

    total = sum(class_counts.values())
    print(f"\n  Total valid images: {total}")
    print(f"  Corrupted images  : {len(corrupted)}")

    # Chart
    fig, ax = plt.subplots(figsize=(max(10, len(class_names)), 5))
    ax.bar(class_counts.keys(), class_counts.values(), color=sns.color_palette("husl", len(class_names)))
    ax.set_xticklabels(class_counts.keys(), rotation=45, ha="right")
    ax.set_title("Class Distribution")
    plt.tight_layout()
    fig.savefig(output_dir / "class_distribution.png", dpi=120)
    plt.close()

    return class_names, class_counts


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 2: Preprocessing & Data Loaders
# ════════════════════════════════════════════════════════════════════════════════
def phase2_make_datasets(dataset_path: Path, output_dir: Path):
    print("\n" + "="*60)
    print("  PHASE 2: Preprocessing & Augmentation")
    print("="*60)

    # Build tf.data pipelines using image_dataset_from_directory
    train_ds = tf.keras.utils.image_dataset_from_directory(
        str(dataset_path),
        validation_split=0.2,
        subset="training",
        seed=SEED,
        image_size=(IMG_SIZE, IMG_SIZE),
        batch_size=BATCH_SIZE,
        label_mode="categorical",
    )
    val_ds = tf.keras.utils.image_dataset_from_directory(
        str(dataset_path),
        validation_split=0.2,
        subset="validation",
        seed=SEED,
        image_size=(IMG_SIZE, IMG_SIZE),
        batch_size=BATCH_SIZE,
        label_mode="categorical",
    )

    class_names = train_ds.class_names
    num_classes = len(class_names)
    print(f"  Classes: {num_classes}")
    print(f"  Train batches: {len(train_ds)}, Val batches: {len(val_ds)}")

    # Save class names
    with open(output_dir / "class_names.json", "w") as f:
        json.dump(class_names, f, indent=2)

    # Augmentation layer
    augment = keras.Sequential([
        layers.RandomFlip("horizontal_and_vertical"),
        layers.RandomRotation(0.2),
        layers.RandomZoom(0.2),
        layers.RandomBrightness(0.2),
        layers.RandomContrast(0.2),
    ], name="augmentation")

    def preprocess_train(image, label):
        image = tf.cast(image, tf.float32) / 255.0
        image = augment(image, training=True)
        return image, label

    def preprocess_val(image, label):
        image = tf.cast(image, tf.float32) / 255.0
        return image, label

    train_ds = train_ds.map(preprocess_train, num_parallel_calls=tf.data.AUTOTUNE).prefetch(tf.data.AUTOTUNE)
    val_ds   = val_ds.map(preprocess_val,   num_parallel_calls=tf.data.AUTOTUNE).prefetch(tf.data.AUTOTUNE)

    return train_ds, val_ds, class_names, num_classes


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 4: Classification Model Training
# ════════════════════════════════════════════════════════════════════════════════
def phase4_train(train_ds, val_ds, num_classes: int, output_dir: Path):
    print("\n" + "="*60)
    print("  PHASE 4: Disease Classification")
    print("="*60)

    def build(base_fn, num_classes):
        inp = layers.Input(shape=(IMG_SIZE, IMG_SIZE, 3))
        base = base_fn(include_top=False, weights="imagenet", input_tensor=inp)
        base.trainable = False
        x = layers.GlobalAveragePooling2D()(base.output)
        x = layers.BatchNormalization()(x)
        x = layers.Dense(512, activation="relu")(x)
        x = layers.Dropout(0.4)(x)
        x = layers.Dense(256, activation="relu")(x)
        x = layers.Dropout(0.3)(x)
        out = layers.Dense(num_classes, activation="softmax")(x)
        return Model(inp, out), base

    models_to_try = [
        ("MobileNetV2",   MobileNetV2),
        ("EfficientNetB0", EfficientNetB0),
    ]

    best_val_acc = 0.0
    best_model   = None
    best_name    = None

    for name, base_fn in models_to_try:
        print(f"\n  Training: {name}")
        model, base = build(base_fn, num_classes)

        # Phase A: Head only
        model.compile(optimizer=keras.optimizers.Adam(1e-3),
                      loss="categorical_crossentropy", metrics=["accuracy"])
        cb = [
            callbacks.EarlyStopping(monitor="val_accuracy", patience=5, restore_best_weights=True),
            callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.5, patience=3),
            callbacks.ModelCheckpoint(str(output_dir / f"{name}_head.keras"),
                                      monitor="val_accuracy", save_best_only=True),
        ]
        model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS_HEAD, callbacks=cb, verbose=1)

        # Phase B: Fine-tune
        base.trainable = True
        model.compile(optimizer=keras.optimizers.Adam(1e-5),
                      loss="categorical_crossentropy", metrics=["accuracy"])
        cb[2] = callbacks.ModelCheckpoint(str(output_dir / f"{name}_fine.keras"),
                                          monitor="val_accuracy", save_best_only=True)
        model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS_FINE, callbacks=cb, verbose=1)

        _, val_acc = model.evaluate(val_ds, verbose=0)
        print(f"  {name} → val_accuracy = {val_acc:.4f}")

        if val_acc > best_val_acc:
            best_val_acc = val_acc
            best_model   = model
            best_name    = name

    print(f"\n  BEST MODEL: {best_name} ({best_val_acc:.4f})")
    best_model.save(str(output_dir / "best_model.keras"))
    return best_model, best_name


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 5: Grad-CAM
# ════════════════════════════════════════════════════════════════════════════════
def gradcam(model, img_array, class_idx):
    # Find last conv layer
    last_conv = None
    for layer in reversed(model.layers):
        if hasattr(layer, "filters"):
            last_conv = layer.name; break
    if last_conv is None:
        return None

    grad_model = Model(inputs=model.inputs,
                       outputs=[model.get_layer(last_conv).output, model.output])
    with tf.GradientTape() as tape:
        conv_out, preds = grad_model(img_array, training=False)
        loss = preds[:, class_idx]

    grads = tape.gradient(loss, conv_out)
    pooled = tf.reduce_mean(grads, axis=(0, 1, 2))
    heatmap = conv_out[0] @ pooled[..., tf.newaxis]
    heatmap = tf.squeeze(heatmap)
    heatmap = tf.nn.relu(heatmap) / (tf.math.reduce_max(heatmap) + 1e-10)
    return heatmap.numpy()


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 8: TFLite Conversion
# ════════════════════════════════════════════════════════════════════════════════
def phase8_tflite(model, output_dir: Path):
    print("\n" + "="*60)
    print("  PHASE 8: TFLite Conversion")
    print("="*60)

    # Dynamic range quantization
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    tflite_path = output_dir / "plant_disease_model.tflite"
    tflite_path.write_bytes(tflite_model)
    size_mb = tflite_path.stat().st_size / 1e6
    print(f"  TFLite model: {tflite_path} ({size_mb:.2f} MB)")

    # Benchmark
    interp = tf.lite.Interpreter(model_path=str(tflite_path))
    interp.allocate_tensors()
    inp = interp.get_input_details()
    dummy = np.random.rand(*inp[0]["shape"]).astype(np.float32)
    t0 = time.perf_counter()
    for _ in range(20):
        interp.set_tensor(inp[0]["index"], dummy)
        interp.invoke()
    latency = (time.perf_counter() - t0) / 20 * 1000
    print(f"  Avg inference: {latency:.1f} ms")

    return str(tflite_path)


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 13: Evaluation
# ════════════════════════════════════════════════════════════════════════════════
def phase13_evaluate(model, val_ds, class_names, output_dir: Path):
    print("\n" + "="*60)
    print("  PHASE 13: Model Evaluation")
    print("="*60)

    all_true, all_pred, all_scores = [], [], []
    for images, labels in val_ds:
        preds = model.predict(images, verbose=0)
        all_true.extend(np.argmax(labels.numpy(), axis=1))
        all_pred.extend(np.argmax(preds, axis=1))
        all_scores.extend(preds)

    # Classification report
    report = classification_report(all_true, all_pred, target_names=class_names, output_dict=True)
    print(classification_report(all_true, all_pred, target_names=class_names))

    with open(output_dir / "classification_report.json", "w") as f:
        json.dump(report, f, indent=2)

    # Confusion matrix
    cm = confusion_matrix(all_true, all_pred)
    fig, ax = plt.subplots(figsize=(max(8, len(class_names)), max(6, len(class_names) - 2)))
    sns.heatmap(cm, annot=True, fmt="d", cmap="Blues",
                xticklabels=class_names, yticklabels=class_names, ax=ax)
    ax.set_title("Confusion Matrix"); ax.set_xlabel("Predicted"); ax.set_ylabel("True")
    plt.tight_layout()
    fig.savefig(output_dir / "confusion_matrix.png", dpi=120)
    plt.close()
    print(f"  Confusion matrix saved.")

    return report


# ════════════════════════════════════════════════════════════════════════════════
# Main
# ════════════════════════════════════════════════════════════════════════════════
def main():
    parser = argparse.ArgumentParser(description="PlantX Full ML Pipeline")
    parser.add_argument("--dataset",    required=True, help="Dataset root directory")
    parser.add_argument("--output_dir", default="plantx_output")
    args = parser.parse_args()

    dataset_path = Path(args.dataset)
    output_dir   = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    # Phase 1
    class_names, class_counts = phase1_analyze(dataset_path, output_dir)

    # Phase 2
    train_ds, val_ds, class_names, num_classes = phase2_make_datasets(dataset_path, output_dir)

    # Phase 4
    best_model, best_name = phase4_train(train_ds, val_ds, num_classes, output_dir)

    # Phase 8
    tflite_path = phase8_tflite(best_model, output_dir)

    # Phase 13
    report = phase13_evaluate(best_model, val_ds, class_names, output_dir)

    print("\n" + "="*60)
    print(f"  ✅ Pipeline complete!")
    print(f"  Best model : {best_name}")
    print(f"  Accuracy   : {report['accuracy']:.4f}")
    print(f"  Macro F1   : {report['macro avg']['f1-score']:.4f}")
    print(f"  TFLite     : {tflite_path}")
    print(f"  Output dir : {output_dir}")
    print("="*60)


if __name__ == "__main__":
    main()
