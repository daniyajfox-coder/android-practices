from collections import defaultdict, deque
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
result = subprocess.run(
    ['flutter', 'pub', 'deps', '--json'],
    cwd=root / 'app',
    check=True,
    capture_output=True,
    text=True,
)
graph = json.loads(result.stdout)
packages = {item['name']: item for item in graph['packages']}
children = defaultdict(list)
for package in graph['packages']:
    for dependency in package.get('dependencies', []):
        if dependency in packages:
            children[package['name']].append(dependency)

roots = [name for name, package in packages.items() if package.get('kind') == 'direct']
queue = deque((name, 1, (name,)) for name in roots)
longest = 0
longest_path = ()
while queue:
    name, depth, path = queue.popleft()
    if depth > longest:
        longest = depth
        longest_path = path
    for child in children[name]:
        if child not in path:
            queue.append((child, depth + 1, path + (child,)))
print(f'Максимальная глубина графа зависимостей: {longest}')
print(' -> '.join(longest_path))
