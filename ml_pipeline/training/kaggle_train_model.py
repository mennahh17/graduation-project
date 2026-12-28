import os, shutil, random, warnings
import numpy as np
import matplotlib.pyplot as plt
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.applications.mobilenet_v2 import preprocess_input
from sklearn.metrics import classification_report
from PIL import Image

warnings.filterwarnings('ignore')
print(f"TensorFlow : {tf.__version__}")
print(f"GPUs       : {tf.config.list_physical_devices('GPU')}")

# ── Auto-detect dataset path ──────────────────────────────────────────────────
RAW_COLOR = None
for root, dirs, files in os.walk("/kaggle/input"):
    for d in dirs:
        if d.lower() == "color":
            candidate = os.path.join(root, d)
            if any("apple" in f.lower() for f in os.listdir(candidate)):
                RAW_COLOR = candidate
                break
    if RAW_COLOR:
        break

assert RAW_COLOR, "Could not find the color folder — make sure you added the plantvillage-dataset"
print(f"Dataset path : {RAW_COLOR}")
print(f"Folders      : {len(os.listdir(RAW_COLOR))}")

# ── Config ────────────────────────────────────────────────────────────────────
IMG_SIZE        = 224
BATCH_SIZE      = 32
EPOCHS_FROZEN   = 15
EPOCHS_FINETUNE = 25
LR_FROZEN       = 1e-3
LR_FINETUNE     = 5e-6
VAL_SPLIT       = 0.15
TEST_SPLIT      = 0.10
SEED            = 42
OUTPUT_DIR      = "/kaggle/working"

CLASS_NAMES = [
    "Apple Scab", "Apple Black Rot", "Apple Cedar Apple Rust", "Apple Healthy",
    "Potato Early Blight", "Potato Late Blight", "Potato Healthy",
    "Tomato Bacterial Spot", "Tomato Early Blight", "Tomato Late Blight",
    "Tomato Leaf Mold", "Tomato Septoria Leaf Spot", "Tomato Spider Mites",
    "Tomato Target Spot", "Tomato Yellow Leaf Curl Virus",
    "Tomato Mosaic Virus", "Tomato Healthy",
]
NUM_CLASSES = len(CLASS_NAMES)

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

# ── Build train/val/test folders ──────────────────────────────────────────────
DATASET_DIR = "/kaggle/working/plantx_dataset"
for split in ["train", "val", "test"]:
    for cls in CLASS_NAMES:
        os.makedirs(os.path.join(DATASET_DIR, split, cls), exist_ok=True)

random.seed(SEED)
class_counts = {}

