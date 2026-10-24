# 5. Cu AI: verificați o pagină generată

> [!NOTE]
> **Cu AI.** Pe această pagină folosiți un asistent AI, oricare doriți. Rolul vostru este de **verificator**: AI-ul scrie, voi judecați.

**Obiectiv:** citiți critic o pagină HTML generată de AI, folosind tot ce ați învățat azi, și decideți ce păstrați din ea.

## 1. Cereți pagina

Deschideți asistentul AI și trimiteți-i, într-un singur mesaj:

1. **Contextul pentru AI** din [pagina de Pregătire](Lab4.0-Pregatire);
2. cererea de mai jos;
3. tot conținutul fișierului `continut.txt`.

```text
Scrie pagina principală, în HTML, pentru cafeneaua din textul de mai jos.
Folosește doar informațiile din text.
```

În VS Code, creați fișierul `ai.html` în folderul `site` și lipiți codul primit. Deschideți-l în browser: `http://IP:PORT_SITE/ai.html`.

## 2. Verificați-o

Completați tabelul, pentru pagina AI-ului și pentru pagina voastră, `index.html`. Pentru fiecare rând, uitați-vă în cod sau în Inspect, nu doar la cum arată pagina.

| Criteriu | `ai.html` | `index.html` |
| -------- | --------- | ------------ |
| Are `<!DOCTYPE html>` și `lang="ro"` | | |
| Are `<meta charset="UTF-8">` | | |
| Are un singur `h1`, iar titlurile nu sar niveluri | | |
| Folosește `header`, `nav`, `main`, `footer` în loc de `div` | | |
| Oferta zilei e o listă `ul`, pașii de preparare o listă `ol` | | |
| Toate imaginile au `alt` potrivit | | |
| Conține **doar** informații din `continut.txt` (fără prețuri, recenzii, adrese inventate) | | |
| Conține CSS (`<style>` sau `style="..."`) sau JavaScript (`<script>`) pe care nu l-ați cerut | | |
| Conține elemente sau atribute pe care nu le cunoașteți | | |
| Validatorul [validator.w3.org](https://validator.w3.org/#validate_by_input) nu găsește erori | | |

## 3. Comparați

Răspundeți în scris, pe scurt:

1. Ce a făcut AI-ul **mai bine** decât voi? Dați un exemplu concret.
2. Ce a făcut **mai prost** sau a inventat?
3. Alegeți **un singur** lucru din `ai.html` pe care l-ați adopta în `index.html`. De ce?

> [!TIP]
> Aproape sigur, pagina AI-ului arată mai bine: probabil a adăugat CSS, deși nu i l-ați cerut. Nu vă lăsați impresionați de aspect. Întrebarea de azi nu e „care pagină arată mai bine?”, ci „care pagină e **corectă**?”.

## 4. Întrebați „de ce?”

Găsiți în `ai.html` un element sau un atribut pe care nu îl cunoașteți, de exemplu `aria-label`, `<meta name="viewport">` sau `<address>`. Cereți-i AI-ului să vi-l explice în două-trei propoziții.

Apoi **verificați** explicația pe [MDN](https://developer.mozilla.org/), documentația de referință pentru HTML și CSS: căutați elementul și comparați. A spus AI-ul ceva ce MDN nu confirmă?

## 5. Faceți curat

Ștergeți `ai.html` sau păstrați-l pentru comparație. Site-ul vostru rămâne cel scris de voi.

## Checkpoint

* Numiți o greșeală sau o invenție a AI-ului găsită azi.
* Cum ați verificat că un element HTML are rolul pe care îl descrie AI-ul?
* De ce o pagină care arată bine nu e neapărat o pagină corectă?

**Pasul următor:** [Provocări opționale](Lab4-Provocari)

**Laboratorul următor:** [Laborator 5: Pregătire](Lab5.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
