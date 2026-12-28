# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  PlantX Disease Model — Google Colab Training Script                       ║
# ║  Architecture : MobileNetV2 (224×224)  |  17 classes  |  TFLite export    ║
# ║  HOW TO USE:                                                                ║
# ║    1. Go to colab.research.google.com                                      ║
# ║    2. Runtime → Change runtime type → T4 GPU                               ║
# ║    3. Upload this file  OR  paste each cell into a Colab notebook          ║
# ║    4. Run all cells in order                                                ║
# ║    5. Download  plant_disease_model.tflite  and  label.txt                 ║
# ║    6. Replace files in  assets/models/  in your Flutter project            ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 1 — Install & imports
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
import subprocess, sys
subprocess.run([sys.executable, "-m", "pip", "install", "-q",
                "kaggle", "tensorflow==2.15.0", "numpy", "matplotlib",
                "scikit-learn", "Pillow"], check=True)

import os, shutil, json, zipfile, random
import numpy as np
import matplotlib.pyplot as plt
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.applications.mobilenet_v2 import preprocess_input
from sklearn.metrics import classification_report, confusion_matrix
from PIL import Image

print(f"TensorFlow version : {tf.__version__}")
print(f"GPU available      : {tf.config.list_physical_devices('GPU')}")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 2 — Configuration
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
IMG_SIZE      = 224          # MobileNetV2 native size — better accuracy than 128
BATCH_SIZE    = 32
EPOCHS_FROZEN = 15           # Phase 1: train head only (backbone frozen)
EPOCHS_FINETUNE = 20         # Phase 2: unfreeze last 30 layers and fine-tune
LR_FROZEN     = 1e-3
LR_FINETUNE   = 1e-5
VAL_SPLIT     = 0.15
TEST_SPLIT    = 0.10
SEED          = 42

# The 17 classes in the EXACT ORDER expected by the Flutter app
CLASS_NAMES = [
    "Apple Scab",
    "Apple Black Rot",
    "Apple Cedar Apple Rust",
    "Apple Healthy",
    "Potato Early Blight",
    "Potato Late Blight",
    "Potato Healthy",
    "Tomato Bacterial Spot",
    "Tomato Early Blight",
    "Tomato Late Blight",
    "Tomato Leaf Mold",
    "Tomato Septoria Leaf Spot",
    "Tomato Spider Mites",
    "Tomato Target Spot",
    "Tomato Yellow Leaf Curl Virus",
    "Tomato Mosaic Virus",
    "Tomato Healthy",
]

