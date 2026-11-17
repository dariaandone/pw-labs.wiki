# 1. Permisiuni și 403

**Obiectiv:** înțelegeți de ce un server web poate refuza accesul la un fișier care există și de ce listarea conținutului unui folder poate fi periculoasă.

Codul `403 Forbidden` înseamnă că serverul a înțeles cererea, dar refuză să o îndeplinească. În această secțiune îl veți provoca voi.

## 1. Cine rulează Nginx?

```bash
ps -eo user,cmd | grep [n]ginx
```

Veți vedea un rezultat de tipul:

```text
root      nginx: master process /usr/sbin/nginx
www-data  nginx: worker process
```

Nginx are două tipuri de procese:

* **procesul principal** (`master`) rulează ca `root`, pentru că doar `root` poate ocupa porturi sub 1024, cum este 80;
* **procesele de lucru** (`worker`) rulează ca `www-data`, un utilizator fără drepturi speciale. Ele citesc fișierele și răspund la cereri.

> **Întrebare:** De ce credeți că procesele care răspund la cereri nu rulează ca `root`?

<details>
<summary>Indiciu</summary>

Dacă cineva găsește o vulnerabilitate în Nginx și preia controlul unui proces de lucru, ce ar putea face cu drepturile lui `root`? Dar cu ale lui `www-data`?

</details>

## 2. Creați un fișier pe care serverul nu îl poate citi

```bash
echo '<h1>Pagina secreta</h1>' | sudo tee /var/www/html/secret.html
sudo chmod 600 /var/www/html/secret.html
ls -l /var/www/html/secret.html
```

Rezultatul arată cam așa:

```text
-rw------- 1 root root 26 Oct 10 10:15 /var/www/html/secret.html
```

## 3. Cum se citesc permisiunile

Primele 10 caractere descriu cine ce are voie să facă:

```text
-  rw-  ---  ---
│   │    │    └── ceilalți utilizatori
│   │    └─────── grupul fișierului (root)
│   └──────────── proprietarul fișierului (root)
└──────────────── tipul: - fișier, d folder
```

| Literă | Permisiune              |
| ------ | ----------------------- |
| `r`    | citire (read)           |
| `w`    | scriere (write)         |
| `x`    | execuție (execute)      |
| `-`    | permisiunea lipsește    |

Fișierul aparține lui `root`. Utilizatorul `www-data` intră la „ceilalți”, care nu au nicio permisiune.

## 4. Cereți fișierul

```bash
curl -I localhost/secret.html
```

Răspunsul este `403 Forbidden`. Fișierul există, dar Nginx nu are voie să-l citească.

Confirmați în jurnalul de erori:

```bash
sudo tail -n 1 /var/log/nginx/error.log
```

```text
open() "/var/www/html/secret.html" failed (13: Permission denied)
```

## 5. Reparați

`chmod` primește permisiunile ca trei cifre: proprietar, grup, ceilalți. Fiecare cifră este suma `r` = 4, `w` = 2, `x` = 1. De exemplu, `600` = `rw-------`.

Alegeți permisiunile **minime** cu care `www-data` poate citi pagina, fără să o poată modifica. Aplicați-le cu `sudo chmod`, apoi verificați:

```bash
ls -l /var/www/html/secret.html
curl localhost/secret.html
```

### Ajutor

Blocați? Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

<details>
<summary>Indiciul 1: pagina secretă</summary>

`600` înseamnă `rw-------`: doar proprietarul (`root`) poate citi. `www-data` intră la „ceilalți”, care au nevoie de `r`.

</details>

<details>
<summary>Indiciul 2: fișierul care nu se mai găsește</summary>

În rezultatul lui `namei -l`, căutați folderul care nu are `x` pentru „ceilalți”. Fără `x`, `www-data` nu poate intra în folder, deci nu poate ajunge la fișier, oricare ar fi permisiunile fișierului.

</details>

<details>
<summary>Indiciul 3: 404 în loc de 403</summary>

