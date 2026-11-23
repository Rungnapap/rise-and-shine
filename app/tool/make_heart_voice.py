"""Records the app's English sentences with the free Kokoro voice "af_heart"
(cartoon: a little higher), Milestone 15. Runs on the computer; the phone only
plays the files.

  1. flutter test tool/voice_texts_test.dart          (cards and stories -> tool/voice/texts.json)
  2. VOICE_HARVEST=<folder> flutter test               (sentences the app says -> <folder>/said-*.txt)
  3. C:\\Users\\pongs\\kokoro-tts\\.venv\\Scripts\\python.exe tool/make_heart_voice.py <folder>

Writes assets/voice/heart/<id>.mp3 and assets/voice/heart/index.json. Only new
sentences are recorded again. The key of a sentence is made the same way as in
lib/core/recorded_voice.dart (voiceKey): lower case, letters and numbers only.
"""
import glob
import hashlib
import json
import os
import re
import sys

import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(HERE)
OUT = os.path.join(APP, 'assets', 'voice', 'heart')
VOICE = 'af_heart'
SPEED = 0.9
SEMITONES = 2.0  # "cartoon": a little higher (owner's choice 2026-11-23)
RATE = 24000
VERSION = f'{VOICE}|{SPEED}|{SEMITONES}'


def voice_key(text):
    s = text.lower().replace('\u2019', "'").replace('\u2018', "'")
    s = re.sub(r"[^a-z0-9' ]+", ' ', s)
    s = re.sub(r"(^| )'+|'+( |$)", ' ', s)
    return re.sub(r' +', ' ', s).strip()


def sentences(text):
    return [p for p in re.split(r'(?<=[.!?\u2026:])\s+', text.strip()) if p.strip()]


def arb_texts():
    arb = json.load(open(os.path.join(APP, 'lib', 'app', 'l10n', 'app_en.arb'), encoding='utf-8'))
    out = []
    for k, v in arb.items():
        if k.startswith('@') or not isinstance(v, str):
            continue
        if '{' not in v:
            out.append(v)
            continue
        # Plural/select messages: their inner texts; then the fixed parts around {placeholders}.
        inner = re.findall(r'\{([^{}]*)\}', re.sub(r'\{\w+\}', '\x00', v))
        out += [x for x in inner if x.strip() and '\x00' not in x]
        out += [x for x in re.split(r'\{[^{}]*\}|\{\w+,[^}]*\}\}', v) if x.strip()]
    return out


def collect(harvest):
    texts = json.load(open(os.path.join(HERE, 'voice', 'texts.json'), encoding='utf-8'))
    sources = arb_texts() + texts['texts']
    for f in glob.glob(os.path.join(harvest, 'said-*.txt')):
        sources += open(f, encoding='utf-8').read().splitlines()
    keys = {}
    for src in sources:
        for sent in sentences(src):
            k = voice_key(sent)
            if not re.search(r'[a-z0-9]', k):
                continue
            # A single letter alone is said as a letter ("M" -> "em").
            say = sent.strip().upper() + '.' if re.fullmatch(r'[a-z]', k) else sent.strip()
            keys.setdefault(k, say)
    return keys


def higher(audio, semitones):
    factor = 2 ** (semitones / 12)
    old = np.arange(len(audio))
    new = np.arange(0, len(audio) - 1, factor)
    return np.interp(new, old, audio).astype(np.float32)


def trim(audio, threshold=0.01, pad=int(0.04 * RATE)):
    loud = np.where(np.abs(audio) > threshold)[0]
    if len(loud) == 0:
        return audio
    return audio[max(0, loud[0] - pad): min(len(audio), loud[-1] + pad)]


def main():
    harvest = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, 'voice', 'harvest')
    os.makedirs(OUT, exist_ok=True)
    index_path = os.path.join(OUT, 'index.json')
    old = json.load(open(index_path, encoding='utf-8')).get('sentences', {}) if os.path.exists(index_path) else {}
    keys = collect(harvest)
    from kokoro import KPipeline
    pipe = KPipeline(lang_code='a')
    factor = 2 ** (SEMITONES / 12)
    index = {}
    made = 0
    for k, say in sorted(keys.items()):
        fid = hashlib.sha1(f'{VERSION}|{say}'.encode('utf-8')).hexdigest()[:12]
        path = os.path.join(OUT, f'{fid}.mp3')
        if not os.path.exists(path):
            parts = [a for _, _, a in pipe(say, voice=VOICE, speed=SPEED / factor)]
            if not parts:
                continue
            audio = np.concatenate([np.asarray(p, dtype=np.float32) for p in parts])
            audio = trim(higher(audio, SEMITONES))
            sf.write(path, audio, RATE, format='MP3', bitrate_mode='VARIABLE', compression_level=0.7)
            made += 1
            if made % 50 == 0:
                print('made', made, flush=True)
        index[k] = f'{fid}.mp3'
    # Remove recordings no longer used.
    for f in set(old.values()) - set(index.values()):
        p = os.path.join(OUT, f)
        if os.path.exists(p):
            os.remove(p)
    json.dump({'voice': VERSION, 'sentences': index}, open(index_path, 'w', encoding='utf-8'), indent=0, sort_keys=True)
    size = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT))
    print(f'{len(index)} sentences, {made} new, {size / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
