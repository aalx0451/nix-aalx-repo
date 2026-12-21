import os
from time import gmtime, strftime
from urllib.parse import quote

EXCLUDE_DIRS = {'.git', '.github'}
EXCLUDE_FILES = {'index.html', 'generate_indexes.py'}

HTML_TEMPLATE = """\
<html>
<head><title>Index of {path}</title>
<style>body {{ background-color: white; color: black; font-family: sans-serif; }} pre {{ font-family: monospace; }}</style>
</head>
<body>
<h1>Index of {path}</h1><hr><pre>
{rows}</pre><hr></body>
</html>"""


def format_row(entry, is_dir):
    suffix = '/' if is_dir else ''
    display = entry.name + suffix
    if len(display) > 50:
        display = f'{display[:47]}..>'

    stat = entry.stat()
    mtime = strftime('%d-%b-%Y %H:%M', gmtime(stat.st_mtime))
    size = '-' if is_dir else stat.st_size
    pad = ' ' * (50 - len(display))
    return f'<a href="{quote(entry.name)}{suffix}">{display}</a>{pad} {mtime} {size:>19}'


def generate(dirpath='.', url_path='/'):
    dirs, files = [], []
    with os.scandir(dirpath) as entries:
        for entry in entries:
            if entry.name.startswith('.'):
                continue
            if entry.is_dir():
                if entry.name not in EXCLUDE_DIRS:
                    dirs.append(entry)
            elif entry.name not in EXCLUDE_FILES:
                files.append(entry)

    dirs.sort(key=lambda e: e.name)
    files.sort(key=lambda e: e.name)

    rows = ['<a href="../">../</a>'] if url_path != '/' else []
    rows.extend(format_row(d, True) for d in dirs)
    rows.extend(format_row(f, False) for f in files)

    html = HTML_TEMPLATE.format(
        path=url_path,
        rows=''.join(f'{row}\n' for row in rows),
    )
    with open(os.path.join(dirpath, 'index.html'), 'w', encoding='utf-8') as out:
        out.write(html)

    for d in dirs:
        if not d.is_symlink():
            generate(d.path, f'{url_path}{d.name}/')


if __name__ == '__main__':
    generate()
