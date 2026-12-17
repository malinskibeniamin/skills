"""Yield inline Markdown link destinations outside code examples."""

import re


LINK = re.compile(r'(?<!\x60)(\x60+)(?!\x60).*?(?<!\x60)\1(?!\x60)|\]\((?P<target>[^)]+)\)')
FENCE = re.compile(r'^[ \t]{0,3}(\x60{3,}|~{3,})(.*)$')


def prose_lines(text):
    """Keep original line numbers while excluding fenced examples."""
    fence = ''
    for number, line in enumerate(text.splitlines(), 1):
        marker = FENCE.match(line)
        if fence:
            if marker and marker[1].startswith(fence) and not marker[2].strip():
                fence = ''
            continue
        if marker:
            fence = marker[1]
            continue
        yield number, line


def inline_targets(text):
    for number, line in prose_lines(text):
        for link in LINK.finditer(line):
            if link['target'] is not None:
                yield number, link['target']
