# ╔══════════════════════════════════════════════════════════════════╗
# ║        PlantX — Kaggle Notebook (Copy All Cells Below)         ║
# ║   Change DATASET_PATH to your uploaded dataset input path      ║
# ╚══════════════════════════════════════════════════════════════════╝

# ─── CELL 1: Install & Imports ───────────────────────────────────────────────
import os, json, time, random, shutil, warnings
warnings.filterwarnings("ignore")

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter
from tqdm import tqdm
from sklearn.metrics import classification_report, confusion_matrix
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers, Model, callbacks
from tensorflow.keras.applications import MobileNetV2, EfficientNetB0, EfficientNetB3, ResNet50

print(f"TensorFlow: {tf.__version__}")
print(f"GPU available: {len(tf.config.list_physical_devices('GPU')) > 0}")
SEED = 42
random.seed(SEED); np.random.seed(SEED); tf.random.set_seed(SEED)

# ─── CELL 2: Config ───────────────────────────────────────────────────────────
# ⚠️  غيّر المسار ده للداتا بتاعتك على Kaggle
DATASET_PATH = "/kaggle/input/YOUR_DATASET_NAME"   # <-- غيّر هنا

OUTPUT_DIR   = Path("/kaggle/working/plantx_output")
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

IMG_SIZE     = 224
BATCH_SIZE   = 32
EPOCHS_HEAD  = 10
EPOCHS_FINE  = 20

print(f"Dataset: {DATASET_PATH}")
print(f"Output : {OUTPUT_DIR}")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 1: Dataset Analysis
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 3: Analyze Dataset ─────────────────────────────────────────────────
dataset_path = Path(DATASET_PATH)
class_dirs   = sorted([d for d in dataset_path.iterdir() if d.is_dir()])
class_names  = [d.name for d in class_dirs]
print(f"\n{'='*60}")
print(f"  PHASE 1 — Dataset Analysis")
print(f"{'='*60}")
print(f"  Classes found: {len(class_names)}\n")

class_counts = {}
corrupted    = []
for cls_dir in class_dirs:
    imgs = list(cls_dir.glob("*.[jJ][pP][gG]")) + list(cls_dir.glob("*.png")) + list(cls_dir.glob("*.jpeg"))
    valid = []
    for p in imgs:
        try:
            with Image.open(p) as img:
                img.verify()
            valid.append(p)
        except Exception:
            corrupted.append(str(p))
    class_counts[cls_dir.name] = len(valid)
    print(f"  {cls_dir.name:40s} : {len(valid):5d} images")

total = sum(class_counts.values())
print(f"\n  Total valid  : {total}")
print(f"  Corrupted    : {len(corrupted)}")

mean_count      = np.mean(list(class_counts.values()))
imbalance_ratio = max(class_counts.values()) / max(min(class_counts.values()), 1)
print(f"  Mean/class   : {mean_count:.0f}")
print(f"  Imbalance    : {imbalance_ratio:.2f}x")

# Save class names JSON
with open(OUTPUT_DIR / "class_names.json", "w") as f:
    json.dump(class_names, f, indent=2)
# Also save as label.txt for Android
with open(OUTPUT_DIR / "label.txt", "w") as f:
    f.write("\n".join(class_names))
print(f"\n  Saved class_names.json + label.txt → {OUTPUT_DIR}")

# ─── CELL 4: Charts ──────────────────────────────────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(18, 5))

# Bar chart
colors = sns.color_palette("husl", len(class_names))
bars   = axes[0].bar(range(len(class_names)), class_counts.values(), color=colors)
axes[0].set_xticks(range(len(class_names)))
axes[0].set_xticklabels(class_names, rotation=45, ha="right", fontsize=9)
axes[0].set_ylabel("Image Count")
axes[0].set_title("Class Distribution", fontsize=14, fontweight="bold")
for bar, val in zip(bars, class_counts.values()):
    axes[0].text(bar.get_x() + bar.get_width()/2, bar.get_height() + 3,
                 str(val), ha="center", fontsize=8)

# Healthy vs Diseased pie
healthy = sum(v for k, v in class_counts.items() if "healthy" in k.lower())
diseased = total - healthy
axes[1].pie([healthy, diseased], labels=["Healthy", "Diseased"],
            autopct="%1.1f%%", colors=["#4CAF50", "#F44336"],
            startangle=140, textprops={"fontsize": 13})
axes[1].set_title("Healthy vs Diseased", fontsize=14, fontweight="bold")

