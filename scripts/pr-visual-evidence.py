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


def filled(value: str) -> bool:
    # A copied example or an empty field must not count as a reviewable claim.
    value = value.strip()
    return bool(value) and not re.fullmatch(
        r"(?:<[^>]*>|tbd|todo|n/?a|none|not applicable|\.+)[.!]?", value, re.I
    )


def has_packaging(visible: str, expanded: str) -> bool:
    declarations = re.findall(r"^UI packaging: (.+)$", visible, re.M)
    if len(declarations) != 1:
        return False
    declaration = declarations[0].strip()
    # Scope and owner approval remain reviewable assertions, not machine proof.
    if reason := re.fullmatch(r"not applicable [—-] (.+)", declaration):
        return filled(reason[1])
    if waiver := re.fullmatch(r"waived [—-] (.+); approval: (.+)", declaration):
        return filled(waiver[1]) and filled(waiver[2])
    if not re.fullmatch(r"https://[^\s<>]+", declaration) or not hosted(declaration):
        return False
    path = urlsplit(declaration).path.lower()
    recording = path.endswith((".mp4", ".webm", ".mov", ".m4v")) or bool(
        re.fullmatch(r"https://github\.com/user-attachments/assets/[a-zA-Z0-9-]+", declaration)
    )
    # The receipt may be collapsed, but a reviewer should not need to hunt for
    # the player. A diagram or <img> mentioning the URL is not a recording.
    return recording and declaration in media_urls(expanded, video_only=True)


def has_evidence(visible: str, expanded: str) -> bool:
    if DIAGRAM in expanded:
        return True
    # No behavior change: show a result, not two "not applicable" statements.
    # A text result cannot substitute for a recording or a waived UI's stills.
    if re.search(r"^UI packaging: not applicable [—-] ", visible, re.M):
        if any(filled(line) for line in re.findall(r"^Evidence: (.+)$", expanded, re.M)):
            return True
    return any(hosted(url) for url in media_urls(expanded))


def media_urls(visible: str, video_only: bool = False) -> list[str]:
    if video_only:
        # Native --attach can retain the standalone empty-alt media syntax.
        urls = re.findall(r"^!\[\]\(<?(https://[^\s)>]+)>?\)[ \t]*$", visible, re.M)
    else:
        urls = re.findall(r'(?<!\\)!\[[^\]\n]*\]\(<?(https://[^\s)>]+)>?(?:[ \t]+"[^"\n]*")?\)', visible)
        urls += re.findall(r'<img\b[^>]*\ssrc=["\'](https://[^"\'\s<>]+)["\'][^>]*>', visible, re.I)
    urls += re.findall(r'<video\b[^>]*\ssrc=["\'](https://[^"\'\s<>]+)["\'][^>]*>', visible, re.I)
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
    if not has_evidence(visible, expanded):
        sys.exit(
            "Missing PR visual evidence. Add a hosted screenshot/video or an inline "
            "architecture/sequence diagram outside <details> (inline Mermaid works). "
            "Backend/API/Protobuf/contract changes without explanatory captures need a diagram. "
            "If no behavior or contract changed, show 'Evidence: <example or observed result>' "
            "outside <details> instead. A reason alone is not evidence. "
            "Follow excalidraw-diagram/PR-WORKFLOW.md."
        )
