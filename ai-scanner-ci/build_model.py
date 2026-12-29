"""Convert the user-provided Keras model; save reference predictions."""
from pathlib import Path
import json
import tempfile

import numpy as np
from PIL import Image
import tensorflow as tf

base = Path(__file__).resolve().parent
runtime = Path("staging/scanner-runtime")
runtime.mkdir(parents=True, exist_ok=True)
model = tf.keras.models.load_model(
    base / "models/trashwise_mobilenetv2_best.keras", compile=False
)
# No quantization, retraining, or class-order changes.
signature = [tf.TensorSpec([1, 224, 224, 3], tf.float32, name="image")]
with tempfile.TemporaryDirectory() as temp:
    export = str(Path(temp) / "saved_model")
    model.export(export, format="tf_saved_model", input_signature=signature)
    converter = tf.lite.TFLiteConverter.from_saved_model(export)
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
    flatbuffer = converter.convert()
(runtime / "trashwise_mobilenetv2_best.tflite").write_bytes(flatbuffer)

results = {}
for path in sorted((base / "test_images").iterdir()):
    if not path.is_file():
        continue
    image = Image.open(path).convert("RGB").resize((224, 224), Image.Resampling.NEAREST)
    array = np.array(image, dtype=np.float32)[None]
    array = tf.keras.applications.mobilenet_v2.preprocess_input(array)
    predictions = np.asarray(model(array, training=False))[0]
    if predictions.shape != (6,) or not np.isfinite(predictions).all():
        raise RuntimeError(f"Output model asli tidak valid: {path.name}")
    results[path.name] = [float(x) for x in predictions]
if not results:
    raise RuntimeError("Tidak ada gambar pengujian.")
Path("reference-predictions.json").write_text(json.dumps(results, indent=2))
print(f"Model converted: {len(flatbuffer):,} bytes; {len(results)} reference images")
