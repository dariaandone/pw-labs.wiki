# Indicii pentru Laboratorul 4

> [!TIP]
> Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

## Lab 4.1

Cache și compresie.

<details>
<summary>Indiciul 1: validarea</summary>

Cu `ETag`-ul corect primiți `304 Not Modified`, fără conținut. După modificarea fișierului, `ETag`-ul e altul, deci primiți `200` și pagina nouă. În browser, F5 trimite `If-None-Match` (vedeți `304`), iar Ctrl + F5 nu îl trimite (vedeți `200`).

</details>

<details>
<summary>Indiciul 2: `expires`</summary>

`expires` primește o durată, de exemplu `30m`, `1h`, `7d`, și se pune într-un bloc `location`.

</details>

<details>
<summary>Indiciul 3: compresia</summary>

În configurația din laborator (`nginx -T`), linia `gzip on;` este activă, dar `gzip_types` este comentată. Fără `gzip_types`, Nginx comprimă doar `text/html`, tip care este comprimat întotdeauna când gzip este activ. Directiva primește tipurile MIME: CSS este `text/css`, JavaScript este `application/javascript`.

</details>

<details>
<summary>Arată soluția completă</summary>

În site-ul implicit:

```nginx
	location /stil/ {
		expires 1h;
	}
```

`/etc/nginx/conf.d/compresie.conf`:

```nginx
gzip_types text/css application/javascript;
```

```bash
sudo nginx -t && sudo service nginx reload
curl -I localhost/stil/stil.css
curl -I -H "Accept-Encoding: gzip" localhost/stil/mare.css
```

Clientul spune ce acceptă (`Accept-Encoding`), serverul decide dacă și cum comprimă (`Content-Encoding`). Imaginile JPEG și PNG sunt deja comprimate: o nouă compresie consumă procesor și nu le micșorează aproape deloc.

Pentru vizitatorul care încă vede stilul vechi, schimbați numele fișierului la fiecare modificare (`stil.v2.css`) sau adăugați o versiune în adresă (`stil.css?v=2`). Pentru browser, este o resursă nouă, pe care nu o are în cache.

</details>

<details>
<summary>Challenge 4.1</summary>

În site-ul implicit:

```nginx
	location = /index.html {
		add_header Cache-Control "no-cache";
	}
```

`no-cache` nu înseamnă „nu păstra”, ci „păstrează, dar validează înainte de fiecare utilizare”. Dacă fișierul nu s-a schimbat, răspunsul este `304`. Pentru a interzice complet păstrarea, valoarea ar fi `no-store`.

`location = /index.html` se potrivește doar când adresa cerută este exact `/index.html`. O cerere pentru `/` primește tot `index.html` (prin directiva `index`), dar Nginx o redirecționează intern, iar cererea internă trece și ea prin acest `location`. Verificați cu `curl -I localhost/` și `curl -I localhost/index.html`.

</details>

## Lab 4.2

Analiza jurnalelor.

<details>
<summary>Indiciul 1: numărare și filtrare</summary>

Rețeta de bază este „extrage câmpul → `sort` → `uniq -c` → `sort -rn`”. Pentru a număra doar anumite linii, filtrați întâi: `awk '$NF > 1' jurnal-exemplu.log | wc -l`.

</details>

<details>
<summary>Indiciul 2: o adresă anume</summary>

`grep "ADRESA" jurnal-exemplu.log` păstrează doar liniile adresei. Combinați cu `head`, `tail` și `awk '{print $9}' | sort | uniq -c`.

</details>

<details>
<summary>Arată soluția completă: comenzile</summary>

