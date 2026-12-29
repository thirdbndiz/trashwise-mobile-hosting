"""Verify the exact packaged runtime and scanner used on hosting."""
import importlib.util
import json
from pathlib import Path
import sys

from numpy import argmax, asarray, max as npmax, abs as npabs

base = Path(__file__).resolve().parent
scanner_path = Path("staging/ai_scanner/scanner.py").resolve()
spec = importlib.util.spec_from_file_location("scanner_under_test", scanner_path)
scanner = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = scanner
spec.loader.exec_module(scanner)

references = json.loads(Path("reference-predictions.json").read_text())
report = []
for name, probabilities in references.items():
    image = (base / "test_images" / name).read_bytes()
    expected = asarray(probabilities)
    actual = scanner._predict_probabilities(image)
    max_difference = float(npmax(npabs(actual - expected)))
    original_label = scanner.CLASS_NAMES[int(argmax(expected))]
    result = scanner.predict_image(image)
    ok = original_label == result["label_model"] and max_difference <= 0.001
    row = {
        "image": name,
        "keras_label": original_label,
        "litert_label": result["label_model"],
        "max_probability_difference": max_difference,
        "pass": bool(ok),
    }
    report.append(row)
    print(row)
    if not ok:
        raise RuntimeError(f"Prediksi berbeda dari model asli: {name}")
Path("out/parity-report.json").write_text(json.dumps(report, indent=2))
print(f"All {len(report)} parity tests passed.")
