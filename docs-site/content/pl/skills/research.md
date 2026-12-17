---
description: >-
  Użyj, gdy potrzebujesz raportu, zestawienia faktów o API, notatek z lektury
  lub historii decyzji projektowych z podaniem źródeł.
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

Autoryzowanych agentów badawczych uruchamiaj ze świeżym oknem kontekstu i wskaźnikami do źródeł oraz zadania, zamiast kopiować rozmowę koordynatora.

Przy odtwarzaniu kontekstu lub wyjaśnianiu zachowania albo uzasadnienia przeczytaj [adaptację Poteto](https://github.com/malinskibeniamin/skills/blob/main/shared/POTETO-NATIVE.md#orientation-and-explanation).


Domyślnie prowadź badania bezpośrednio w bieżącym kontekście. Praca w tle wymaga jawnego delegowania lub użycia `/swarm`.

1. Prześledź każde twierdzenie do **źródeł pierwotnych**: oficjalnej dokumentacji, kodu źródłowego, specyfikacji i własnych API dostawców.
2. Zapisz ustalenia w jednym pliku Markdown, podając źródło każdego twierdzenia; oznacz wszystko, czego nie udało się potwierdzić, i wskaż, gdzie szukano.
3. Zachowaj konwencję notatek w repozytorium: przeglądy eksploracyjne pozostają w katalogu roboczym lub pamięci; do `docs/` trafiają wyłącznie ustalenia gotowe do wykorzystania przy podejmowaniu decyzji.

## Wybór ścieżki [#routing]

- Porównanie wzorców interfejsu przed wdrożeniem -> zamiast tego wczytaj [/ui-research](https://github.com/malinskibeniamin/skills/blob/main/ui-research/SKILL.md).
- Fakt dotyczący API lub wersji potrzebny od razu -> `/read-the-damn-docs` bezpośrednio w bieżącym kontekście, bez tworzenia artefaktu.
- Dlaczego istnieje dany kod lub projekt -> przeczytaj [DESIGN-RATIONALE.md](https://github.com/malinskibeniamin/skills/blob/main/research/DESIGN-RATIONALE.md); prześledź
  historię źródła i dowody decyzji bez wymyślania intencji.
- Film -> `/video-research`; potraktuj transkrypcję ze znacznikami czasu, OCR i klatki jako materiał źródłowy.
- Sprawdzony w wielu źródłach raport z rygorystyczną weryfikacją -> narzędzie do pogłębionych badań.
- Ta umiejętność -> ukierunkowana analiza materiałów zakończona utworzeniem pliku Markdown z cytowaniami.
