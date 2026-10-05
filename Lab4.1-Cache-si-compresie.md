# 1. Cache și compresie

**Obiectiv:** reduceți datele trimise de server, evitând retrimiterea fișierelor neschimbate și comprimând fișierele text.

Un site rapid nu înseamnă doar un server rapid. La fel de important este **cât** trimite serverul. În această secțiune veți vedea două metode prin care serverul trimite mai puțin.

## 1. Fișierul s-a schimbat?

Cereți antetele paginii principale:

```bash
curl -I localhost
```

Căutați două antete:

```text
Last-Modified: Mon, 12 Oct 2026 10:48:08 GMT
ETag: "6ac38068-1c"
```

| Antet           | Ce înseamnă                                                  |
| --------------- | ------------------------------------------------------------ |
| `Last-Modified` | Data ultimei modificări a fișierului                         |
| `ETag`          | O „amprentă” a fișierului, care se schimbă când se schimbă el |

Browserul ține minte aceste valori. La următoarea cerere, le trimite înapoi și întreabă: „s-a schimbat ceva de atunci?”

## 2. Puneți întrebarea și voi

Copiați valoarea `ETag` din răspunsul vostru, **cu ghilimele**, și trimiteți-o în antetul `If-None-Match`:

```bash
curl -I -H 'If-None-Match: "6ac38068-1c"' localhost
```

```text
HTTP/1.1 304 Not Modified
```

`304` înseamnă: „nu s-a schimbat nimic, folosiți ce aveți deja”. Răspunsul nu conține pagina, doar antetele.

Modificați acum pagina (de exemplu, adăugați un cuvânt în `/var/www/html/index.html`) și repetați exact aceeași comandă.

Primiți `200` și un `ETag` nou.

## 3. Vedeți același lucru în browser

Deschideți `http://IP:PORT_SITE` și apăsați **F12** pentru instrumentele de dezvoltare. Alegeți fila **Network** (Rețea).

Reîncărcați pagina cu **F5**. În coloana **Status** apare `304` pentru pagină.

Reîncărcați acum cu **Ctrl + F5**. Toate răspunsurile sunt `200`: browserul a cerut totul de la zero, fără să trimită `If-None-Match`.

## 4. Nici măcar nu mai întreba

Un `304` tot înseamnă o cerere și un răspuns. Pentru fișierele care se schimbă rar, cum sunt stilurile și imaginile, serverul îi poate spune browserului: „păstrează fișierul o oră și nu mă mai întreba”.

Creați un fișier de stil:

```bash
sudo mkdir -p /var/www/html/stil
echo 'body { font-family: sans-serif; }' | sudo tee /var/www/html/stil/stil.css
```

În `/etc/nginx/sites-available/default`, adăugați un bloc nou:

```nginx
	location /stil/ {
		expires 1h;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/stil/stil.css
```

Au apărut două antete noi:

```text
Expires: Mon, 12 Oct 2026 11:54:29 GMT
Cache-Control: max-age=3600
```

`max-age=3600` înseamnă că, timp de 3600 de secunde, browserul folosește copia lui fără să mai contacteze serverul.

> **Întrebare:** Ați modificat `stil.css` și ați schimbat culoarea fundalului. Un vizitator care a accesat site-ul acum 10 minute ce culoare vede? Cum ar putea afla cel care a creat site-ul că vizitatorii văd încă varianta veche?

<details>
<summary>Indiciu</summary>

Browserul vizitatorului nu știe că fișierul s-a schimbat, pentru că nu mai întreabă. Site-urile mari rezolvă problema schimbând numele fișierului la fiecare modificare, de exemplu `stil.v2.css`.

</details>

## 5. Compresia

Creați o pagină mare:

```bash
for i in $(seq 1 2000); do echo "<p>Paragraful $i: un text care se repetă.</p>"; done | sudo tee /var/www/html/mare.html > /dev/null
```

Măsurați câți octeți primiți, fără și cu compresie:

```bash
curl -s -o /dev/null -w "%{size_download}\n" localhost/mare.html
curl -s -o /dev/null -w "%{size_download}\n" -H "Accept-Encoding: gzip" localhost/mare.html
```

Cu antetul `Accept-Encoding: gzip`, clientul îi spune serverului că poate primi date comprimate. Browserele trimit acest antet la fiecare cerere.

Diferența este de zeci de ori. Textul HTML se repetă mult, iar repetițiile se comprimă foarte bine.

Verificați antetul răspunsului:

```bash
curl -I -H "Accept-Encoding: gzip" localhost/mare.html
```

```text
Content-Encoding: gzip
```

## 6. Și fișierele CSS?

Creați un fișier CSS mare și repetați măsurătoarea:

```bash
for i in $(seq 1 2000); do echo ".clasa-$i { color: #333; margin: 0 auto; }"; done | sudo tee /var/www/html/stil/mare.css > /dev/null
curl -s -o /dev/null -w "%{size_download}\n" localhost/stil/mare.css
curl -s -o /dev/null -w "%{size_download}\n" -H "Accept-Encoding: gzip" localhost/stil/mare.css
```

De data aceasta, valorile sunt identice. Nginx comprimă implicit doar paginile HTML.

Creați un fișier de configurare:

```bash
sudo nano /etc/nginx/conf.d/compresie.conf
```

cu o singură linie:

```nginx
gzip_types text/css application/javascript;
```

```bash
sudo nginx -t
sudo service nginx reload
```

Repetați măsurătoarea. Acum și CSS-ul este comprimat.

## Întrebări

1. Cine decide dacă răspunsul se comprimă: clientul, serverul sau amândoi?
2. Imaginile JPEG și PNG sunt deja comprimate. Ce credeți că s-ar întâmpla dacă le-ați comprima din nou cu gzip?
3. Care metodă economisește mai mult pentru un vizitator care revine pe site a doua zi: `ETag` sau `max-age`?

**Pasul următor:** [2. Analiza jurnalelor](Lab4.2-Analiza-jurnalelor)
