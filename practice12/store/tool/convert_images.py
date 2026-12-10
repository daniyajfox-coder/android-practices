#!/usr/bin/env python3
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
source = root / 'tool' / 'image_sources'
target = root / 'assets' / 'images'

rows = []
for index in range(1, 6):
    input_path = source / f'source_{index:02d}.png'
    output_path = target / f'converted_{index}.webp'
    with Image.open(input_path) as image:
        image.save(output_path, 'WEBP', lossless=True, method=6)
    rows.append((input_path.name, input_path.stat().st_size, output_path.stat().st_size))

for name, source_size, target_size in rows:
    reduction = (1 - target_size / source_size) * 100
    print(f'{name}: {source_size} -> {target_size} bytes ({reduction:.1f}%)')