plt.tight_layout()
plt.savefig(OUTPUT_DIR / "dataset_overview.png", dpi=120)
plt.show()
print("Chart saved.")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 2: Data Preprocessing & Augmentation
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 5: Build tf.data Pipelines ─────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  PHASE 2 — Preprocessing & Augmentation")
print(f"{'='*60}")

def make_ds(directory, augment=False):
    ds = tf.keras.utils.image_dataset_from_directory(
        directory,
        image_size  = (IMG_SIZE, IMG_SIZE),
        batch_size  = BATCH_SIZE,
        label_mode  = "categorical",
        seed        = SEED,
    )
    cls = ds.class_names

    aug_layer = keras.Sequential([
        layers.RandomFlip("horizontal_and_vertical"),
        layers.RandomRotation(0.25),
        layers.RandomZoom(0.2),
        layers.RandomBrightness(0.25),
        layers.RandomContrast(0.25),
        layers.RandomTranslation(0.1, 0.1),
    ], name="augmentation")

    def preprocess(img, lbl):
        img = tf.cast(img, tf.float32) / 255.0
        if augment:
            img = aug_layer(img, training=True)
        return img, lbl

    ds = ds.map(preprocess, num_parallel_calls=tf.data.AUTOTUNE)
    if augment:
        ds = ds.shuffle(1000, seed=SEED)
    return ds.prefetch(tf.data.AUTOTUNE), cls

# Split: use 80% train, 10% val, 10% test via Kaggle's image_dataset_from_directory
# If your dataset already has train/val/test folders, use them directly
# Otherwise we use validation_split for train vs val
train_ds_raw = tf.keras.utils.image_dataset_from_directory(
    DATASET_PATH,
    validation_split = 0.2,
    subset           = "training",
    seed             = SEED,
    image_size       = (IMG_SIZE, IMG_SIZE),
    batch_size       = BATCH_SIZE,
    label_mode       = "categorical",
)
val_ds_raw = tf.keras.utils.image_dataset_from_directory(
    DATASET_PATH,
    validation_split = 0.2,
    subset           = "validation",
    seed             = SEED,
    image_size       = (IMG_SIZE, IMG_SIZE),
    batch_size       = BATCH_SIZE,
    label_mode       = "categorical",
)

class_names  = train_ds_raw.class_names
num_classes  = len(class_names)

aug_layer = keras.Sequential([
    layers.RandomFlip("horizontal_and_vertical"),
    layers.RandomRotation(0.25),
    layers.RandomZoom(0.2),
    layers.RandomBrightness(0.25),
    layers.RandomContrast(0.25),
], name="augmentation")

def preprocess_train(img, lbl):
    img = tf.cast(img, tf.float32) / 255.0
    img = aug_layer(img, training=True)
    return img, lbl

def preprocess_val(img, lbl):
    img = tf.cast(img, tf.float32) / 255.0
    return img, lbl

train_ds = train_ds_raw.map(preprocess_train, num_parallel_calls=tf.data.AUTOTUNE).prefetch(tf.data.AUTOTUNE)
val_ds   = val_ds_raw.map(preprocess_val,   num_parallel_calls=tf.data.AUTOTUNE).prefetch(tf.data.AUTOTUNE)

print(f"  Classes     : {num_classes}")
print(f"  Class names : {class_names}")
print(f"  Train batches: {len(train_ds)}")
print(f"  Val batches  : {len(val_ds)}")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 4: Classification — Train & Compare Models
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 6: Model Builder ────────────────────────────────────────────────────
def build_model(base_class, num_classes, input_size=224):
    inp  = layers.Input(shape=(input_size, input_size, 3))
    base = base_class(include_top=False, weights="imagenet", input_tensor=inp)
    base.trainable = False
    x = layers.GlobalAveragePooling2D()(base.output)
    x = layers.BatchNormalization()(x)
    x = layers.Dense(512, activation="relu")(x)
    x = layers.Dropout(0.4)(x)
    x = layers.Dense(256, activation="relu")(x)
    x = layers.Dropout(0.3)(x)
    out = layers.Dense(num_classes, activation="softmax")(x)
    return Model(inp, out), base

def get_callbacks(name, checkpoint_dir):
    return [
        callbacks.ModelCheckpoint(
            filepath       = str(checkpoint_dir / f"{name}_best.keras"),
            monitor        = "val_accuracy",
            save_best_only = True, verbose = 1,
        ),
        callbacks.EarlyStopping(monitor="val_accuracy", patience=5, restore_best_weights=True),
        callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.5, patience=3, min_lr=1e-7),
    ]

