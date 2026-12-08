from pathlib import Path

PACKAGE_DIR = Path(__file__).resolve().parents[1]
PROJECT_ROOT = PACKAGE_DIR.parents[1]
MODELS_DIR = PACKAGE_DIR / "models"
SRT_PATH = PROJECT_ROOT / "titulky.srt"
ORIGINAL_SRT_PATH = PROJECT_ROOT / "original.srt"

TARGET_RATE = 16_000
WHISPER_MODEL = "large-v3"
CPU_WHISPER_MODEL = "small"
# large-v3 v INT8 pro Intel Arc. Běží v OpenVINO na sdílené paměti grafiky.
INTEL_WHISPER_REPO = "OpenVINO/whisper-large-v3-int8-ov"
NLLB_TARGET = "ces_Latn"

# Klíč = kód Whisperu, hodnota = (kód NLLB, popisek).
NLLB_SOURCES = {
    "en": ("eng_Latn", "angličtina"),
    "de": ("deu_Latn", "němčina"),
    "fr": ("fra_Latn", "francouzština"),
    "es": ("spa_Latn", "španělština"),
    "it": ("ita_Latn", "italština"),
    "pl": ("pol_Latn", "polština"),
    "zh": ("zho_Hans", "čínština"),
    "ja": ("jpn_Jpan", "japonština"),
}

# Výběr překladu v nabídce kolečka: (klíč, popisek).
# nllb = NLLB-200, všechny jazyky, nejtěžší. opus = opus-mt-en-cs, jen EN→CS, lehký pro slabší PC.
TRANSLATION_CHOICES = (
    ("nllb", "NLLB (vše)"),
    ("opus", "Lehký EN→CZ"),
)
OPUS_REPO = "Helsinki-NLP/opus-mt-en-cs"

# Výběr přepisu (Whisper) v nabídce kolečka. "auto" = podle hardwarového profilu.
WHISPER_CHOICES = ("auto", "large-v3", "small", "base", "tiny")
