#!/usr/bin/env python3
from pathlib import Path
import csv
import hashlib
import json
import re
import sys
import yaml

root = Path(__file__).resolve().parents[1]
assets = root / 'assets'
asset_roots = [assets, *(root / 'packages').glob('*/assets')]
image_extensions = {'.png', '.jpg', '.jpeg', '.webp', '.gif', '.svg'}
errors = []

for path in root.rglob('*'):
    if not path.is_file():
        continue
    rel = path.relative_to(root)
    if path.suffix.lower() == '.md':
        errors.append(f'Запрещён Markdown-файл: {rel}')
    if any(ord(char) > 127 for char in str(rel)):
        errors.append(f'Не-ASCII имя: {rel}')
    if any(part.lower() in {'solutions', 'examples', 'docs'} for part in rel.parts):
        errors.append(f'Запрещённый каталог: {rel}')
    if path.name == 'GeneratedPluginRegistrant.java':
        errors.append(f'Локальный/сгенерированный файл: {rel}')
    if any(part in {'.dart_tool', 'build', 'Pods'} for part in rel.parts):
        errors.append(f'Локальный каталог: {rel}')

hashes = {}
for asset_root in asset_roots:
    for path in asset_root.rglob('*'):
        if not path.is_file():
            continue
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest in hashes:
            errors.append(
                f'Дубликат: {path.relative_to(root)} = {hashes[digest]}'
            )
        else:
            hashes[digest] = path.relative_to(root)

for path in root.rglob('*'):
    if path.is_file() and path.suffix.lower() in image_extensions:
        if path.stat().st_size > 500 * 1024:
            errors.append(f'Изображение больше 500 КБ: {path.relative_to(root)}')

for config in [root / 'pubspec.yaml', root / 'analysis_options.yaml',
               root / 'build.yaml', root / 'packages/shared_ui/pubspec.yaml',
               root / '.github/workflows/resource_audit.yml']:
    if config.exists():
        try:
            yaml.safe_load(config.read_text(encoding='utf-8'))
        except yaml.YAMLError as exc:
            errors.append(f'Некорректный YAML {config.relative_to(root)}: {exc}')

pubspec = yaml.safe_load((root / 'pubspec.yaml').read_text(encoding='utf-8'))
if pubspec.get('name') != 'store':
    errors.append('Имя пакета должно быть store')

cities_file = assets / 'data/cities.csv'
if cities_file.is_file():
    try:
        with cities_file.open(encoding='utf-8-sig', newline='') as source:
            reader = csv.DictReader(source)
            expected_columns = ['city', 'region', 'latitude', 'longitude']
            if reader.fieldnames != expected_columns:
                errors.append('Неверные столбцы в assets/data/cities.csv')
            city_rows = list(reader)
        if len(city_rows) < 1100:
            errors.append(
                f'В каталоге городов {len(city_rows)} записей; требуется не менее 1100. '
                'Добавьте недостающие города в assets/data/cities.csv.'
            )
        incomplete_rows = []
        invalid_coordinates = []
        for index, city in enumerate(city_rows, start=2):
            if not all((city.get(key) or '').strip() for key in expected_columns):
                incomplete_rows.append(index)
                continue
            try:
                latitude = float(city['latitude'])
                longitude = float(city['longitude'])
                if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
                    raise ValueError('координаты вне диапазона')
            except ValueError:
                invalid_coordinates.append(index)
        if incomplete_rows:
            errors.append(
                f'Незаполнены регион или координаты в {len(incomplete_rows)} '
                f'строках (например: {incomplete_rows[:5]}).'
            )
        if invalid_coordinates:
            errors.append(
                f'Некорректные координаты в {len(invalid_coordinates)} '
                f'строках (например: {invalid_coordinates[:5]}).'
            )
    except (OSError, csv.Error) as exc:
        errors.append(f'Не удалось проверить каталог городов: {exc}')
