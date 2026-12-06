from pathlib import Path
import struct
import wave

root = Path(__file__).resolve().parent
source_path = root / "./music.wav"
output_dir = root / "./sounds"
output_dir.mkdir(parents=True, exist_ok=True)

# 文件名、开始时间、持续时间，单位：秒
segments = [
    ("clear",     0.0000, 0.7675),
    ("drop",      1.2558, 0.3546),
    ("rotate",    2.2471, 0.0807),
    ("move",      2.9088, 0.1437),
    ("start",     3.7202, 3.6224),
    ("game-over", 8.1276, 1.1437),
]

with wave.open(str(source_path), "rb") as source:
    sample_rate = source.getframerate()
    channels = source.getnchannels()

    if source.getsampwidth() != 4:
        raise ValueError("此脚本适用于当前下载的32位PCM WAV文件")

    for name, start, duration in segments:
        source.setpos(round(start * sample_rate))
        raw = source.readframes(round(duration * sample_rate))

        # 32位有符号PCM转换为16位有符号PCM
        pcm16 = b"".join(
            struct.pack("<h", sample >> 16)
            for (sample,) in struct.iter_unpack("<i", raw)
        )

        output_path = output_dir / f"{name}.wav"

        with wave.open(str(output_path), "wb") as output:
            output.setnchannels(channels)
            output.setsampwidth(2)
            output.setframerate(sample_rate)
            output.writeframes(pcm16)

        print(f"已生成：{output_path}")