---
description: >-
  Zapisuj raporty, zestawienia faktów o API, notatki z lektury lub historię
  decyzji projektowych z odwołaniami do źródeł pierwotnych.
related:
  - /skills/development-lifecycle
  - /skills/tdd
  - /skills/review
search:
  boost: 1
  keywords:
    - research
sidebar:
  label: /research
title: /research
type: skill
---
![Diagram umiejętności /research](/diagrams/skills/research.svg)

[Otwórz edytowalne źródło Excalidraw](/diagrams/skills/research.excalidraw)

Jeśli przed wdrożeniem chcesz porównać wzorce interfejsu, zamiast tego użyj [/ui-research](https://github.com/malinskibeniamin/skills/blob/main/ui-research/SKILL.md).

Autoryzowanych agentów badawczych uruchamiaj ze świeżym oknem kontekstu i wskaźnikami do źródeł oraz zadania, zamiast kopiować rozmowę koordynatora.

Przy odtwarzaniu kontekstu lub wyjaśnianiu zachowania albo uzasadnienia przeczytaj [adaptację Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation).

Domyślnie prowadź badania bezpośrednio w bieżącym kontekście. Praca w tle wymaga jawnego delegowania lub użycia `/swarm`.

1. Prześledź każde twierdzenie do **źródeł pierwotnych**: oficjalnej dokumentacji, kodu źródłowego, specyfikacji i własnych API dostawców.
2. Zapisz ustalenia w jednym raporcie Markdown. Podaj źródło każdego twierdzenia, wskaż luki i wyjaśnij, gdzie szukano informacji.
3. Przestrzegaj zasad repozytorium: przeglądy źródeł przechowuj w notatkach roboczych. Do `docs/` trafiają tylko ustalenia, na podstawie których można podjąć decyzję.

## Wybór ścieżki [#routing]

- Fakt dotyczący API lub wersji potrzebny od razu -> `/read-the-damn-docs` bezpośrednio w bieżącym kontekście, bez tworzenia artefaktu.
- Dlaczego istnieje dany kod lub projekt -> przeczytaj [DESIGN-RATIONALE.md](https://github.com/malinskibeniamin/skills/blob/main/research/DESIGN-RATIONALE.md); prześledź
  historię źródła i dowody decyzji bez wymyślania intencji.
- Film -> `/video-research`; potraktuj transkrypcję ze znacznikami czasu, OCR i klatki jako materiał źródłowy.
- Sprawdzony w wielu źródłach raport z rygorystyczną weryfikacją -> narzędzie do pogłębionych badań.