# Mapping: class name → PlantVillage folder name
FOLDER_MAP = {
    "Apple Scab"                    : "Apple___Apple_scab",
    "Apple Black Rot"               : "Apple___Black_rot",
    "Apple Cedar Apple Rust"        : "Apple___Cedar_apple_rust",
    "Apple Healthy"                 : "Apple___healthy",
    "Potato Early Blight"           : "Potato___Early_blight",
    "Potato Late Blight"            : "Potato___Late_blight",
    "Potato Healthy"                : "Potato___healthy",
    "Tomato Bacterial Spot"         : "Tomato___Bacterial_spot",
    "Tomato Early Blight"           : "Tomato___Early_blight",
    "Tomato Late Blight"            : "Tomato___Late_blight",
    "Tomato Leaf Mold"              : "Tomato___Leaf_Mold",
    "Tomato Septoria Leaf Spot"     : "Tomato___Septoria_leaf_spot",
    "Tomato Spider Mites"           : "Tomato___Spider_mites Two-spotted_spider_mite",
    "Tomato Target Spot"            : "Tomato___Target_Spot",
    "Tomato Yellow Leaf Curl Virus" : "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato Mosaic Virus"           : "Tomato___Tomato_mosaic_virus",
    "Tomato Healthy"                : "Tomato___healthy",
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 3 — Download PlantVillage dataset from Kaggle
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# STEP A: Go to https://www.kaggle.com/settings → API → "Create New Token"
#         This downloads kaggle.json to your computer.
# STEP B: Upload kaggle.json to Colab using the file upload button on the left.
# STEP C: Run this cell.

os.makedirs("/root/.kaggle", exist_ok=True)
shutil.copy("kaggle.json", "/root/.kaggle/kaggle.json")
os.chmod("/root/.kaggle/kaggle.json", 0o600)

print("Downloading PlantVillage dataset (~1.5 GB) ...")
subprocess.run([
    "kaggle", "datasets", "download",
    "-d", "abdallahalidev/plantvillage-dataset",
    "-p", "/content/", "--unzip"
], check=True)
print("Download complete.")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 4 — Build structured dataset folder
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
RAW_DIR     = "/content/plantvillage dataset/color"
DATASET_DIR = "/content/plantx_dataset"

for split in ["train", "val", "test"]:
    for cls in CLASS_NAMES:
        os.makedirs(os.path.join(DATASET_DIR, split, cls), exist_ok=True)

random.seed(SEED)

print("Organising dataset ...")
class_counts = {}
for cls_name, folder_name in FOLDER_MAP.items():
    src = os.path.join(RAW_DIR, folder_name)
    if not os.path.exists(src):
        print(f"  ⚠ Folder not found: {folder_name}")
        continue

    images = [f for f in os.listdir(src) if f.lower().endswith(('.jpg','.jpeg','.png'))]
    random.shuffle(images)

    n_test = max(1, int(len(images) * TEST_SPLIT))
    n_val  = max(1, int(len(images) * VAL_SPLIT))
    n_train = len(images) - n_test - n_val

    splits = {
        "test" : images[:n_test],
        "val"  : images[n_test : n_test + n_val],
        "train": images[n_test + n_val:],
    }
    for split, files in splits.items():
        for f in files:
            shutil.copy(
                os.path.join(src, f),
                os.path.join(DATASET_DIR, split, cls_name, f)
            )
    class_counts[cls_name] = n_train
    print(f"  ✓ {cls_name:45s}  train={n_train:5d}  val={n_val:4d}  test={n_test:4d}")

print(f"\nTotal training images: {sum(class_counts.values()):,}")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 5 — Data pipelines (with strong augmentation for training)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
AUTOTUNE = tf.data.AUTOTUNE
NUM_CLASSES = len(CLASS_NAMES)

def load_and_preprocess(path, label):
    raw   = tf.io.read_file(path)
    image = tf.image.decode_jpeg(raw, channels=3)
    image = tf.image.resize(image, [IMG_SIZE, IMG_SIZE])
    image = preprocess_input(image)          # MobileNetV2: scales to [-1, 1]
    return image, label

def augment(image, label):
    image = tf.image.random_flip_left_right(image)
    image = tf.image.random_flip_up_down(image)
    image = tf.image.random_brightness(image, max_delta=0.2)
    image = tf.image.random_contrast(image, 0.8, 1.2)
    image = tf.image.random_saturation(image, 0.8, 1.2)
    image = tf.image.random_hue(image, max_delta=0.05)
    # Random 90° rotation
    k = tf.random.uniform([], 0, 4, dtype=tf.int32)
    image = tf.image.rot90(image, k)
    return image, label

def make_dataset(split, augment_data=False):
    paths, labels = [], []
    split_dir = os.path.join(DATASET_DIR, split)
    for idx, cls in enumerate(CLASS_NAMES):
        cls_dir = os.path.join(split_dir, cls)
        if not os.path.exists(cls_dir):
            continue
        for fname in os.listdir(cls_dir):
            if fname.lower().endswith(('.jpg', '.jpeg', '.png')):
                paths.append(os.path.join(cls_dir, fname))
                labels.append(idx)

    ds = tf.data.Dataset.from_tensor_slices((paths, labels))
    ds = ds.shuffle(len(paths), seed=SEED)
    ds = ds.map(load_and_preprocess, num_parallel_calls=AUTOTUNE)
    if augment_data:
        ds = ds.map(augment, num_parallel_calls=AUTOTUNE)
    ds = ds.batch(BATCH_SIZE).prefetch(AUTOTUNE)
    return ds, len(paths)

train_ds, n_train = make_dataset("train", augment_data=True)
val_ds,   n_val   = make_dataset("val",   augment_data=False)
test_ds,  n_test  = make_dataset("test",  augment_data=False)

print(f"Train: {n_train:,}  |  Val: {n_val:,}  |  Test: {n_test:,}")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 6 — Class weights (handles imbalanced classes like Potato Healthy)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
total = sum(class_counts.values())
class_weight = {}
for idx, cls in enumerate(CLASS_NAMES):
    count = class_counts.get(cls, 1)
    # weight = total / (NUM_CLASSES * count) — standard sklearn formula
    class_weight[idx] = total / (NUM_CLASSES * max(count, 1))

print("Class weights (higher = rarer class):")
for idx, cls in enumerate(CLASS_NAMES):
    print(f"  [{idx:2d}] {cls:45s}  weight={class_weight[idx]:.3f}")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 7 — Build model (MobileNetV2 + custom head)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
def build_model(trainable_backbone=False):
    base = MobileNetV2(
        input_shape=(IMG_SIZE, IMG_SIZE, 3),
        include_top=False,
        weights="imagenet",
    )
    base.trainable = trainable_backbone

    inputs = keras.Input(shape=(IMG_SIZE, IMG_SIZE, 3))
    x = base(inputs, training=trainable_backbone)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dense(512, activation="relu")(x)
    x = layers.Dropout(0.4)(x)
    x = layers.Dense(256, activation="relu")(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(NUM_CLASSES, activation="softmax")(x)

    return keras.Model(inputs, outputs)

model = build_model(trainable_backbone=False)
model.summary()

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 8 — Phase 1: Train head only (backbone frozen)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
model.compile(
    optimizer=keras.optimizers.Adam(LR_FROZEN),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"],
)

callbacks_phase1 = [
    keras.callbacks.EarlyStopping(monitor="val_accuracy", patience=5, restore_best_weights=True),
    keras.callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.5, patience=3, min_lr=1e-7),
    keras.callbacks.ModelCheckpoint("/content/best_phase1.keras", save_best_only=True, monitor="val_accuracy"),
]

print("\n═══ Phase 1: Training head (backbone frozen) ═══")
history1 = model.fit(
    train_ds,
    validation_data=val_ds,
    epochs=EPOCHS_FROZEN,
    class_weight=class_weight,
    callbacks=callbacks_phase1,
)

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 9 — Phase 2: Fine-tune last 30 layers of MobileNetV2
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
base_model = model.layers[1]           # MobileNetV2 is layer index 1
base_model.trainable = True

# Freeze everything except last 30 layers
for layer in base_model.layers[:-30]:
    layer.trainable = False

model.compile(
    optimizer=keras.optimizers.Adam(LR_FINETUNE),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"],
)

callbacks_phase2 = [
    keras.callbacks.EarlyStopping(monitor="val_accuracy", patience=7, restore_best_weights=True),
    keras.callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.3, patience=3, min_lr=1e-8),
    keras.callbacks.ModelCheckpoint("/content/best_phase2.keras", save_best_only=True, monitor="val_accuracy"),
]

