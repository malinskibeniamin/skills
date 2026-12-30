---
title: /ux-copy
description: Pisz lub recenzuj teksty interfejsu produktu. Używaj przy zmianie przycisków, etykiet, nagłówków, okien dialogowych, błędów, pustych stanów, powiadomień, pomocy, tłumaczeń lub terminologii.
type: skill
sidebar:
  label: /ux-copy
---
![Diagram umiejętności /ux-copy](/diagrams/skills/ux-copy.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/ux-copy.excalidraw)

Dobry tekst interfejsu pozwala przewidzieć, co zrobi każda kontrolka. Krótsza wersja, która zmienia to
przewidywanie, jest gorsza.

## Pisanie

1. Przeczytaj kod obsługujący akcję. Jeśli tekst i kod są sprzeczne, opisz, co robi kod, i zgłoś
   rozbieżność; błąd może być w kodzie.
2. Najpierw napisz teksty kontrolek. Każda etykieta nazywa to, co się stanie: „Request access”, a nie
   „Join”, gdy zgodę musi wyrazić administrator.
3. Dodaj treść tylko tam, gdzie ktoś mógłby się jeszcze pomylić, korzystając z listy
   [faktów wpływających na decyzję](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md#facts-that-change-the-decision). Dobrego tekstu nie zmieniaj.

Przeczytaj [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/REFERENCE.md), aby poznać zasady słownictwa, wielkich liter i długości oraz przykłady.
Stosuj glosariusz projektu i kanoniczne nazwy produktów; [GLOSSARY.md](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/GLOSSARY.md)
dotyczy konkretnego produktu. Przy lokalizacji i słownictwie wczytaj
[better-writing](https://github.com/malinskibeniamin/skills/blob/main/jakubkrehel-skills/better-writing/SKILL.md); zasady tej umiejętności mają pierwszeństwo.

Nie wymyślaj zachowania, uprawnień, przyczyn ani sposobów naprawy; braki zgłaszaj poza interfejsem.
Wprowadzaj tylko zamówione zmiany. Nie sugeruj zatwierdzenia przez człowieka.

## Recenzja

Czytaj zmienione teksty w kontekście. Podaj lokalizację, dokładny cytat, nazwę wzorca i poprawkę
lub usunięcie. Recenzja bez uwag wymienia przeczytane pliki i liczbę sprawdzonych odrębnych tekstów UI.
Nie twierdź na podstawie kodu źródłowego, że sprawdzono wygląd. Recenzja nie zmienia plików.

## Zakres i kontrole

Obejmuje TSX/JSX, i18n i interfejs czatu, ale nie dokumentację ani odpowiedzi. Przy prozie przeczytaj [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#writing).

Hooki: zainstaluj `ux-copy-check.sh`, `prose-style-check.sh` i `_hook-lib.sh` z `scripts/`
dla PostToolUse `Edit|Write`; sprawdź aktywację. Wyjątki wymagają uzasadnienia:
`// allow: ux-copy [reason]`, `<!-- allow: prose-style [reason] -->`.
[Oceny tonu](https://github.com/malinskibeniamin/skills/blob/main/ux-copy/evals/RUBRIC.md).
