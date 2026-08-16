"""
PHASE 4: Disease Classification — Transfer Learning
Trains MobileNetV2, EfficientNetB0, EfficientNetB3, ResNet50.
Selects best model by validation accuracy + F1 score.
Run: python phase4_classification.py --data_dir dataset_processed --output_dir models
"""

import os
import sys
import json
import argparse
import warnings
warnings.filterwarnings("ignore")

import numpy as np
import tensorflow as tf
from tensorflow.keras import layers, Model, callbacks
from tensorflow.keras.applications import MobileNetV2, EfficientNetB0, EfficientNetB3, ResNet50
from pathlib import Path
from sklearn.metrics import classification_report, confusion_matrix
import matplotlib.pyplot as plt
import seaborn as sns

# ── Config ─────────────────────────────────────────────────────────────────────
IMG_SIZE     = 224
BATCH_SIZE   = 32
EPOCHS_HEAD  = 10   # Train only head
EPOCHS_FINE  = 20   # Fine-tune full model
LR_HEAD      = 1e-3
LR_FINE      = 1e-5
SEED         = 42
tf.random.set_seed(SEED)


# ── Data loaders ───────────────────────────────────────────────────────────────
def make_dataset(directory: str, batch_size: int, augment: bool = False):
    ds = tf.keras.utils.image_dataset_from_directory(
        directory,
        image_size=(IMG_SIZE, IMG_SIZE),
        batch_size=batch_size,
        label_mode="categorical",
        shuffle=augment,
        seed=SEED,
    )
    class_names = ds.class_names

    def preprocess(image, label):
        image = tf.cast(image, tf.float32) / 255.0
        return image, label

    def augment_fn(image, label):
        image = tf.image.random_flip_left_right(image)
        image = tf.image.random_flip_up_down(image)
        image = tf.image.random_brightness(image, 0.2)
        image = tf.image.random_contrast(image, 0.8, 1.2)
        image = tf.image.random_saturation(image, 0.8, 1.2)
        # Random rotation via tfa or manual
        return image, label

    ds = ds.map(preprocess, num_parallel_calls=tf.data.AUTOTUNE)
    if augment:
        ds = ds.map(augment_fn, num_parallel_calls=tf.data.AUTOTUNE)
    ds = ds.prefetch(tf.data.AUTOTUNE)
    return ds, class_names


# ── Model builders ─────────────────────────────────────────────────────────────
def build_model(base_name: str, num_classes: int) -> Model:
    inputs = layers.Input(shape=(IMG_SIZE, IMG_SIZE, 3))

    base_map = {
        "MobileNetV2":   MobileNetV2,
        "EfficientNetB0": EfficientNetB0,
        "EfficientNetB3": EfficientNetB3,
        "ResNet50":       ResNet50,
    }
    BaseClass = base_map[base_name]

    # Preprocess
    if base_name == "MobileNetV2":
        x = layers.Rescaling(2.0, offset=-1.0)(inputs)   # [0,1] → [-1,1]
    else:
        x = layers.Rescaling(255.0)(inputs)               # back to [0,255] for EfficientNet/ResNet

    base = BaseClass(include_top=False, weights="imagenet", input_tensor=x)
    base.trainable = False  # freeze for head training

    x = base.output
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dense(512, activation="relu")(x)
    x = layers.Dropout(0.4)(x)
    x = layers.Dense(256, activation="relu")(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation="softmax")(x)

    model = Model(inputs=base.input, outputs=outputs, name=base_name)
    return model, base


def get_callbacks(model_name: str, checkpoint_dir: Path) -> list:
    return [
        callbacks.ModelCheckpoint(
            filepath=str(checkpoint_dir / f"{model_name}_best.keras"),
            monitor="val_accuracy",
            save_best_only=True,
            verbose=1,
        ),
        callbacks.EarlyStopping(monitor="val_accuracy", patience=5, restore_best_weights=True, verbose=1),
        callbacks.ReduceLROnPlateau(monitor="val_loss", factor=0.5, patience=3, min_lr=1e-7, verbose=1),
        callbacks.TensorBoard(log_dir=str(checkpoint_dir / "logs" / model_name)),
    ]