```bash
wc -l jurnal-exemplu.log                                                    # 1
awk '{print $9}' jurnal-exemplu.log | sort | uniq -c | sort -rn             # 2
awk '$NF > 1' jurnal-exemplu.log | wc -l                                    # 3
awk '$NF > 1 {print $7}' jurnal-exemplu.log | sort | uniq -c                # 4
awk '$NF > 1 {print substr($4, 14, 2)}' jurnal-exemplu.log | sort | uniq -c # 5
grep "meniu.html" jurnal-exemplu.log | awk '{print $10}' | sort -u          # 6
awk '$9 == 404 {print $7}' jurnal-exemplu.log | sort | uniq -c | sort -rn | head -n 5   # 7
grep "logo.png" jurnal-exemplu.log | awk -F'"' '{print $4}' | sort | uniq -c            # 8
awk '{print $1}' jurnal-exemplu.log | sort | uniq -c | sort -rn | head -n 5             # 9
grep "203.0.113.99" jurnal-exemplu.log | awk '{print $9}' | sort | uniq -c              # 10
grep "203.0.113.99" jurnal-exemplu.log | tail -n 3                                      # 11
awk -F'"' '{print $6}' jurnal-exemplu.log | sort | uniq -c | sort -rn                   # 12
grep "zgrab" jurnal-exemplu.log | awk '{print $7}' | sort -u                            # 13
```

</details>

<details>
<summary>Arată soluția completă: concluziile</summary>

| Problema | Dovada | Cauza probabilă | Recomandare |
| -------- | ------ | --------------- | ----------- |
| Site lent seara | 101 cereri peste 1 s, toate pentru `/meniu.html`, toate între 19 și 21 | Pagina meniului are aproape 3 MB; la ora de vârf, transferul durează secunde | Imagini micșorate, compresie și cache (Lab 4.1) |
| Logo lipsă | 387 de `404` pentru `/imagini/logo.png`, toate venite de la `/` | Pagina principală cere o imagine care nu există pe server | Încărcarea imaginii sau corectarea adresei din pagină |
| Panou compromis | `203.0.113.99`: 310 × `401` între 02:02 și 02:08, apoi `200` cu utilizatorul `admin` la 02:09 și acces la `/admin/setari.html` | Parolă ghicită prin încercări repetate (`python-requests`) | Schimbarea imediată a parolei, acces doar din anumite adrese, limitarea cererilor (Lab 3.4 și provocarea 3 din Lab 3), doar prin HTTPS |
| Scanner | `198.51.100.66` (`zgrab`) a căutat `/.env`, `/.git/config`, `/backup.zip` și altele | Robot automat, prezent pe orice server public | Blocarea fișierelor ascunse, fără copii de siguranță în folderul site-ului (Lab 3.1, provocarea 4) |

Ora de vârf a jurnalului e seara (19–20), dar ora `02` e pe locul trei, numai din cauza atacului.

</details>

<details>
<summary>Challenge 4.2</summary>

`/etc/nginx/conf.d/jurnal.conf` (contextul `http`):

```nginx
log_format cu_timp '$remote_addr - $remote_user [$time_local] "$request" '
                   '$status $body_bytes_sent "$http_referer" "$http_user_agent" $request_time';
```

În blocul `server` al site-ului implicit:

```nginx
	access_log /var/log/nginx/access.log cu_timp;
```

Primele câmpuri reproduc formatul implicit (`combined`), deci comenzile de până acum funcționează la fel. Cele mai lente 3 cereri:

```bash
sudo awk '{print $NF, $7}' /var/log/nginx/access.log | sort -rn | head -n 3
```

Liniile scrise înainte de modificare nu au timpul la final; pentru ele, `$NF` nu este un număr.

</details>

## Lab 4.3

Pentru proiect, indiciile sunt în pagina proiectului. Nu există soluție completă publicată: proiectul se evaluează prin demonstrație.

## Lab 4.4

<details>
<summary>Asocierea cerințelor cu componentele</summary>

| Cerință               | Componenta responsabilă                                                                 |
| --------------------- | --------------------------------------------------------------------------------------- |
| Fișiere statice       | Nginx (serverul web)                                                                    |
| Logică                | Serverul de aplicație                                                                   |
| Autentificare         | Serverul de aplicație, cu conturile din baza de date. Nginx poate face doar o protecție simplă (Basic, Lab 3.2), fără să știe cine e „Ana” pentru pagină |
| Date                  | Baza de date                                                                            |
| Personalizare         | Serverul de aplicație, folosind datele din baza de date                                 |

</details>