settings_gradle = root / 'android/settings.gradle.kts'
if settings_gradle.exists() and 'rootProject.name = \"store\"' not in settings_gradle.read_text(encoding='utf-8'):
    errors.append('Имя Gradle-проекта должно быть store')
flutter = pubspec.get('flutter', {})
asset_entries = flutter.get('assets', [])
for entry in asset_entries:
    asset_path = root / entry.rstrip('/')
    if not asset_path.exists():
        errors.append(f'Нет ассета из pubspec: {entry}')

declared_asset_dirs = {
    Path(entry.rstrip('/')) for entry in asset_entries
    if entry.endswith('/')
}
font_files = {
    Path(font['asset'])
    for family in flutter.get('fonts', [])
    for font in family.get('fonts', [])
}
for asset_file in assets.rglob('*'):
    if not asset_file.is_file():
        continue
    relative_file = asset_file.relative_to(root)
    if relative_file in font_files:
        continue
    relative_parent = asset_file.parent.relative_to(root)
    if relative_parent.parts[-1:] in [('2.0x',), ('3.0x',), ('4.0x',)]:
        relative_parent = relative_parent.parent
    if relative_parent not in declared_asset_dirs:
        errors.append(
            f'Папка ассета не объявлена в pubspec.yaml: '
            f'{relative_parent.as_posix()}/'
        )

for family in flutter.get('fonts', []):
    for font in family.get('fonts', []):
        if not (root / font['asset']).is_file():
            errors.append(f"Нет шрифта из pubspec: {font['asset']}")

package_pubspec = root / 'packages/shared_ui/pubspec.yaml'
if package_pubspec.exists():
    package_config = yaml.safe_load(package_pubspec.read_text(encoding='utf-8'))
    package_flutter = package_config.get('flutter', {})
    for entry in package_flutter.get('assets', []):
        if not (root / 'packages/shared_ui' / entry).exists():
            errors.append(f'Нет ассета UI-пакета: {entry}')
    for family in package_flutter.get('fonts', []):
        for font in family.get('fonts', []):
            if not (root / 'packages/shared_ui' / font['asset']).is_file():
                errors.append(f"Нет шрифта UI-пакета: {font['asset']}")

for path in assets.rglob('*.json'):
    try:
        json.loads(path.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f'Некорректный JSON {path.relative_to(root)}: {exc}')

generated_assets = root / 'lib/gen/assets.gen.dart'
if generated_assets.exists():
    source = generated_assets.read_text(encoding='utf-8')
    for asset_path in re.findall(r"['\"](assets/[^'\"]+)['\"]", source):
        if not (root / asset_path).is_file():
            errors.append(f'Нет типизированного ассета: {asset_path}')

for variant in ['promo.png', '2.0x/promo.png', '3.0x/promo.png']:
    path = assets / 'images' / variant
    if not path.is_file():
        errors.append(f'Нет варианта плотности: {path.relative_to(root)}')

identifier_files = [
    root / 'android/app/build.gradle.kts',
    root / 'android/app/src/main/kotlin/ru/university/myapp/MainActivity.kt',
    root / 'ios/Runner.xcodeproj/project.pbxproj',
    root / 'ios/Flutter/Debug.xcconfig',
    root / 'ios/Flutter/Release.xcconfig',
]
for config in identifier_files:
    if config.exists() and 'ru.university.myapp' not in config.read_text(encoding='utf-8'):
        errors.append(f'Не совпадает идентификатор приложения: {config.relative_to(root)}')

info_plist = root / 'ios/Runner/Info.plist'
if info_plist.exists() and 'ru.university.myapp' not in info_plist.read_text(encoding='utf-8'):
    errors.append('CFBundleIdentifier не совпадает с Android applicationId')

if errors:
    print('\n'.join(errors), file=sys.stderr)
    sys.exit(1)
print('Проверка ресурсов пройдена.')
