"""
PHASE 8: TensorFlow Lite Conversion
Converts the best Keras model to optimized .tflite for Android deployment.
Run: python phase8_tflite_conversion.py --model models/best_model.keras
"""

import argparse
import json
import time
import numpy as np
import tensorflow as tf
from pathlib import Path


def convert_to_tflite(model_path: str, output_dir: str, data_dir: str = None):
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    print(f"[TFLite] Loading model: {model_path}")
    model = tf.keras.models.load_model(model_path)

    results = {}

    # 1. Float32 baseline
    print("\n[TFLite] Converting — Float32 (baseline)...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    tflite_float = converter.convert()
    path_f32 = output_dir / "plant_disease_float32.tflite"
    path_f32.write_bytes(tflite_float)
    results["float32"] = {"path": str(path_f32), "size_mb": path_f32.stat().st_size / 1e6}
    print(f"  Saved: {path_f32} ({results['float32']['size_mb']:.2f} MB)")

    # 2. Dynamic range quantization (DEFAULT)
    print("\n[TFLite] Converting — Dynamic Range Quantization...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_dyn = converter.convert()
    path_dyn = output_dir / "plant_disease_dynamic_quant.tflite"
    path_dyn.write_bytes(tflite_dyn)
    results["dynamic_quant"] = {"path": str(path_dyn), "size_mb": path_dyn.stat().st_size / 1e6}
    print(f"  Saved: {path_dyn} ({results['dynamic_quant']['size_mb']:.2f} MB)")

    # 3. Full integer quantization (best for mobile)
    if data_dir:
        print("\n[TFLite] Converting — Full Integer Quantization (INT8)...")
        rep_data = representative_dataset(data_dir)
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.representative_dataset = rep_data
        converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
        converter.inference_input_type  = tf.uint8
        converter.inference_output_type = tf.uint8
        try:
            tflite_int8 = converter.convert()
            path_int8 = output_dir / "plant_disease_int8.tflite"
            path_int8.write_bytes(tflite_int8)
            results["int8"] = {"path": str(path_int8), "size_mb": path_int8.stat().st_size / 1e6}
            print(f"  Saved: {path_int8} ({results['int8']['size_mb']:.2f} MB)")
        except Exception as e:
            print(f"  INT8 conversion failed: {e} — skipping")

    # 4. Float16 quantization
    print("\n[TFLite] Converting — Float16 Quantization...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    tflite_f16 = converter.convert()
    path_f16 = output_dir / "plant_disease_float16.tflite"
    path_f16.write_bytes(tflite_f16)
    results["float16"] = {"path": str(path_f16), "size_mb": path_f16.stat().st_size / 1e6}
    print(f"  Saved: {path_f16} ({results['float16']['size_mb']:.2f} MB)")

    # Benchmark all variants
    print("\n[TFLite] Benchmarking inference speed...")
    for name, info in results.items():
        try:
            latency_ms = benchmark_tflite(info["path"])
            info["avg_latency_ms"] = latency_ms
            print(f"  {name}: {latency_ms:.1f} ms/inference")
        except Exception as e:
            print(f"  {name}: benchmark failed ({e})")

    # Pick recommended model (best size/speed tradeoff)
    # Prefer dynamic_quant if available
    recommended = "dynamic_quant" if "dynamic_quant" in results else "float32"
    results["recommended"] = recommended

    # Copy recommended as the deployment model
    src = Path(results[recommended]["path"])
    dst = output_dir / "plant_disease_model.tflite"
    dst.write_bytes(src.read_bytes())
    print(f"\n[TFLite] RECOMMENDED: {recommended} → copied to {dst}")

    # Save report
    report_path = output_dir / "tflite_report.json"
    with open(report_path, "w") as f:
        json.dump(results, f, indent=2)
    print(f"[TFLite] Report: {report_path}")

    return results


def representative_dataset(data_dir: str, num_samples: int = 200):
    """Generator for calibration data (INT8 quantization)."""
    import os
    from PIL import Image

    data_path = Path(data_dir) / "val"
    images = []
    for cls_dir in data_path.iterdir():
        if cls_dir.is_dir():
            for img_path in list(cls_dir.glob("*.jpg"))[:5]:
                images.append(img_path)
        if len(images) >= num_samples:
            break

    def generator():
        for img_path in images[:num_samples]:
            img = Image.open(img_path).convert("RGB").resize((224, 224))
            arr = np.array(img, dtype=np.float32) / 255.0
            arr = np.expand_dims(arr, 0)
            yield [arr]

    return generator


def benchmark_tflite(model_path: str, n_runs: int = 50) -> float:
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    input_details  = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    input_shape = input_details[0]["shape"]
    input_dtype = input_details[0]["dtype"]
    dummy = np.random.rand(*input_shape).astype(input_dtype)

    # Warm up
    for _ in range(5):
        interpreter.set_tensor(input_details[0]["index"], dummy)
        interpreter.invoke()

    start = time.perf_counter()
    for _ in range(n_runs):
        interpreter.set_tensor(input_details[0]["index"], dummy)
        interpreter.invoke()
    elapsed = (time.perf_counter() - start) / n_runs * 1000
    return elapsed


def validate_tflite(model_path: str, test_image_path: str, class_names_path: str):
    """Run inference on a test image and print the result."""
    import json
    from PIL import Image

    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    input_details  = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    img = Image.open(test_image_path).convert("RGB").resize((224, 224))
    arr = np.array(img, dtype=np.float32) / 255.0
    arr = np.expand_dims(arr, 0)

    if input_details[0]["dtype"] == np.uint8:
        arr = (arr * 255).astype(np.uint8)

    interpreter.set_tensor(input_details[0]["index"], arr)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]["index"])[0]

    if output.dtype == np.uint8:
        output = output.astype(np.float32) / 255.0

    with open(class_names_path) as f:
        class_names = json.load(f)

    best_idx = int(np.argmax(output))
    print(f"\n[Validate] {test_image_path}")
    print(f"  Prediction : {class_names[best_idx]}")
    print(f"  Confidence : {output[best_idx]*100:.1f}%")
    for i, (name, score) in enumerate(sorted(zip(class_names, output),
                                              key=lambda x: -x[1])[:5]):
        print(f"  Top-{i+1}: {name} ({score*100:.1f}%)")


# ── Main ───────────────────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Phase 8: TFLite Conversion")
    parser.add_argument("--model",      required=True, help="Path to best_model.keras")
    parser.add_argument("--output_dir", default="tflite_output")
    parser.add_argument("--data_dir",   help="Dataset dir for INT8 calibration")
    parser.add_argument("--validate",   help="Image path to validate converted model")
    parser.add_argument("--classes",    default="models/class_names.json")
    args = parser.parse_args()

    results = convert_to_tflite(args.model, args.output_dir, args.data_dir)

    if args.validate:
        rec = results.get("recommended", "dynamic_quant")
        validate_tflite(results[rec]["path"], args.validate, args.classes)


if __name__ == "__main__":
    main()