print("\nOrganising dataset ...")
for cls_name, folder_name in FOLDER_MAP.items():
    src = os.path.join(RAW_COLOR, folder_name)
    if not os.path.exists(src):
        print(f"  ⚠  NOT FOUND: {folder_name}")
        continue
    imgs = [f for f in os.listdir(src)
            if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
    random.shuffle(imgs)
    n_test  = max(1, int(len(imgs) * TEST_SPLIT))
    n_val   = max(1, int(len(imgs) * VAL_SPLIT))
    n_train = len(imgs) - n_test - n_val
    for f in imgs[:n_test]:
        shutil.copy(os.path.join(src, f), os.path.join(DATASET_DIR, "test",  cls_name, f))
    for f in imgs[n_test:n_test+n_val]:
        shutil.copy(os.path.join(src, f), os.path.join(DATASET_DIR, "val",   cls_name, f))
    for f in imgs[n_test+n_val:]:
        shutil.copy(os.path.join(src, f), os.path.join(DATASET_DIR, "train", cls_name, f))
    class_counts[cls_name] = n_train
    print(f"  ✓  {cls_name:<45}  train={n_train:5d}  val={n_val:4d}  test={n_test:4d}")

print(f"\nTotal training images : {sum(class_counts.values()):,}")

# ── tf.data pipelines ─────────────────────────────────────────────────────────
AUTOTUNE = tf.data.AUTOTUNE

def load(path, label):
    raw   = tf.io.read_file(path)
    image = tf.image.decode_jpeg(raw, channels=3)
    image = tf.image.resize(image, [IMG_SIZE, IMG_SIZE])
    image = preprocess_input(image)
    return image, label

def augment(image, label):
    image = tf.image.random_flip_left_right(image)
    image = tf.image.random_flip_up_down(image)
    image = tf.image.random_brightness(image, 0.15)
    image = tf.image.random_contrast(image, 0.8, 1.2)
    image = tf.image.random_saturation(image, 0.8, 1.2)
    image = tf.image.random_hue(image, 0.05)
    image = tf.image.rot90(image, tf.random.uniform([], 0, 4, tf.int32))
    return image, label

def make_ds(split, do_augment=False):
    paths, labels = [], []
    for idx, cls in enumerate(CLASS_NAMES):
        d = os.path.join(DATASET_DIR, split, cls)
        for f in os.listdir(d):
            if f.lower().endswith(('.jpg', '.jpeg', '.png')):
                paths.append(os.path.join(d, f))
                labels.append(idx)
    ds = (tf.data.Dataset.from_tensor_slices((paths, labels))
          .shuffle(len(paths), seed=SEED)
          .map(load, num_parallel_calls=AUTOTUNE))
    if do_augment:
        ds = ds.map(augment, num_parallel_calls=AUTOTUNE)
    return ds.batch(BATCH_SIZE).prefetch(AUTOTUNE), len(paths)

train_ds, n_train = make_ds("train", do_augment=True)
val_ds,   n_val   = make_ds("val")
test_ds,  n_test  = make_ds("test")
print(f"Train {n_train:,}  |  Val {n_val:,}  |  Test {n_test:,}")

# ── Class weights ─────────────────────────────────────────────────────────────
total = sum(class_counts.values())
class_weight = {
    i: total / (NUM_CLASSES * max(class_counts.get(c, 1), 1))
    for i, c in enumerate(CLASS_NAMES)
}
print("\nClass weights:")
for i, c in enumerate(CLASS_NAMES):
    print(f"  [{i:2d}] {c:<45}  n={class_counts.get(c,0):5d}  w={class_weight[i]:.3f}")

# ── Build model ───────────────────────────────────────────────────────────────
tf.keras.backend.clear_session()

base = MobileNetV2(input_shape=(IMG_SIZE, IMG_SIZE, 3),
                   include_top=False, weights="imagenet")
base.trainable = False

inputs  = keras.Input(shape=(IMG_SIZE, IMG_SIZE, 3))
x       = base(inputs, training=False)
x       = layers.GlobalAveragePooling2D()(x)
x       = layers.BatchNormalization()(x)
x       = layers.Dense(512, activation="relu")(x)
x       = layers.Dropout(0.4)(x)
x       = layers.Dense(256, activation="relu")(x)
x       = layers.Dropout(0.3)(x)
outputs = layers.Dense(NUM_CLASSES, activation="softmax")(x)

model = keras.Model(inputs, outputs)
print(f"\nTrainable params : {sum(np.prod(v.shape) for v in model.trainable_variables):,}")

# ── Phase 1: train head only ──────────────────────────────────────────────────
model.compile(
    optimizer=keras.optimizers.Adam(LR_FROZEN),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"],
)
cb1 = [
    keras.callbacks.EarlyStopping(monitor="val_accuracy", patience=5,
                                  restore_best_weights=True, verbose=1),
    keras.callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.5,
                                      patience=3, min_lr=1e-7, verbose=1),
    keras.callbacks.ModelCheckpoint(f"{OUTPUT_DIR}/best_phase1.keras",
                                    save_best_only=True, monitor="val_accuracy"),
]
print("\n" + "="*50)
print("Phase 1 — frozen backbone")
print("="*50)
h1 = model.fit(train_ds, validation_data=val_ds,
               epochs=EPOCHS_FROZEN, class_weight=class_weight, callbacks=cb1)
print(f"Best val accuracy (Phase 1): {max(h1.history['val_accuracy'])*100:.2f}%")

# ── Phase 2: fine-tune last 40 layers ────────────────────────────────────────
base.trainable = True
for layer in base.layers[:-40]:
    layer.trainable = False

model.compile(
    optimizer=keras.optimizers.Adam(LR_FINETUNE),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"],
)
cb2 = [
    keras.callbacks.EarlyStopping(monitor="val_accuracy", patience=7,
                                  restore_best_weights=True, verbose=1),
    keras.callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.3,
                                      patience=3, min_lr=1e-9, verbose=1),
    keras.callbacks.ModelCheckpoint(f"{OUTPUT_DIR}/best_phase2.keras",
                                    save_best_only=True, monitor="val_accuracy"),
]
print("\n" + "="*50)
print("Phase 2 — fine-tuning last 40 layers")
print("="*50)
h2 = model.fit(train_ds, validation_data=val_ds,
               epochs=EPOCHS_FINETUNE, class_weight=class_weight, callbacks=cb2)