# ─── CELL 7: Train All Models ────────────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  PHASE 4 — Disease Classification")
print(f"{'='*60}")

checkpoint_dir = OUTPUT_DIR / "checkpoints"
checkpoint_dir.mkdir(exist_ok=True)

models_config = [
    ("MobileNetV2",    MobileNetV2),
    ("EfficientNetB0", EfficientNetB0),
    # ("EfficientNetB3", EfficientNetB3),  # uncomment if GPU memory allows
    # ("ResNet50",       ResNet50),
]

results     = {}
best_score  = 0.0
best_model  = None
best_name   = None

for model_name, BaseClass in models_config:
    print(f"\n{'─'*50}")
    print(f"  Training: {model_name}")
    print(f"{'─'*50}")

    model, base = build_model(BaseClass, num_classes)

    # Phase A: Head only
    model.compile(
        optimizer = keras.optimizers.Adam(1e-3),
        loss      = "categorical_crossentropy",
        metrics   = ["accuracy"],
    )
    print(f"  Phase A: Head training ({EPOCHS_HEAD} epochs)")
    history_a = model.fit(
        train_ds, validation_data=val_ds,
        epochs=EPOCHS_HEAD,
        callbacks=get_callbacks(model_name + "_head", checkpoint_dir),
        verbose=1,
    )

    # Phase B: Fine-tune
    base.trainable = True
    model.compile(
        optimizer = keras.optimizers.Adam(1e-5),
        loss      = "categorical_crossentropy",
        metrics   = ["accuracy"],
    )
    print(f"  Phase B: Fine-tuning ({EPOCHS_FINE} epochs)")
    history_b = model.fit(
        train_ds, validation_data=val_ds,
        epochs=EPOCHS_FINE,
        callbacks=get_callbacks(model_name, checkpoint_dir),
        verbose=1,
    )

    # Load best checkpoint
    best_path = checkpoint_dir / f"{model_name}_best.keras"
    if best_path.exists():
        model = keras.models.load_model(str(best_path))

    val_loss, val_acc = model.evaluate(val_ds, verbose=0)
    print(f"\n  {model_name} — val_accuracy: {val_acc:.4f}")

    results[model_name] = {"val_acc": val_acc, "history": history_b}

    if val_acc > best_score:
        best_score = val_acc
        best_model = model
        best_name  = model_name

print(f"\n{'='*50}")
print(f"  BEST MODEL: {best_name} ({best_score:.4f})")
best_model.save(str(OUTPUT_DIR / "best_model.keras"))
print(f"  Saved: {OUTPUT_DIR}/best_model.keras")

# ─── CELL 8: Training Curves ─────────────────────────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
for name, res in results.items():
    hist = res["history"]
    if "val_accuracy" in hist.history:
        axes[0].plot(hist.history["val_accuracy"], label=f"{name} ({res['val_acc']:.3f})")
        axes[1].plot(hist.history["val_loss"],     label=name)
axes[0].set_title("Validation Accuracy"); axes[0].legend(); axes[0].set_xlabel("Epoch")
axes[1].set_title("Validation Loss");     axes[1].legend(); axes[1].set_xlabel("Epoch")
plt.tight_layout()
plt.savefig(OUTPUT_DIR / "training_curves.png", dpi=120)
plt.show()


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 5: Grad-CAM Visualization
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 9: Grad-CAM ────────────────────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  PHASE 5 — Grad-CAM Explainability")
print(f"{'='*60}")

import cv2

def gradcam(model, img_array, class_idx):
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
    grads    = tape.gradient(loss, conv_out)
    pooled   = tf.reduce_mean(grads, axis=(0, 1, 2))
    heatmap  = conv_out[0] @ pooled[..., tf.newaxis]
    heatmap  = tf.squeeze(heatmap)
    heatmap  = tf.nn.relu(heatmap) / (tf.math.reduce_max(heatmap) + 1e-10)
    return heatmap.numpy()

def overlay_gradcam(original_rgb, heatmap, alpha=0.45):
    h, w = original_rgb.shape[:2]
    heatmap_uint8   = np.uint8(255 * cv2.resize(heatmap, (w, h)))
    heatmap_colored = cv2.applyColorMap(heatmap_uint8, cv2.COLORMAP_JET)
    heatmap_rgb     = cv2.cvtColor(heatmap_colored, cv2.COLOR_BGR2RGB)
    return np.uint8(heatmap_rgb * alpha + original_rgb * (1 - alpha))

# Visualize 8 sample images with Grad-CAM
gradcam_dir = OUTPUT_DIR / "gradcam_samples"
gradcam_dir.mkdir(exist_ok=True)