print("\n═══ Phase 2: Fine-tuning last 30 backbone layers ═══")
history2 = model.fit(
    train_ds,
    validation_data=val_ds,
    epochs=EPOCHS_FINETUNE,
    class_weight=class_weight,
    callbacks=callbacks_phase2,
)

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 10 — Evaluate on test set + plot results
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
print("\n═══ Test set evaluation ═══")
loss, acc = model.evaluate(test_ds)
print(f"Test accuracy : {acc*100:.2f}%")
print(f"Test loss     : {loss:.4f}")

# Per-class report
y_true, y_pred = [], []
for images, labels in test_ds:
    preds = model.predict(images, verbose=0)
    y_true.extend(labels.numpy())
    y_pred.extend(np.argmax(preds, axis=1))

print("\nPer-class report:")
print(classification_report(y_true, y_pred, target_names=CLASS_NAMES))

# Plot training curves
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
all_acc = history1.history["accuracy"]  + history2.history["accuracy"]
all_val = history1.history["val_accuracy"] + history2.history["val_accuracy"]
epochs_range = range(1, len(all_acc) + 1)
axes[0].plot(epochs_range, all_acc,  label="Train Accuracy")
axes[0].plot(epochs_range, all_val,  label="Val Accuracy")
axes[0].axvline(x=len(history1.history["accuracy"]), color="gray", linestyle="--", label="Fine-tune start")
axes[0].set_title("Accuracy")
axes[0].legend()

