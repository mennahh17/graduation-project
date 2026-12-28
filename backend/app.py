from flask import Flask, request, jsonify
from flask_cors import CORS
import numpy as np
from PIL import Image
import io
import os
from pathlib import Path

try:
    from ai_edge_litert.interpreter import Interpreter as _Interpreter
    class _TFLiteModule:
        Interpreter = _Interpreter
    tflite = _TFLiteModule()
except ImportError:
    try:
        import tflite_runtime.interpreter as tflite
    except ImportError:
        import tensorflow as tf
        tflite = tf.lite

app = Flask(__name__)
CORS(app)

# Same order as the model output and lib/.../plant_classifier.dart
CLASSES = [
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

PLANT_CLASS_INDICES = {
    "apple": list(range(0, 4)),
    "potato": list(range(4, 7)),
    "tomato": list(range(7, 17)),
}

RECOMMENDATIONS = {
    "Apple Scab": "Remove infected leaves and fruit. Apply fungicide (captan or myclobutanil) at bud break. Rake and dispose of fallen leaves to reduce overwintering spores.",
    "Apple Black Rot": "Prune and destroy infected branches and mummified fruit. Apply fungicide (captan). Improve air circulation by pruning canopy.",
    "Apple Cedar Apple Rust": "Apply fungicide (myclobutanil or trifloxystrobin) when orange galls appear on cedars nearby. Remove nearby cedar trees if possible.",
    "Apple Healthy": "Your apple tree looks healthy! Keep watering consistently, fertilize in spring, and monitor regularly for early signs of disease.",
    "Potato Early Blight": "Apply fungicide (chlorothalonil or mancozeb). Remove affected leaves promptly. Rotate crops annually.",
    "Potato Late Blight": "Apply fungicide immediately (metalaxyl or cymoxanil). Remove and destroy all infected plant material. Do not compost.",
    "Potato Healthy": "Your potato plant is healthy! Maintain consistent watering, hill soil around stems, and watch for early disease signs.",
    "Tomato Bacterial Spot": "Use copper-based bactericide spray. Remove infected foliage. Avoid overhead watering and wetting leaves.",
    "Tomato Early Blight": "Apply fungicide (chlorothalonil). Remove lower infected leaves. Mulch around the base to reduce soil splash.",
    "Tomato Late Blight": "Apply fungicide immediately (metalaxyl). Destroy severely infected plants to prevent spread to others.",
    "Tomato Leaf Mold": "Improve ventilation and reduce humidity. Apply fungicide (chlorothalonil) if severe. Avoid overhead watering.",
    "Tomato Septoria Leaf Spot": "Remove infected leaves immediately. Apply fungicide (mancozeb). Avoid overhead watering.",
    "Tomato Spider Mites": "Spray plants with a strong stream of water to dislodge mites. Apply neem oil or insecticidal soap. Increase humidity around plants.",
    "Tomato Target Spot": "Apply fungicide containing azoxystrobin. Remove infected leaves promptly. Ensure good air circulation.",
    "Tomato Yellow Leaf Curl Virus": "No cure — remove and destroy infected plants immediately. Control whitefly population with insecticide or yellow sticky traps.",
    "Tomato Mosaic Virus": "Remove and destroy infected plants immediately. Disinfect all tools with bleach solution. Control aphid populations.",
    "Tomato Healthy": "Your tomato plant is healthy! Continue regular watering, stake tall stems, and monitor regularly.",
}

MIN_CONFIDENCE = 45.0   # below this → low confidence warning

MODEL_PATH = Path(__file__).resolve().parent.parent / "assets/models/plant_disease_model.tflite"
INPUT_SIZE = 224

print("Loading TFLite model...")
interpreter = tflite.Interpreter(model_path=str(MODEL_PATH))
interpreter.allocate_tensors()
input_details  = interpreter.get_input_details()
output_details = interpreter.get_output_details()
print("Model loaded OK!")


def detect_plant_type(plant_name: str) -> str | None:
    """Detect plant type from the plant name sent by the app."""
    name = plant_name.lower()
    if any(k in name for k in ["potato", "بطاطس", "بطاطا"]):
        return "potato"
    if any(k in name for k in ["tomato", "طماطم", "بندورة"]):
        return "tomato"
    if any(k in name for k in ["apple", "تفاح"]):
        return "apple"
    return None


@app.route("/", methods=["GET"])
def home():
    return jsonify({"status": "PlantX AI API is running"})


@app.route("/diagnose", methods=["POST"])
def diagnose():
    try:
        if "image" not in request.files:
            return jsonify({"error": "No image provided"}), 400

        file       = request.files["image"]
        plant_name = request.form.get("plant_name", "")   # optional hint from app

        image       = Image.open(io.BytesIO(file.read())).convert("RGB")
        image       = image.resize((INPUT_SIZE, INPUT_SIZE))
        image_array = np.array(image, dtype=np.float32)  # the model rescales internally
        image_array = np.expand_dims(image_array, axis=0)

        interpreter.set_tensor(input_details[0]["index"], image_array)
        interpreter.invoke()
        predictions = interpreter.get_tensor(output_details[0]["index"])[0]

        # ── Plant-type filtering ─────────────────────────────────────────────
        plant_type   = detect_plant_type(plant_name)
        allowed_idxs = PLANT_CLASS_INDICES.get(plant_type, list(range(len(CLASSES))))

        # Build masked predictions (only allowed classes count)
        masked = np.full(len(CLASSES), -1.0)
        for i in allowed_idxs:
            masked[i] = predictions[i]

        predicted_index = int(np.argmax(masked))
        raw_confidence  = float(predictions[predicted_index]) * 100

        # ── Debug log ────────────────────────────────────────────────────────
        print(f"\n--- Prediction (plant_name='{plant_name}', type='{plant_type}') ---")
        for i in allowed_idxs:
            print(f"  [{i:2d}] {CLASSES[i]}: {predictions[i]*100:.1f}%")
        print(f"  => {CLASSES[predicted_index]}  ({raw_confidence:.1f}%)\n")

        # ── Low-confidence guard ─────────────────────────────────────────────
        if raw_confidence < MIN_CONFIDENCE:
            return jsonify({
                "disease":        "Uncertain",
                "confidence":     round(raw_confidence, 2),
                "status":         "Uncertain",
                "recommendation": "Image quality is too low or plant type is unclear. "
                                  "Please retake the photo in good lighting, close-up on a leaf.",
            })

        disease = CLASSES[predicted_index]

        return jsonify({
            "disease":        disease,
            "confidence":     round(raw_confidence, 2),
            "status":         "Healthy" if "healthy" in disease.lower() else "Needs attention",
            "recommendation": RECOMMENDATIONS.get(disease, "Consult a plant care specialist."),
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=os.getenv("FLASK_DEBUG") == "1", host="0.0.0.0", port=5000)
