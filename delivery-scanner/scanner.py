"""Inference MobileNetV2 in the existing TrashWise FastAPI service."""
from io import BytesIO
from pathlib import Path
import sys
from threading import Lock

BASE_DIR = Path(__file__).resolve().parent.parent
IMG_SIZE = (224, 224)
CLASS_NAMES = ["cardboard", "glass", "metal", "paper", "plastic", "trash"]
CONFIDENCE_THRESHOLD = 10.0
MAX_CANDIDATES = 5
model = None
_model_lock = Lock()


def _runtime_dir():
    outer = BASE_DIR / "scanner-runtime"
    for path in (outer, outer / "scanner-runtime"):
        if (path / "trashwise_mobilenetv2_best.tflite").is_file() and (
            path / "packages" / "ai_edge_litert"
        ).is_dir():
            return path
    raise FileNotFoundError("Folder scanner-runtime atau model TFLite belum tersedia")


def load_ai_model():
    global model
    runtime = _runtime_dir()
    packages = str(runtime / "packages")
    if packages not in sys.path:
        # Keep the existing FastAPI environment's package priority unchanged.
        sys.path.append(packages)
    from ai_edge_litert.interpreter import Interpreter
    model = Interpreter(
        model_path=str(runtime / "trashwise_mobilenetv2_best.tflite"),
        num_threads=2,
    )
    try:
        model.allocate_tensors()
    except Exception:
        model = None
        raise
    return model


def _predict_probabilities(image_bytes: bytes):
    # The LiteRT Interpreter is not thread-safe; serialize inference.
    with _model_lock:
        if model is None:
            load_ai_model()
        import numpy as np
        from PIL import Image

        image = Image.open(BytesIO(image_bytes)).convert("RGB")
        image = image.resize(IMG_SIZE, Image.Resampling.NEAREST)
        image_array = np.array(image, dtype=np.float32)
        # Equivalent to tf.keras.applications.mobilenet_v2.preprocess_input.
        image_array /= np.float32(127.5)
        image_array -= np.float32(1.0)
        image_array = np.expand_dims(image_array, axis=0)

        input_info = model.get_input_details()[0]
        output_info = model.get_output_details()[0]
        if tuple(input_info["shape"]) != (1, 224, 224, 3) or input_info["dtype"] != np.float32:
            raise RuntimeError("Input model TFLite tidak sesuai")
        model.set_tensor(input_info["index"], image_array)
        model.invoke()
        probabilities = model.get_tensor(output_info["index"])[0].copy()
        if probabilities.shape != (len(CLASS_NAMES),) or not np.isfinite(probabilities).all():
            raise RuntimeError("Output model TFLite tidak sesuai")
        return probabilities


def predict_image(image_bytes: bytes):
    probabilities = _predict_probabilities(image_bytes)
    import numpy as np
    sorted_indices = np.argsort(probabilities)[::-1]
    all_results = [
        {"label": CLASS_NAMES[int(i)], "confidence": round(float(probabilities[i] * 100), 2)}
        for i in sorted_indices
    ]
    candidates = [
        item for item in all_results if item["confidence"] >= CONFIDENCE_THRESHOLD
    ][:MAX_CANDIDATES]
    if not candidates:
        candidates = all_results[:1]
    predicted_index = int(np.argmax(probabilities))
    return {
        "label_model": CLASS_NAMES[predicted_index],
        "confidence": round(float(probabilities[predicted_index] * 100), 2),
        "candidates": candidates,
    }