Site-ul implicit conține `try_files $uri $uri/ =404;`. Ce face `try_files` când nu poate verifica dacă un fișier există? Comparați nivelul mesajului din jurnal (`[crit]`) cu cel de la pagina secretă (`[error]`).

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo chmod 644 /var/www/html/secret.html
sudo chmod 755 /var/www/html/rapoarte/2026
```

`644` = `rw-r--r--`, iar `755` = `rwxr-xr-x`: toată lumea poate citi și traversa, doar proprietarul poate scrie.

Pentru raport, Nginx primește `Permission denied` chiar când încearcă să verifice dacă fișierul există. Configurația implicită (`try_files $uri $uri/ =404`) tratează asta ca „nu există” și răspunde `404`. Doar jurnalul de erori (`[crit] stat() ... failed (13: Permission denied)`) arată cauza reală.

| Incident        | Cod  | Mesaj în jurnal                              |
| --------------- | ---- | -------------------------------------------- |
| Pagina secretă  | 403  | `open() ... failed (13: Permission denied)`  |
| Raportul        | 404  | `stat() ... failed (13: Permission denied)`  |
| Folderul        | 403  | `directory index of ... is forbidden`        |

`parole-vechi.txt` rămâne accesibil cu listarea dezactivată: dacă cineva îi știe sau îi ghicește numele, îl poate cere direct. Fișierele care nu sunt pentru public nu au ce căuta în folderul site-ului.

</details>

> [!TIP]
> Când vedeți `403` și nu înțelegeți de ce, uitați-vă întâi în jurnalul de erori. Mesajul `Permission denied` înseamnă aproape mereu permisiuni greșite.

## 6. Un fișier care nu se mai găsește

Un coleg a publicat un raport:

```bash
sudo mkdir -p /var/www/html/rapoarte/2026
echo '<h1>Raport anual</h1>' | sudo tee /var/www/html/rapoarte/2026/raport.html
sudo chmod 644 /var/www/html/rapoarte/2026/raport.html
sudo chmod 700 /var/www/html/rapoarte/2026
```

Vă scrie: „Am pus raportul pe site și i-am dat permisiuni de citire pentru toată lumea, dar nu se deschide.”

**Predicție:** ce cod va primi o cerere pentru `/rapoarte/2026/raport.html`?

```bash
curl -I localhost/rapoarte/2026/raport.html
```

> **Întrebare:** Fișierul poate avea permisiuni aparent corecte. Poate totuși Nginx să nu poată traversa calea către el? De ce?

**Investigație:**

1. Verificați permisiunile fișierului: `ls -l /var/www/html/rapoarte/2026/raport.html`. Sunt corecte?
2. Verificați permisiunile folderului care îl conține: `ls -ld /var/www/html/rapoarte/2026`. Opțiunea `-d` arată folderul însuși, nu conținutul lui.
3. Verificați **toate** folderele de pe drum, de la `/` până la fișier:

   ```bash
   namei -l /var/www/html/rapoarte/2026/raport.html
   ```

4. Citiți jurnalul de erori. Ce mesaj apare și cu ce nivel (`[error]`, `[crit]`)? Este același mesaj ca la pagina secretă?

Pentru un folder, `x` înseamnă dreptul de a **intra** în el (de a-l traversa). Fără `x` pe un folder de pe drum, `www-data` nu poate ajunge la fișier, oricare ar fi permisiunile fișierului.

**Rezolvare:** modificați permisiunile astfel încât `www-data` să poată ajunge la raport, fără să-i dați drept de scriere. Verificați cu `curl` și cu `namei -l`.

> **Întrebare:** de ce a răspuns Nginx cu `404`, și nu cu `403`, deși cauza este tot o permisiune? Uitați-vă la linia `try_files` din site-ul implicit.

## 7. Un folder fără pagină de index

Creați un folder cu câteva fișiere:

```bash
sudo mkdir -p /var/www/html/documente
echo 'Raport trimestrial' | sudo tee /var/www/html/documente/raport.txt
echo 'admin: parola123' | sudo tee /var/www/html/documente/parole-vechi.txt
```

Cereți folderul:

```bash
curl -I localhost/documente/
```

Din nou `403`. De data aceasta motivul este altul:

```bash
sudo tail -n 1 /var/log/nginx/error.log
```

```text
directory index of "/var/www/html/documente/" is forbidden
```

În folder nu există `index.html`, iar Nginx nu afișează implicit lista fișierelor.

## 8. Activați listarea

Deschideți configurația site-ului implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Sub celelalte blocuri `location`, adăugați:

```nginx
	location /documente/ {
		autoindex on;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
```

Accesați din browser `http://IP:PORT_SITE/documente/`.

Vedeți lista tuturor fișierelor din folder. Faceți clic pe `parole-vechi.txt`.

> **Întrebare:** Fișierul `parole-vechi.txt` nu este legat de nicio pagină. Dacă listarea folderului ar fi fost dezactivată de la început, ar fi putut totuși cineva să ajungă la el? Cum?

<details>
<summary>Răspuns</summary>

Da. Un link nu face un fișier accesibil, ci doar indică unde se află. Nginx servește orice fișier din `root` la adresa lui exactă, chiar dacă nu îl leagă nimeni. Cineva îl poate găsi:

- **ghicind numele**: unelte precum `gobuster` sau `ffuf` încearcă automat mii de nume uzuale (`parole.txt`, `backup.zip`, `.env`) și rețin adresele care răspund cu `200`;
- **din alte locuri unde apare adresa**: `robots.txt`, istoricul unui browser sau o arhivă web.

Lipsa unui link nu este o protecție. Doar permisiunile, autentificarea sau scoaterea fișierului din `root` protejează.

Listarea face lucrurile și mai simple: pe internet există motoare de căutare care indexează exact astfel de pagini. Căutarea `intitle:"Index of"` găsește mii de foldere expuse din greșeală.

</details>

## 9. Dezactivați listarea

În blocul adăugat la pasul 8, schimbați `on` în `off`:

```nginx
	location /documente/ {
		autoindex off;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
```

Verificați că `/documente/` răspunde din nou cu `403`.

## Întrebări

1. Ce diferență este între cele două situații în care ați primit `403`?
2. `parole-vechi.txt` rămâne accesibil cu listarea dezactivată, dacă cineva îi știe numele? Verificați cu `curl`.
3. Care ar fi soluția corectă pentru un fișier ca `parole-vechi.txt`?

<details>
<summary>Indiciu pentru întrebarea 3</summary>

Un fișier aflat în `/var/www/html` poate fi cerut de oricine îi ghicește numele. Fișierele care nu sunt pentru public nu au ce căuta în folderul site-ului.

</details>                     |

**Pasul următor:** [2. Autentificare](Lab3.2-Autentificare)
