---
license: apache-2.0
base_model: Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice
library_name: openvino
pipeline_tag: text-to-speech
language:
  - en
  - zh
  - de
  - ja
  - ko
  - fr
  - es
  - it
  - pt
  - ru
tags:
  - openvino
  - openvino-genai
  - qwen3-tts
  - text-to-speech
  - tts
  - mixed-precision
  - int4
  - int8
  - fp16
  - intel-arc
---

# Qwen3-TTS-12Hz-1.7B-CustomVoice-int4-mixed-ov (Mixed-Precision OpenVINO IR)

This repository provides a **Mixed-Precision OpenVINO IR** conversion of `Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice`, optimized for **OpenVINO** and **OpenVINO GenAI** across **Intel CPUs, Intel Arc GPUs (integrated & discrete), and Intel Core Ultra processors**.

## Audio-Preserving Mixed-Precision Architecture

Uniform INT4/INT8 quantization of TTS models often introduces metallic or robotic artifacts because the neural vocoder loses high-frequency and phase detail. This conversion applies **selective hybrid quantization**:

* **Talker Backbone (`INT4_ASYM` + `INT8` backup):** Sensitivity-aware 4-bit weight compression (`group_size=128`, `ratio=0.9`, `WEIGHT_QUANTIZATION_ERROR`) for high throughput and low memory footprint.
* **Code Predictor (`INT8_ASYM`):** 8-bit weights for clean articulation without stuttering or sibilance artifacts.
* **Vocoder (`codec_decoder`), Speaker Encoder & Embeddings (`FP16`):** Kept completely unquantized in FP16 to preserve natural warmth and voice cloning accuracy.

### Included OpenVINO Submodels (Total Size: ~2.76 GB)

| File | Component | Precision | Size (`.bin`) |
| :--- | :--- | :--- | :--- |
| `openvino_code_predictor_embeddings.xml` | Embeddings / Projection | **FP16 (unquantized)** | 120.0 MB |
| `openvino_code_predictor_model.xml` | Acoustic Code Predictor | **INT8_ASYM (per-channel)** | 107.2 MB |
| `openvino_codec_decoder.xml` | Vocoder / Speech Decoder (full audio fidelity) | **FP16 (unquantized)** | 435.0 MB |
| `openvino_codec_encoder.xml` | Speech Tokenizer Encoder | **FP16 (unquantized)** | 209.3 MB |
| `openvino_talker_embeddings.xml` | Embeddings / Projection | **FP16 (unquantized)** | 12.0 MB |
| `openvino_talker_model.xml` | Talker LLM Backbone | **INT4_ASYM (group_size=128, ratio=0.9, INT8 backup)** | 1352.1 MB |
| `openvino_text_embeddings.xml` | Embeddings / Projection | **FP16 (unquantized)** | 593.5 MB |

## Model Variant: CustomVoice (1.7B)

Supports 9 built-in speaker profiles (`Vivian`, `Serena`, `Uncle_Fu`, `Dylan`, `Eric`, `Ryan`, `Aiden`, `Ono_Anna`, `Sohee`) as well as natural-language style and emotion control via `instruct`.

* **Supported Languages (10):** English, Chinese, German, Japanese, Korean, French, Spanish, Italian, Portuguese, Russian.
* **Audio Tokenizer:** Integrated `Qwen3-TTS-Tokenizer-12Hz` (FP16).

## Usage with OpenVINO / OpenVINO GenAI

* **Target Device:** `GPU` (Intel Arc iGPU/dGPU), `CPU`, or `AUTO`.
* **Kernel Caching:** Set `CACHE_DIR` so OpenVINO caches the compiled device kernels after the first run for near-instant startup.

~~~python
import openvino_genai as ov_genai
from optimum.intel import OVModelForTextToSpeechSeq2Seq

ov_config = {"CACHE_DIR": "./ov_cache", "INFERENCE_PRECISION_HINT": "f16"}

# Option 1: OpenVINO GenAI Pipeline
pipe = ov_genai.Text2SpeechPipeline("paloik/Qwen3-TTS-12Hz-1.7B-CustomVoice-int4-mixed-ov", device="GPU", **ov_config)

# Option 2: Optimum Intel
model = OVModelForTextToSpeechSeq2Seq.from_pretrained(
    "paloik/Qwen3-TTS-12Hz-1.7B-CustomVoice-int4-mixed-ov",
    device="GPU",
    ov_config=ov_config,
)
~~~

## License, Attribution & Responsible Use

* **Original Model:** [Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice) developed by the **Qwen Team (Alibaba Cloud)** ([Official Repository](https://github.com/QwenLM/Qwen3-TTS)).
* **License:** This OpenVINO IR derivative is distributed under the **Apache-2.0 License**, retaining all original copyright and attribution notices.
* **Modifications:** Exported to OpenVINO Intermediate Representation (IR) and quantized using NNCF Mixed-Precision weight compression (`INT4_ASYM` / `INT8_ASYM` / `FP16`).
* **Responsible Use:** Please use this text-to-speech and voice-cloning model responsibly. Do not clone or synthesize any person's voice without their explicit permission, and comply with all applicable laws regarding synthetic media.