all_imgs = []
for cls_dir in class_dirs[:8]:
    imgs = list(cls_dir.glob("*.[jJ][pP][gG]")) + list(cls_dir.glob("*.png"))
    if imgs:
        all_imgs.append((cls_dir.name, random.choice(imgs)))

fig, axes = plt.subplots(len(all_imgs), 3, figsize=(15, 5 * len(all_imgs)))
if len(all_imgs) == 1:
    axes = [axes]

for idx, (cls_name, img_path) in enumerate(all_imgs):
    img_pil   = Image.open(img_path).convert("RGB").resize((IMG_SIZE, IMG_SIZE))
    img_np    = np.array(img_pil)
    img_input = np.expand_dims(img_np / 255.0, 0).astype(np.float32)

    preds     = best_model.predict(img_input, verbose=0)[0]
    pred_idx  = int(np.argmax(preds))
    pred_name = class_names[pred_idx]
    conf      = preds[pred_idx] * 100

    heatmap   = gradcam(best_model, img_input, pred_idx)
    overlay   = overlay_gradcam(img_np, heatmap) if heatmap is not None else img_np

    axes[idx][0].imshow(img_np);   axes[idx][0].set_title(f"Original\n({cls_name})")
    if heatmap is not None:
        axes[idx][1].imshow(cv2.resize(heatmap, (IMG_SIZE, IMG_SIZE)), cmap="jet")
    axes[idx][1].set_title("Grad-CAM Heatmap")
    axes[idx][2].imshow(overlay); axes[idx][2].set_title(f"Overlay\n{pred_name} ({conf:.1f}%)")
    for ax in axes[idx]: ax.axis("off")

plt.tight_layout()
plt.savefig(OUTPUT_DIR / "gradcam_samples.png", dpi=100)
plt.show()
print(f"Grad-CAM saved: {OUTPUT_DIR}/gradcam_samples.png")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 6: Severity Estimation
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 10: Severity ────────────────────────────────────────────────────────
def estimate_severity(img_pil: Image.Image, is_healthy: bool, confidence: float) -> tuple:
    if is_healthy:
        return "Healthy", 0.0
    if confidence < 50:
        return "Unknown", 0.0

    arr = np.array(img_pil.convert("RGB").resize((112, 112))).astype(np.float32)
    r, g, b = arr[:,:,0], arr[:,:,1], arr[:,:,2]

    yellow = np.sum((r > 150) & (g > 130) & (b < 80)) / arr.shape[0] / arr.shape[1]
    brown  = np.sum((r > 100) & (g < 90)  & (b < 80)) / arr.shape[0] / arr.shape[1]
    dark   = np.sum((r + g + b) / 3 < 60) / arr.shape[0] / arr.shape[1]

    infected_pct = min((yellow + brown + dark) * 100, 100)

    if infected_pct < 10:   severity = "Mild"
    elif infected_pct < 35: severity = "Moderate"
    else:                   severity = "Severe"

    return severity, infected_pct

print("Severity estimation function ready ✓")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 13: Full Evaluation Report
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 11: Evaluation ─────────────────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  PHASE 13 — Model Evaluation")
print(f"{'='*60}")

all_true, all_pred, all_probs = [], [], []
for images, labels in val_ds:
    preds     = best_model.predict(images, verbose=0)
    all_true.extend(np.argmax(labels.numpy(), axis=1))
    all_pred.extend(np.argmax(preds, axis=1))
    all_probs.extend(preds)

all_true  = np.array(all_true)
all_pred  = np.array(all_pred)
all_probs = np.array(all_probs)

# Classification report
report = classification_report(all_true, all_pred, target_names=class_names, output_dict=True)
print(classification_report(all_true, all_pred, target_names=class_names))

with open(OUTPUT_DIR / "classification_report.json", "w") as f:
    json.dump(report, f, indent=2)

# Confusion matrix
cm = confusion_matrix(all_true, all_pred)
fig, ax = plt.subplots(figsize=(max(8, num_classes), max(6, num_classes - 2)))
sns.heatmap(cm, annot=True, fmt="d", cmap="Blues",
            xticklabels=class_names, yticklabels=class_names, ax=ax)
ax.set_title(f"Confusion Matrix — {best_name}", fontsize=14)
ax.set_xlabel("Predicted"); ax.set_ylabel("True")
plt.tight_layout()
plt.savefig(OUTPUT_DIR / "confusion_matrix.png", dpi=120)
plt.show()
print(f"Confusion matrix saved.")