print(f"Best val accuracy (Phase 2): {max(h2.history['val_accuracy'])*100:.2f}%")

# ── Test evaluation ───────────────────────────────────────────────────────────
print("\n" + "="*50)
print("Test set evaluation")
print("="*50)
loss, acc = model.evaluate(test_ds)
print(f"\nTest accuracy : {acc*100:.2f}%")

y_true, y_pred = [], []
for imgs_b, lbl_b in test_ds:
    preds = model.predict(imgs_b, verbose=0)
    y_true.extend(lbl_b.numpy())
    y_pred.extend(np.argmax(preds, axis=1))
print(classification_report(y_true, y_pred, target_names=CLASS_NAMES, digits=3))

# ── Training curves ───────────────────────────────────────────────────────────
acc_all  = h1.history["accuracy"]     + h2.history["accuracy"]
vacc_all = h1.history["val_accuracy"] + h2.history["val_accuracy"]
ep       = range(1, len(acc_all)+1)
plt.figure(figsize=(10, 4))
plt.plot(ep, acc_all,  label="Train acc")
plt.plot(ep, vacc_all, label="Val acc")
plt.axvline(len(h1.history["accuracy"]), color="gray",
            linestyle="--", label="Fine-tune start")
plt.title(f"PlantX MobileNetV2 — Test acc {acc*100:.2f}%")
plt.xlabel("Epoch"); plt.legend(); plt.grid(alpha=0.3)
plt.savefig(f"{OUTPUT_DIR}/training_curves.png", dpi=150)
plt.show()

# ── Convert to TFLite INT8 ────────────────────────────────────────────────────
SAVED_MODEL = f"{OUTPUT_DIR}/plantx_saved_model"
model.save(SAVED_MODEL)

def rep_data():
    for img_batch, _ in train_ds.take(80):
        for img in img_batch:
            yield [tf.expand_dims(img, 0)]

converter = tf.lite.TFLiteConverter.from_saved_model(SAVED_MODEL)
converter.optimizations             = [tf.lite.Optimize.DEFAULT]
converter.representative_dataset    = rep_data
converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
converter.inference_input_type      = tf.float32
converter.inference_output_type     = tf.float32

tflite_model = converter.convert()

TFLITE_PATH = f"{OUTPUT_DIR}/plant_disease_model.tflite"
with open(TFLITE_PATH, "wb") as f:
    f.write(tflite_model)
print(f"\nTFLite saved  ({len(tflite_model)/1024/1024:.2f} MB) → {TFLITE_PATH}")

# ── Save label.txt ────────────────────────────────────────────────────────────
LABEL_PATH = f"{OUTPUT_DIR}/label.txt"
with open(LABEL_PATH, "w") as f:
    f.write("\n".join(CLASS_NAMES))
print(f"label.txt saved → {LABEL_PATH}")

# ── Sanity check TFLite ───────────────────────────────────────────────────────
interp = tf.lite.Interpreter(model_path=TFLITE_PATH)
interp.allocate_tensors()
inp_d = interp.get_input_details()
out_d = interp.get_output_details()
print(f"\nTFLite input  : {inp_d[0]['shape']}")
print(f"TFLite output : {out_d[0]['shape']}")

print("\nSanity check:")
for cls in random.sample(CLASS_NAMES, 5):
    d     = os.path.join(DATASET_DIR, "test", cls)
    flist = [f for f in os.listdir(d) if f.endswith(('.jpg','.jpeg','.png'))]
    if not flist:
        continue
    img   = Image.open(os.path.join(d, random.choice(flist))).convert("RGB").resize((IMG_SIZE, IMG_SIZE))
    arr   = preprocess_input(np.array(img, dtype=np.float32))[np.newaxis]
    interp.set_tensor(inp_d[0]['index'], arr)
    interp.invoke()
    scores   = interp.get_tensor(out_d[0]['index'])[0]
    pred_cls = CLASS_NAMES[int(np.argmax(scores))]
    conf     = float(np.max(scores)) * 100
    mark     = "✓" if pred_cls == cls else "✗"
    print(f"  {mark}  True: {cls:<40}  Pred: {pred_cls:<40} ({conf:.1f}%)")

print("\n" + "="*50)
print("DONE — Output tab → download:")
print("  plant_disease_model.tflite")
print("  label.txt")
print("="*50)
