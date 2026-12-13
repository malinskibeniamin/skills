#!/usr/bin/env python3
"""Check hosted PR evidence and explicit UI packaging declarations, not semantic truth."""

import re
import sys
from urllib.parse import urlsplit


# Preserve the position of a diagram without exposing its contents as prose.
DIAGRAM = "\0"


def visible_body(body: str) -> tuple[str, str]:
    body = body.replace(DIAGRAM, "")
    body = re.sub(r"<!--.*?(?:-->|\Z)", "", body.replace("\r\n", "\n").replace("\r", "\n"), flags=re.S)
    # Ignore examples inside non-Mermaid fences and incomplete diagram fences.
    fence = re.compile(r"^ {0,3}(`{3,}|~{3,})([^\n]*)\n", re.M)
    prose = []
    cursor = 0
    while match := fence.search(body, cursor):
        prose.append(body[cursor : match.start()])
        marker = match[1]
        close = re.search(
            rf"^ {{0,3}}{re.escape(marker[0])}{{{len(marker)},}}[ \t]*$",
            body[match.end() :],
            re.M,
        )
        if not close:
            cursor = len(body)
            break
        content = body[match.end() : match.end() + close.start()].strip()
        if match[2].strip() == "mermaid":
            content = re.sub(r"\A---\n.*?\n---(?:\n|$)", "", content, count=1, flags=re.S)
            lines = [
                line.strip()
                for line in content.splitlines()
                if line.strip() and not line.lstrip().startswith("%%")
            ]
            # Require more than a bare header; the target renderer owns syntax.
            if len(lines) > 1 or (lines and re.search(r";\s*\S", lines[0])):
                prose.append(DIAGRAM)
        cursor = match.end() + close.end()
    prose.append(body[cursor:])
    visible = re.sub(r"`[^`\n]*`", "", "".join(prose))
    visible = re.sub(r"<(pre|code)\b[^>]*>.*?(?:</\1\s*>|\Z)", "", visible, flags=re.I | re.S)
    return visible, outside_details(visible)


def hosted(url: str) -> bool:
    try:
        parsed = urlsplit(url)
        host = parsed.hostname
    except ValueError:
        return False
    return bool(
        parsed.scheme == "https" and host
        and host not in {"localhost", "127.0.0.1", "::1", "0.0.0.0"}
        and not host.endswith(".localhost") and not parsed.username
    )


def outside_details(text: str) -> str:
    # A lazy .*? would expose the rest of an outer panel after a nested close.
    expanded, depth = [], 0
    for part in re.split(r"(</?details\b[^>]*>)", text, flags=re.I):
        if part.lower().startswith("<details"):
            depth += 1
        elif part.lower().startswith("</details"):
            depth = max(0, depth - 1)
        elif depth == 0:
            expanded.append(part)
    return re.sub(r"^(?: {4}|\t).*", "", "\n".join(expanded), flags=re.M)


def has_packaging(visible: str, expanded: str) -> bool:
    declarations = re.findall(r"^UI packaging: (.+)$", visible, re.M)
    if len(declarations) != 1:
        return False
    declaration = declarations[0].strip()
    # Scope and owner approval remain reviewable assertions, not machine proof.
    if re.fullmatch(r"not applicable [—-] \S.*", declaration):
        return True
    if re.fullmatch(r"waived [—-] \S.*; approval: \S.*", declaration):
        return True
    if not re.fullmatch(r"https://[^\s<>]+", declaration) or not hosted(declaration):
        return False
    path = urlsplit(declaration).path.lower()
    recording = path.endswith((".mp4", ".webm", ".mov", ".m4v")) or bool(
        re.fullmatch(r"https://github\.com/user-attachments/assets/[a-zA-Z0-9-]+", declaration)
    )
    # The receipt may be collapsed, but a reviewer should not need to hunt for
    # the player. A diagram or <img> mentioning the URL is not a recording.
    return recording and declaration in media_urls(expanded, video_only=True)


def has_visual(visible: str, expanded: str) -> bool:
    if DIAGRAM in expanded:
        return True
    # Exceptions are public assertions; the author/review owns their truth.
    if re.search(r"^Visual evidence: not applicable [—-] \S.*$", visible, re.M):
        return True
    return any(hosted(url) for url in media_urls(expanded))


def media_urls(visible: str, video_only: bool = False) -> list[str]:
    if video_only:
        # Native --attach can retain the standalone empty-alt media syntax.
        urls = re.findall(r"^!\[\]\(<?(https://[^\s)>]+)>?\)[ \t]*$", visible, re.M)
    else:
        urls = re.findall(r"!\[[^\]\n]*\]\(<?(https://[^\s)>]+)", visible)
        urls += re.findall(r'<img\b[^>]*\ssrc=[\"\'](https://[^\"\']+)', visible, re.I)
    urls += re.findall(r'<video\b[^>]*\ssrc=[\"\'](https://[^\"\']+)', visible, re.I)
    # GitHub's native video uploads render from a standalone attachment URL.
    urls += re.findall(r"^https://github\.com/user-attachments/assets/[^\s<]+$", visible, re.M)
    return urls


if __name__ == "__main__":
    visible, expanded = visible_body(sys.stdin.read())
    if not has_packaging(visible, expanded):
        sys.exit(
            "Missing PR visual evidence (draft or ready): declare 'UI packaging: <hosted recording URL>' "
            "and show the same player outside <details>. Use a standalone GitHub attachment URL, "
            "standalone ![](...) or <video src=...>. Non-UI PRs must use "
            "'UI packaging: not applicable — <concrete non-UI reason>'; an explicit owner waiver "
            "uses 'UI packaging: waived — <reason>; approval: <reference>'. "
            "Follow package-my-work/PACKAGING.md#per-pr-delivery."
        )
    if not has_visual(visible, expanded):
        sys.exit(
            "Missing PR visual evidence. Add a hosted screenshot/video or an inline "
            "architecture/sequence diagram outside <details> (inline Mermaid works). "
            "Backend/API/Protobuf/contract changes without explanatory captures need a diagram. "
            "Only out-of-scope changes may use 'Visual evidence: not applicable — <concrete reason>'. "
            "Follow excalidraw-diagram/PR-WORKFLOW.md."
        )