print(f"\n  Accuracy : {report['accuracy']:.4f}")
print(f"  Macro F1 : {report['macro avg']['f1-score']:.4f}")
print(f"  Macro P  : {report['macro avg']['precision']:.4f}")
print(f"  Macro R  : {report['macro avg']['recall']:.4f}")


# ════════════════════════════════════════════════════════════════════════════════
# PHASE 8: TFLite Conversion
# ════════════════════════════════════════════════════════════════════════════════

# ─── CELL 12: Convert to TFLite ──────────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  PHASE 8 — TFLite Conversion")
print(f"{'='*60}")

def convert_tflite(model, name, optimizations=None, target_types=None):
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    if optimizations:
        converter.optimizations = optimizations
    if target_types:
        converter.target_spec.supported_types = target_types
    tflite_bytes = converter.convert()
    path = OUTPUT_DIR / f"{name}.tflite"
    path.write_bytes(tflite_bytes)
    size = path.stat().st_size / 1e6
    print(f"  {name:35s}: {size:.2f} MB")
    return str(path)

convert_tflite(best_model, "plant_disease_float32")
convert_tflite(best_model, "plant_disease_dynamic_quant",  [tf.lite.Optimize.DEFAULT])
convert_tflite(best_model, "plant_disease_float16",        [tf.lite.Optimize.DEFAULT], [tf.float16])

# Benchmark dynamic quant (the recommended one)
def benchmark(path, n=30):
    interp = tf.lite.Interpreter(model_path=path)
    interp.allocate_tensors()
    inp_d = interp.get_input_details()
    dummy = np.random.rand(*inp_d[0]["shape"]).astype(np.float32)
    for _ in range(5): interp.set_tensor(inp_d[0]["index"], dummy); interp.invoke()
    t0 = time.perf_counter()
    for _ in range(n): interp.set_tensor(inp_d[0]["index"], dummy); interp.invoke()
    return (time.perf_counter() - t0) / n * 1000

latency = benchmark(str(OUTPUT_DIR / "plant_disease_dynamic_quant.tflite"))
print(f"\n  Dynamic quant latency: {latency:.1f} ms/inference")

# Copy best tflite as the deployment model
shutil.copy(OUTPUT_DIR / "plant_disease_dynamic_quant.tflite",
            OUTPUT_DIR / "plant_disease_model.tflite")
print(f"\n  ✅ Deployment model: {OUTPUT_DIR}/plant_disease_model.tflite")
print(f"  Copy this file to: plantx_android/app/src/main/assets/models/")

# ── IMPORTANT: Save label.txt with the ACTUAL training class order ────────────
# class_names here = train_ds_raw.class_names, which is the alphabetical sort
# of ALL folders fed to image_dataset_from_directory — this is the ground truth
# for what each output index of the TFLite model corresponds to.
# The label.txt saved earlier in Cell 3 used the raw directory scan and may
# differ if the dataset path or structure was different at that point.
with open(OUTPUT_DIR / "label.txt", "w") as _f:
    _f.write("\n".join(class_names))
with open(OUTPUT_DIR / "class_names.json", "w") as _f:
    json.dump(class_names, _f, indent=2)
print(f"  ✅ label.txt re-saved with {len(class_names)} classes (from train_ds_raw.class_names)")
print(f"     Classes: {class_names}")


# ─── CELL 13: Final Summary ───────────────────────────────────────────────────
print(f"\n{'='*60}")
print(f"  ✅ PIPELINE COMPLETE — PlantX")
print(f"{'='*60}")
print(f"  Best Model   : {best_name}")
print(f"  Val Accuracy : {best_score:.4f} ({best_score*100:.1f}%)")
print(f"  Macro F1     : {report['macro avg']['f1-score']:.4f}")
print(f"  Classes      : {num_classes}")
print(f"  Output Dir   : {OUTPUT_DIR}")
print(f"\n  Files to download:")
print(f"    📦 plant_disease_model.tflite  ← put in Android assets/models/")
print(f"    📄 label.txt                   ← put in Android assets/models/")
print(f"    📄 class_names.json")
print(f"    📊 confusion_matrix.png")
print(f"    📊 gradcam_samples.png")
print(f"    📊 dataset_overview.png")
print(f"{'='*60}")

# List all output files
print("\n  All output files:")
for f in sorted(OUTPUT_DIR.rglob("*")):
    if f.is_file():
        size = f.stat().st_size
        unit = "KB" if size < 1e6 else "MB"
        val  = size/1e3 if size < 1e6 else size/1e6
        print(f"    {f.name:45s} {val:8.1f} {unit}")
