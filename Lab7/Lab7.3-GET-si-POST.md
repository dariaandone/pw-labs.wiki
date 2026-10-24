# 3. GET și POST

> [!IMPORTANT]
> **Lucru manual.** Fără AI.

**Obiectiv:** comparați cele două metode de trimitere a unui formular, vedeți unde ajung datele în fiecare caz și alegeți metoda potrivită.

## 1. Unde ajung datele trimise cu GET

Formularul vostru folosește acum `method="get"`. Completați o rezervare cu un nume și un telefon inventate și trimiteți-o. Apoi căutați aceste date în trei locuri:

1. bara de adrese a browserului;
2. istoricul browserului (**Ctrl+H**);
3. jurnalul serverului:

```bash
sudo tail -n 3 /var/log/nginx/access.log
```

> **Întrebare:** cine are acces la jurnalul unui server real? Cât timp se păstrează jurnalele? E în regulă ca numărul de telefon al unui client să ajungă acolo?

Cu GET, datele fac parte din **adresă**. Tot ce se întâmplă cu adresa se întâmplă și cu datele: rămâne în istoric, în jurnale, în linkurile copiate și trimise altcuiva. În plus, o adresă are o lungime limitată.

## 2. Trimiteți cu POST

În `rezervare.html`, schimbați metoda:

```html
<form action="multumim.html" method="post">
```

**Predicție:** ce se va întâmpla când trimiteți formularul?

Completați și trimiteți.

<details>
<summary>Ce se întâmplă</summary>

Nginx răspunde cu `405 Not Allowed`. Un server static știe doar să trimită fișiere. Cu GET, el a ignorat datele de după `?` și a trimis `multumim.html`. Cu POST, cererea spune explicit „am trimis date pentru prelucrare”, iar Nginx nu are cum să le prelucreze, așa că refuză.

Ați văzut același cod în [Laboratorul 3](Lab3/Lab3.5-Server-static), cu `curl`.

</details>

## 3. Unde sunt datele trimise cu POST?

Uitați-vă din nou în cele trei locuri de la pasul 1: adresa, istoricul și jurnalul. Datele nu mai apar în niciunul.

Ele sunt în **corpul** cererii, după antete. Le vedeți în DevTools → **Network**: dați clic pe cererea `multumim.html` (cea cu `405`) și deschideți fila **Payload**.

Sau cu `curl`:

```bash
curl -v -d "nume=Ana&telefon=0722123456" localhost/multumim.html
```

Opțiunea `-d` trimite date, deci `curl` folosește singur metoda POST. În cererea afișată (liniile cu `>`) căutați:

* `Content-Type: application/x-www-form-urlencoded`: anunță serverul că urmează date de formular;
* `Content-Length: 27`: lungimea datelor. Numărați caracterele din `nume=Ana&telefon=0722123456`;
* `} [27 bytes data]`: momentul în care `curl` trimite datele, imediat după antete.

> [!NOTE]
> POST nu înseamnă „secret”. Datele din corpul cererii circulă la fel de vizibil ca adresa, dacă nu folosiți HTTPS. Cu HTTPS, ca în [Laboratorul 3](Lab3/Lab3.3-HTTPS), sunt criptate și adresa, și corpul, dar adresa tot ajunge în istoric și în jurnalele serverului.

## 4. Când folosiți fiecare metodă

| Folosiți GET când... | Folosiți POST când... |
| -------------------- | --------------------- |
| cereți ceva: o căutare, un filtru, o pagină de rezultate | trimiteți ceva care **schimbă** ceva: o rezervare, o comandă, un cont nou |
| e util ca adresa să poată fi salvată sau trimisă altcuiva | datele sunt personale sau lungi |
| repetarea cererii nu are efecte | repetarea cererii ar dubla efectul (două rezervări) |

> **Întrebare:** după ce trimiteți un formular POST, apăsați F5. Ce vă întreabă browserul? De ce?

Pentru rezervare, metoda corectă e POST. Lăsați `method="post"`. Până în laboratorul de PHP, formularul va primi `405` la trimitere: e normal, încă nu există programul care primește datele.

## 5. Legătura cu laboratorul următor

```text
Browser ──── POST nume=Ana&telefon=... ────► Nginx ──► ???
                                                        │
                       în laboratorul de PHP:           ▼
                       un program care citește datele, le verifică
                       și salvează rezervarea
```

Tot ce ați construit până acum (formularul, câmpurile cu `name`, metoda POST) rămâne neschimbat. Se schimbă doar `action`, care va duce la un program, nu la un fișier HTML.

## Checkpoint

* Unde se află datele trimise cu GET? Dar cele trimise cu POST?
* De ce primiți `405` când trimiteți formularul cu POST?
* Ce metodă folosiți pentru o căutare în meniu? Dar pentru o rezervare? De ce?
* Ascunde POST datele de cineva care interceptează traficul?

**Pasul următor:** [4. Stil pentru formulare](Lab7/Lab7.4-Stil-formulare)