# ── Training ───────────────────────────────────────────────────────────────────
def train_model(model_name: str, train_ds, val_ds, num_classes: int,
                checkpoint_dir: Path) -> tuple:
    print(f"\n{'='*60}")
    print(f"  Training: {model_name}")
    print(f"{'='*60}")

    model, base = build_model(model_name, num_classes)

    # Phase A: Train head only
    model.compile(
        optimizer=tf.keras.optimizers.Adam(LR_HEAD),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    print(f"[{model_name}] Phase A: Training head ({EPOCHS_HEAD} epochs)")
    hist_a = model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS_HEAD,
                       callbacks=get_callbacks(model_name + "_head", checkpoint_dir))

    # Phase B: Fine-tune entire network
    base.trainable = True
    model.compile(
        optimizer=tf.keras.optimizers.Adam(LR_FINE),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    print(f"[{model_name}] Phase B: Fine-tuning ({EPOCHS_FINE} epochs)")
    hist_b = model.fit(train_ds, validation_data=val_ds, epochs=EPOCHS_FINE,
                       callbacks=get_callbacks(model_name, checkpoint_dir))

    # Reload best checkpoint
    best_path = checkpoint_dir / f"{model_name}_best.keras"
    if best_path.exists():
        model = tf.keras.models.load_model(str(best_path))

    # Evaluate on validation set
    val_loss, val_acc = model.evaluate(val_ds, verbose=0)
    print(f"[{model_name}] Val Accuracy: {val_acc:.4f} | Val Loss: {val_loss:.4f}")

    return model, val_acc, hist_b


# ── Evaluation ─────────────────────────────────────────────────────────────────
def evaluate_model(model, test_ds, class_names: list, output_dir: Path, model_name: str):
    all_labels, all_preds = [], []
    for images, labels in test_ds:
        preds = model.predict(images, verbose=0)
        all_labels.extend(np.argmax(labels.numpy(), axis=1))
        all_preds.extend(np.argmax(preds, axis=1))

    report = classification_report(all_labels, all_preds, target_names=class_names, output_dict=True)
    cm = confusion_matrix(all_labels, all_preds)

    # Save classification report
    with open(output_dir / f"{model_name}_classification_report.json", "w") as f:
        json.dump(report, f, indent=2)

    # Plot confusion matrix
    fig, ax = plt.subplots(figsize=(max(8, len(class_names)), max(6, len(class_names) - 2)))
    sns.heatmap(cm, annot=True, fmt="d", cmap="Blues",
                xticklabels=class_names, yticklabels=class_names, ax=ax)
    ax.set_title(f"Confusion Matrix — {model_name}")
    ax.set_xlabel("Predicted")
    ax.set_ylabel("True")
    plt.tight_layout()
    fig.savefig(output_dir / f"{model_name}_confusion_matrix.png", dpi=120)
    plt.close(fig)

    macro_f1 = report["macro avg"]["f1-score"]
    print(f"[{model_name}] Test Accuracy: {report['accuracy']:.4f} | Macro F1: {macro_f1:.4f}")
    return report["accuracy"], macro_f1


# ── History plot ───────────────────────────────────────────────────────────────
def plot_history(results: dict, output_dir: Path):
    fig, axes = plt.subplots(1, 2, figsize=(14, 5))
    for model_name, (hist, val_acc, val_f1) in results.items():
        if hist is None:
            continue
        axes[0].plot(hist.history["val_accuracy"], label=f"{model_name} ({val_acc:.3f})")
        axes[1].plot(hist.history["val_loss"],     label=model_name)
    axes[0].set_title("Validation Accuracy"); axes[0].legend(); axes[0].set_xlabel("Epoch")
    axes[1].set_title("Validation Loss");     axes[1].legend(); axes[1].set_xlabel("Epoch")
    plt.tight_layout()
    fig.savefig(output_dir / "training_history.png", dpi=120)
    plt.close(fig)


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Phase 4: Classification")
    parser.add_argument("--data_dir",    required=True)
    parser.add_argument("--output_dir",  default="models")
    parser.add_argument("--models",      nargs="+",
                        default=["MobileNetV2", "EfficientNetB0", "EfficientNetB3", "ResNet50"])
    parser.add_argument("--batch_size",  type=int, default=BATCH_SIZE)
    args = parser.parse_args()

    data_dir      = Path(args.data_dir)
    output_dir    = Path(args.output_dir)
    checkpoint_dir = output_dir / "checkpoints"
    output_dir.mkdir(parents=True, exist_ok=True)
    checkpoint_dir.mkdir(parents=True, exist_ok=True)

    train_ds, class_names = make_dataset(str(data_dir / "train"), args.batch_size, augment=True)
    val_ds,   _           = make_dataset(str(data_dir / "val"),   args.batch_size)
    test_ds,  _           = make_dataset(str(data_dir / "test"),  args.batch_size)
    num_classes = len(class_names)

    print(f"Classes ({num_classes}): {class_names}")
    with open(output_dir / "class_names.json", "w") as f:
        json.dump(class_names, f)

    best_model_name  = None
    best_model       = None
    best_val_acc     = 0.0
    results          = {}

    for model_name in args.models:
        try:
            model, val_acc, history = train_model(model_name, train_ds, val_ds,
                                                   num_classes, checkpoint_dir)
            test_acc, test_f1 = evaluate_model(model, test_ds, class_names,
                                               output_dir, model_name)
            results[model_name] = (history, val_acc, test_f1)

            # Select best by combined score
            score = val_acc * 0.5 + test_f1 * 0.5
            if score > best_val_acc:
                best_val_acc    = score
                best_model_name = model_name
                best_model      = model

        except Exception as e:
            print(f"[ERROR] {model_name} failed: {e}")
            results[model_name] = (None, 0.0, 0.0)

    plot_history(results, output_dir)

    if best_model is not None:
        print(f"\n{'='*60}")
        print(f"  BEST MODEL: {best_model_name} (score={best_val_acc:.4f})")
        print(f"{'='*60}")
        best_model.save(str(output_dir / "best_model.keras"))
        print(f"Saved: {output_dir}/best_model.keras")

    comparison = {name: {"val_acc": float(v), "test_f1": float(f)}
                  for name, (_, v, f) in results.items()}
    comparison["winner"] = best_model_name
    with open(output_dir / "model_comparison.json", "w") as f:
        json.dump(comparison, f, indent=2)


if __name__ == "__main__":
    main()
