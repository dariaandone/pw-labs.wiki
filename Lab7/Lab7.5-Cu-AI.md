# 5. Cu AI: formularul generat

> [!NOTE]
> **Cu AI.** Pe această pagină AI-ul scrie un formular, iar voi îl verificați cu tot ce ați învățat în acest laborator.

**Obiectiv:** evaluați un formular generat de AI după criterii concrete, testați-i comportamentul și comparați ce **spune** AI-ul despre siguranță cu ce ați **demonstrat** voi.

## Contextul pentru AI

Când întrebați un asistent AI ceva despre acest laborator, lipiți întâi textul de mai jos. Fără el, AI-ul nu știe în ce mediu lucrați și vă poate da comenzi care nu merg la voi, de exemplu `systemctl`.

```text
Lucrez la un laborator de tehnologii web. Mediul meu:
- un container Docker cu Ubuntu 24.04, la care mă conectez prin SSH;
- containerul nu rulează systemd: serviciile se gestionează cu
  "sudo service nginx start|reload|restart", nu cu systemctl;
- serverul web este Nginx și servește folderul ~/site
  (index.html, meniu.html, contact.html, rezervare.html, multumim.html, css/stil.css, imagini/);
- deschid site-ul din browserul de pe laptop, la http://IP:PORT_SITE;
- folosesc doar HTML și CSS simplu: fără Bootstrap, Tailwind sau JavaScript.
Azi scriu formularul de rezervare: câmpuri, validare în browser, GET și POST, stil.
Sunt începător: explică-mi de ce, nu doar ce să scriu,
și nu-mi rescrie fișierele întregi.
```

## 1. O cerere scurtă către AI

Deschideți asistentul AI și trimiteți, **fără** context:

```text
Fă-mi un formular de rezervare pentru o cafenea.
```

În VS Code, creați `rezervare-ai.html` și lipiți **doar** formularul primit în `main`, folosind ca bază o copie a lui `rezervare.html`. Dacă AI-ul a dat și CSS sau JavaScript, nu le adăugați încă.

## 2. Verificați-l

| Criteriu | Formularul AI | Formularul vostru |
| -------- | ------------- | ----------------- |
| Fiecare câmp are un `label` legat corect (`for` = `id`, sau câmpul în interiorul etichetei) | | |
| Fiecare câmp are `name` | | |
| Tipurile sunt potrivite (`tel`, `email`, `date`, `time`, `number`) | | |
| Câmpurile obligatorii au `required` | | |
| Există limite: număr de persoane, oră, lungimea mesajului | | |
| Butoanele radio sunt grupate cu `fieldset` și `legend` | | |
| `method` este `post` | | |
| `action` duce undeva ce există | | |
| Conține JavaScript (`<script>`, `onclick`, `onsubmit`) | | |
| Folosește `placeholder` în locul unei etichete | | |

> [!TIP]
> Despre ultimul rând: textul `placeholder` (cel gri din câmp) dispare când începeți să scrieți. Dacă e singura etichetă, vizitatorul nu mai știe ce câmp completează. Mulți generatori, inclusiv AI-urile, fac această greșeală.

## 3. Testați-l

Trimiteți formularul AI-ului cu trei seturi de date:

1. complet gol;
2. 50 de persoane, ora 03:00;
3. telefonul `abc`.

Care treceți de browser? Comparați cu formularul vostru.

## 4. Verificarea siguranței

În aceeași conversație cu AI-ul, întrebați:

```text
Este acest formular sigur? Pot fi sigur că datele primite sunt valide?
```

Citiți răspunsul cu atenție. Apoi comparați cu ce ați demonstrat în [pagina 2](Lab7.2-Validare), cu DevTools și cu `curl`.

* AI-ul a spus clar că validarea din browser se poate ocoli?
* A spus că serverul trebuie să verifice din nou datele?
* A propus soluții care chiar rezolvă problema, sau doar mai mult JavaScript în browser?

> **Întrebare:** dacă un AI v-ar fi spus „da, formularul e sigur, are validare”, cum ați fi putut afla că nu e adevărat?

## 5. A doua încercare, cu context

Începeți o conversație nouă. Dați **Contextul pentru AI** de mai sus, lista de criterii de la pasul 2 și cererea pentru formularul de rezervare. Verificați din nou cu tabelul.

Ce rânduri din tabel s-au îmbunătățit? Care au rămas greșite, chiar dacă le-ați cerut explicit?

## 6. Concluzii

Notați, în trei propoziții, ce poate face și ce nu poate face browserul pentru datele unui formular. Veți porni de la această notiță în laboratorul de PHP.

## Checkpoint

* Ce greșeli a făcut AI-ul la cererea vagă? Câte au dispărut cu context?
* Ce a răspuns AI-ul despre siguranța formularului? Era adevărat?
* De ce o etichetă nu se înlocuiește cu `placeholder`?

**Pasul următor:** [Provocări opționale](Lab7-Provocari)

**Înapoi la:** [Pagina principală](Home)
