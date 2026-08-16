"""
PHASE 5: Explainable AI — Grad-CAM
Generates heatmaps showing which leaf regions influenced the prediction.
Run: python phase5_gradcam.py --model models/best_model.keras --image leaf.jpg
"""

import argparse
import cv2
import json
import numpy as np
import tensorflow as tf
from pathlib import Path
from PIL import Image


IMG_SIZE = 224


def load_model_and_classes(model_path: str, classes_path: str):
    model = tf.keras.models.load_model(model_path)
    with open(classes_path) as f:
        class_names = json.load(f)
    return model, class_names


def preprocess(img_path: str) -> np.ndarray:
    img = Image.open(img_path).convert("RGB").resize((IMG_SIZE, IMG_SIZE))
    arr = np.array(img, dtype=np.float32) / 255.0
    return np.expand_dims(arr, 0)


def find_last_conv_layer(model: tf.keras.Model) -> str:
    for layer in reversed(model.layers):
        if isinstance(layer, (tf.keras.layers.Conv2D,
                               tf.keras.layers.DepthwiseConv2D)):
            return layer.name
    raise ValueError("No Conv2D layer found in model.")


def compute_gradcam(model: tf.keras.Model, img_array: np.ndarray,
                    class_idx: int, conv_layer_name: str) -> np.ndarray:
    """Returns Grad-CAM heatmap as float32 array [0,1] of shape (H, W)."""
    grad_model = tf.keras.Model(
        inputs=model.inputs,
        outputs=[model.get_layer(conv_layer_name).output, model.output],
    )
    with tf.GradientTape() as tape:
        conv_outputs, predictions = grad_model(img_array, training=False)
        loss = predictions[:, class_idx]

    grads = tape.gradient(loss, conv_outputs)
    # Global average pool the gradients over spatial dims
    pooled_grads = tf.reduce_mean(grads, axis=(0, 1, 2))
    conv_outputs = conv_outputs[0]
    heatmap = conv_outputs @ pooled_grads[..., tf.newaxis]
    heatmap = tf.squeeze(heatmap)
    heatmap = tf.nn.relu(heatmap)
    heatmap = heatmap / (tf.math.reduce_max(heatmap) + 1e-10)
    return heatmap.numpy()


def overlay_heatmap(original_img: np.ndarray, heatmap: np.ndarray,
                    alpha: float = 0.45) -> np.ndarray:
    """Overlay colorised Grad-CAM on original image. Returns uint8 RGB."""
    heatmap_uint8 = np.uint8(255 * heatmap)
    heatmap_color = cv2.applyColorMap(heatmap_uint8, cv2.COLORMAP_JET)
    heatmap_color = cv2.cvtColor(heatmap_color, cv2.COLOR_BGR2RGB)
    heatmap_resized = cv2.resize(heatmap_color, (original_img.shape[1], original_img.shape[0]))
    superimposed = (heatmap_resized * alpha + original_img * (1 - alpha)).astype(np.uint8)
    return superimposed


def run_gradcam(model_path: str, classes_path: str, image_path: str,
                output_path: str = "gradcam_output.jpg") -> dict:
    model, class_names = load_model_and_classes(model_path, classes_path)
    img_array = preprocess(image_path)

    # Predict
    preds = model.predict(img_array, verbose=0)[0]
    class_idx = int(np.argmax(preds))
    confidence = float(preds[class_idx]) * 100
    class_name = class_names[class_idx]

    # Grad-CAM
    conv_layer = find_last_conv_layer(model)
    heatmap = compute_gradcam(model, img_array, class_idx, conv_layer)

    # Load original image
    original = np.array(Image.open(image_path).convert("RGB"))
    overlay = overlay_heatmap(original, cv2.resize(heatmap, (original.shape[1], original.shape[0])))

    # Save
    Image.fromarray(overlay).save(output_path)

    result = {
        "class": class_name,
        "class_idx": class_idx,
        "confidence": confidence,
        "gradcam_saved": output_path,
        "conv_layer_used": conv_layer,
    }
    print(f"Prediction : {class_name} ({confidence:.1f}%)")
    print(f"Grad-CAM   : saved to {output_path}")
    return result


# ── Batch visualization ────────────────────────────────────────────────────────
def visualize_batch(model_path: str, classes_path: str, images_dir: str,
                    output_dir: str = "gradcam_batch"):
    import matplotlib.pyplot as plt

    model, class_names = load_model_and_classes(model_path, classes_path)
    images_dir = Path(images_dir)
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    conv_layer = find_last_conv_layer(model)
    img_paths = list(images_dir.glob("**/*.jpg")) + list(images_dir.glob("**/*.png"))

    for img_path in img_paths[:20]:  # limit to 20 for demo
        img_array = preprocess(str(img_path))
        preds = model.predict(img_array, verbose=0)[0]
        class_idx = int(np.argmax(preds))
        confidence = float(preds[class_idx]) * 100
        class_name = class_names[class_idx]

        heatmap = compute_gradcam(model, img_array, class_idx, conv_layer)
        original = np.array(Image.open(img_path).convert("RGB"))
        heatmap_resized = cv2.resize(heatmap, (original.shape[1], original.shape[0]))
        overlay = overlay_heatmap(original, heatmap_resized)

        fig, axes = plt.subplots(1, 3, figsize=(15, 5))
        axes[0].imshow(original);       axes[0].set_title("Original");      axes[0].axis("off")
        axes[1].imshow(heatmap_resized, cmap="jet"); axes[1].set_title("Grad-CAM Heatmap"); axes[1].axis("off")
        axes[2].imshow(overlay);        axes[2].set_title(f"Overlay\n{class_name} ({confidence:.1f}%)"); axes[2].axis("off")
        plt.tight_layout()
        fig.savefig(output_dir / f"{img_path.stem}_gradcam.png", dpi=100)
        plt.close(fig)

    print(f"Batch Grad-CAM saved to {output_dir}/")


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Phase 5: Grad-CAM")
    parser.add_argument("--model",   required=True, help="Path to saved .keras model")
    parser.add_argument("--classes", default="models/class_names.json")
    parser.add_argument("--image",   help="Single image path")
    parser.add_argument("--batch_dir", help="Directory of images for batch visualization")
    parser.add_argument("--output",  default="gradcam_output.jpg")
    args = parser.parse_args()

    if args.image:
        run_gradcam(args.model, args.classes, args.image, args.output)
    elif args.batch_dir:
        visualize_batch(args.model, args.classes, args.batch_dir)
    else:
        print("Provide --image or --batch_dir")


if __name__ == "__main__":
    main()
