from flask import Flask, request, jsonify
from flask_cors import CORS
import numpy as np
from PIL import Image
import io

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

CLASSES = [
    "Pepper Bell Bacterial Spot", "Pepper Bell Healthy",
    "Potato Early Blight", "Potato Late Blight", "Potato Healthy",
    "Tomato Bacterial Spot", "Tomato Early Blight", "Tomato Late Blight",
    "Tomato Leaf Mold", "Tomato Septoria Leaf Spot", "Tomato Spider Mites",
    "Tomato Target Spot", "Tomato Yellow Leaf Curl Virus", "Tomato Mosaic Virus",
    "Tomato Healthy", "Tomato Powdery Mildew", "Tomato Anthracnose",
]

# ── Indices per plant type ──────────────────────────────────────────────────
PLANT_CLASS_INDICES = {
    "pepper": [0, 1],
    "potato": [2, 3, 4],
    "tomato": [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
}

RECOMMENDATIONS = {
    "Pepper Bell Bacterial Spot": "Remove infected leaves immediately. Apply copper-based bactericide. Avoid overhead watering.",
    "Pepper Bell Healthy": "Your plant looks healthy! Keep watering regularly and ensure adequate sunlight.",
    "Potato Early Blight": "Apply fungicide (chlorothalonil or mancozeb). Remove affected leaves. Ensure proper spacing.",
    "Potato Late Blight": "Apply fungicide immediately (metalaxyl). Remove and destroy all infected plant material.",
    "Potato Healthy": "Plant is healthy! Maintain consistent watering and watch for early signs of disease.",
    "Tomato Bacterial Spot": "Use copper-based bactericide spray. Remove infected foliage. Avoid wetting leaves.",
    "Tomato Early Blight": "Apply fungicide (chlorothalonil). Remove lower infected leaves. Mulch around base.",
    "Tomato Late Blight": "Apply fungicide immediately. Destroy severely infected plants to prevent spread.",
    "Tomato Leaf Mold": "Improve ventilation and reduce humidity. Apply fungicide if severe.",
    "Tomato Septoria Leaf Spot": "Remove infected leaves. Apply fungicide. Avoid overhead watering.",
    "Tomato Spider Mites": "Spray with miticide or neem oil. Increase humidity around plant.",
    "Tomato Target Spot": "Apply fungicide containing azoxystrobin. Remove infected leaves promptly.",
    "Tomato Yellow Leaf Curl Virus": "No cure — remove infected plants. Control whitefly population with insecticide.",
    "Tomato Mosaic Virus": "Remove and destroy infected plants immediately. Disinfect all tools.",
    "Tomato Healthy": "Your tomato plant is healthy! Continue regular watering and monitoring.",
    "Tomato Powdery Mildew": "Apply sulfur-based fungicide or neem oil. Improve air circulation.",
    "Tomato Anthracnose": "Apply fungicide (chlorothalonil). Harvest ripe fruit promptly. Avoid wetting fruit.",
}

MIN_CONFIDENCE = 45.0   # below this → low confidence warning

print("Loading TFLite model...")
interpreter = tflite.Interpreter(model_path="../assets/models/plant_disease_model.tflite")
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
    if any(k in name for k in ["pepper", "فلفل"]):
        return "pepper"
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
        image       = image.resize((128, 128))
        image_array = np.array(image, dtype=np.float32) / 255.0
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
    app.run(debug=True, host="0.0.0.0", port=5000)