all_loss     = history1.history["loss"]     + history2.history["loss"]
all_val_loss = history1.history["val_loss"] + history2.history["val_loss"]
axes[1].plot(epochs_range, all_loss,     label="Train Loss")
axes[1].plot(epochs_range, all_val_loss, label="Val Loss")
axes[1].set_title("Loss")
axes[1].legend()

plt.tight_layout()
plt.savefig("/content/training_curves.png", dpi=150)
plt.show()
print("Saved: /content/training_curves.png")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 11 — Convert to TFLite (Float32 + INT8 quantized)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
model.save("/content/plantx_model_saved")

# ── Float32 TFLite (larger, full precision) ───────────────────────────────────
converter_f32 = tf.lite.TFLiteConverter.from_saved_model("/content/plantx_model_saved")
tflite_f32 = converter_f32.convert()
with open("/content/plant_disease_model_f32.tflite", "wb") as f:
    f.write(tflite_f32)
size_f32 = len(tflite_f32) / 1024 / 1024
print(f"Float32 TFLite size : {size_f32:.2f} MB")

# ── INT8 quantized TFLite (smaller, faster on mobile) ────────────────────────
def representative_data_gen():
    for images, _ in train_ds.take(100):
        for img in images:
            yield [tf.expand_dims(img, 0)]

converter_int8 = tf.lite.TFLiteConverter.from_saved_model("/content/plantx_model_saved")
converter_int8.optimizations = [tf.lite.Optimize.DEFAULT]
converter_int8.representative_dataset = representative_data_gen
converter_int8.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
converter_int8.inference_input_type  = tf.float32   # keep float input for convenience
converter_int8.inference_output_type = tf.float32

tflite_int8 = converter_int8.convert()
with open("/content/plant_disease_model.tflite", "wb") as f:
    f.write(tflite_int8)
size_int8 = len(tflite_int8) / 1024 / 1024
print(f"INT8 TFLite size    : {size_int8:.2f} MB  ← USE THIS ONE in Flutter")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 12 — Save label.txt (must match CLASS_NAMES order exactly)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
with open("/content/label.txt", "w") as f:
    f.write("\n".join(CLASS_NAMES))
print("Saved: /content/label.txt")

# Verify order matches
print("\nClass order verification:")
for i, cls in enumerate(CLASS_NAMES):
    print(f"  [{i:2d}] {cls}")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 13 — Quick sanity test on random test images
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
interpreter = tf.lite.Interpreter(model_path="/content/plant_disease_model.tflite")
interpreter.allocate_tensors()
input_details  = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print(f"\nModel input shape  : {input_details[0]['shape']}")
print(f"Model output shape : {output_details[0]['shape']}")

def predict_tflite(image_path):
    img = Image.open(image_path).convert("RGB").resize((IMG_SIZE, IMG_SIZE))
    arr = np.array(img, dtype=np.float32)
    arr = preprocess_input(arr)           # MobileNetV2 normalization → [-1, 1]
    arr = np.expand_dims(arr, axis=0)
    interpreter.set_tensor(input_details[0]['index'], arr)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])[0]
    top_idx  = int(np.argmax(output))
    top_conf = float(output[top_idx]) * 100
    return CLASS_NAMES[top_idx], top_conf, output

# Test on a few random images
print("\nSanity check on random test images:")
for cls_idx, cls in enumerate(CLASS_NAMES[:5]):
    cls_dir = os.path.join(DATASET_DIR, "test", cls)
    if not os.path.exists(cls_dir):
        continue
    imgs = os.listdir(cls_dir)
    if not imgs:
        continue
    img_path = os.path.join(cls_dir, random.choice(imgs))
    pred_cls, pred_conf, scores = predict_tflite(img_path)
    status = "✓" if pred_cls == cls else "✗"
    print(f"  {status}  True: {cls:40s}  →  Pred: {pred_cls:40s}  ({pred_conf:.1f}%)")

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# CELL 14 — Download files to your computer
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
from google.colab import files

print("\nDownloading files ...")
files.download("/content/plant_disease_model.tflite")   # → replace assets/models/
files.download("/content/label.txt")                    # → replace assets/models/
files.download("/content/training_curves.png")          # training history plot
print("Done! Place the two files in:  Plantx-app/assets/models/")
