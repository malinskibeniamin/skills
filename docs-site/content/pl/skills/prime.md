---
title: /prime
description: Poznaj repozytorium w nowej rozmowie lub po kompresji kontekstu. Prześledź działanie kodu, podział odpowiedzialności i decyzje projektowe.
type: skill
sidebar:
  label: /prime
---

![Diagram umiejętności /prime](/diagrams/skills/prime.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/prime.excalidraw)

Przeczytaj [zasady orientacji w kodzie](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation). Na pytania „jak?”, „gdzie?” i „dlaczego?” odpowiadaj wprost, podając źródła zamiast wprowadzenia do projektu. Aby odtworzyć kontekst wątku, wczytaj [catch-up](https://github.com/malinskibeniamin/skills/blob/main/tstack-skills/catch-up/SKILL.md). Na pytanie o stan prac odpowiedz bez podejmowania działań. Pracę wznów tylko na prośbę użytkownika i w pierwotnym zakresie.

Użycie: `/prime` lub `/prime <seed>` (przekazanie, zgłoszenie/PR/Jira, odwołanie Git, URL lub zadanie).
Przykłady: `/prime #123`, `/prime /tmp/handoff.md`.

## Przebieg [#flow]

1. Sprawdź repozytorium i zweryfikuj punkt wyjścia, zanim mu zaufasz. Nie potrzeba skryptu.
2. Przeczytaj tylko najbardziej przydatne pliki: właściwe AGENTS/CLAUDE, słownik i jego mapę, ADR-y, odnośniki, diff oraz odpowiednie testy i przeglądy.
3. Tylko na prośbę o podsumowanie na start zwróć **brief Prime**: stan, cel, zasady, indeks kodu, ryzyka, działania i dalszą lekturę.

Użyj `/agent-watchdog` do weryfikowania twierdzeń z innego uruchomienia, `/plan-arbiter` do porównania planów i `/read-the-damn-docs` do sprawdzenia aktualnych faktów zewnętrznych. Nie pokazuj trybów ani nie wklejaj całych plików; podsumuj je, podając ścieżki.
Bez punktu wyjścia: diff -> pliki -> właściciele -> dokumentacja. Aktualny `prime-current` dla tego samego repozytorium, gałęzi, HEAD i punktu wyjścia pozwala pominąć powtórkę, chyba że zmieniło się zadanie lub PR. Zobacz [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md).
