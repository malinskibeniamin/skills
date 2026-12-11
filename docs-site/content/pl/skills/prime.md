---
title: /prime
description: Rozpocznij lub wznów pracę w repozytorium albo sprawdź postęp bez zmian. Używaj w nowej rozmowie, po kompresji kontekstu lub z /prime.
type: skill
sidebar:
  label: /prime
---

![Diagram umiejętności /prime](/diagrams/skills/prime.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/prime.excalidraw)

Aby odtworzyć kontekst i uzasadnienie, przeczytaj [Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation). Jeśli chodzi tylko o nadrobienie kontekstu, użyj [trybu tstack tylko do odczytu](https://github.com/malinskibeniamin/skills/blob/main/shared/TSTACK.md#catch-up). Zaproponuj następny krok, ale wznów pracę tylko na prośbę użytkownika.

Użycie: `/prime` lub `/prime <seed>` (przekazanie, zgłoszenie/PR/Jira, odwołanie Git, URL lub zadanie).
Przykłady: `/prime #123`, `/prime /tmp/handoff.md`.

## Przebieg [#flow]

1. Sprawdź aktualne repozytorium i potwierdź punkt wyjścia; do czasu weryfikacji traktuj go jako niezaufany. Nie potrzeba skryptu.
2. Przeczytaj tylko najbardziej przydatne pliki: właściwe AGENTS/CLAUDE, słownik i jego mapę, ADR-y, odnośniki, diff oraz odpowiednie testy i przeglądy.
3. Zwróć podsumowanie na start zatytułowane **brief Prime**: stan, cel, zasady, indeks kodu, ryzyka, działania i dalszą lekturę.

Użyj `/agent-watchdog` do weryfikowania twierdzeń z innego uruchomienia, `/plan-arbiter` do porównania planów i `/read-the-damn-docs` do sprawdzenia aktualnych faktów zewnętrznych. Nie pokazuj trybów ani nie wklejaj całych plików; podsumuj je, podając ścieżki.
Bez punktu wyjścia: diff -> pliki -> właściciele -> dokumentacja. Aktualny `prime-current` dla tego samego repozytorium, gałęzi, HEAD i punktu wyjścia pozwala pominąć powtórkę, chyba że zmieniło się zadanie lub PR. Zobacz [REFERENCE.md](https://github.com/malinskibeniamin/skills/blob/main/prime/REFERENCE.md).
