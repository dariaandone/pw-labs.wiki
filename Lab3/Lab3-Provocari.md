# Laborator 3: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, demonstrați rezultatul cu o comandă. Puteți folosi un AI pentru explicații, dar verificați comenzile înainte de a le executa.

## 1. Rafale permise

Limita din [Lab 3.4](Lab3.4-Limitarea-cererilor) respinge și utilizatori obișnuiți: o pagină reală cere deodată HTML-ul, stilurile și imaginile, adică mai multe cereri în aceeași fracțiune de secundă.

Păstrați limita de 2 cereri pe secundă, dar permiteți o **rafală scurtă** de până la 5 cereri peste limită, fără ca acestea să fie întârziate. Căutați în documentația directivei care aplică limita.

**Predicție:** din 20 de cereri trimise în rafală, câte vor trece acum? Verificați cu aceeași buclă ca în Lab 3.4.

```bash
sudo nginx -t
sudo service nginx reload
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done; echo
```

**Întrebare:** ce s-ar întâmpla cu cererile din rafală dacă ați permite rafala, dar fără opțiunea care le trimite imediat?

<details>
<summary>Soluție</summary>

În site-ul implicit, în `location /cautare/`:

```nginx
		limit_req zone=lent burst=5 nodelay;
```

`burst=5` permite până la 5 cereri peste rată. Cu `nodelay`, ele sunt servite imediat; fără `nodelay`, Nginx le pune în așteptare și le trimite mai departe în ritmul ratei (una la 500 ms), deci clientul le primește întârziat. Din 20 de cereri în rafală trec aproximativ 6 (prima plus cele 5 din rafală), restul primesc `429`.

</details>

## 2. Parola doar prin HTTPS

Zona `/admin/` e încă accesibilă prin HTTP, unde parola circulă în clar. Faceți ca orice cerere HTTP către `/admin/` să fie redirecționată permanent spre varianta HTTPS.

Atenție la port: în laborator, browserul ajunge la container prin `PORT_HTTPS`, nu prin 443. Dacă lăsați Nginx să construiască singur adresa, va scrie portul din container, iar browserul nu va ajunge nicăieri. Scrieți portul explicit în adresa de redirecționare.

Testare (așteptați `301` și un antet `Location` cu adresa HTTPS):

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/admin/
```

**Întrebare:** browserul a trimis parola înainte să fie redirecționat?

<details>
<summary>Soluție</summary>

În site-ul implicit, conținutul blocului `/admin/` devine:

```nginx
	location /admin/ {
		return 301 https://$host:PORT_HTTPS$request_uri;
	}
```

`PORT_HTTPS` se înlocuiește cu numărul vostru. `$host` conține doar numele, fără port. Browserul nu mai primește `401` pe HTTP, deci nu mai trimite parola acolo (decât dacă o ținea minte de la o vizită anterioară).

</details>

## 3. Zona de administrare doar din interior

Faceți ca `/admin/` de pe HTTPS să fie accesibilă doar de la `127.0.0.1`, pe lângă parolă. Căutați directivele `allow` și `deny`.

**Predicție:** din browser, vi se va mai cere parola? Verificați. În ce ordine verifică Nginx adresa și parola?

Testare din browser: `https://IP:PORT_HTTPS/admin/`. Din terminal, cererile vin de la `127.0.0.1`, deci adresa este acceptată și Nginx trece la parolă:

```bash
sudo nginx -t
sudo service nginx reload
curl -kI https://localhost/admin/
```

<details>
<summary>Soluție</summary>

În `https`, în `location /admin/`:

```nginx
        allow 127.0.0.1;
        deny all;
```

Din browser primiți direct `403`, fără fereastra de parolă. Nginx verifică întâi adresa. Un atacator din afară nu ajunge nici să încerce parole.

</details>

## 4. Fișierele ascunse

Multe aplicații păstrează parole în fișiere care încep cu punct, de exemplu `.env`.

```bash
echo 'PAROLA_BAZA_DE_DATE=secret' | sudo tee /var/www/html/.env
curl localhost/.env
```

Blocați accesul la **orice** fișier sau folder al cărui nume începe cu punct. Aveți nevoie de un `location` cu expresie regulată (`location ~ ...`).

Testare (după ce ați adăugat regula, ambele trebuie să dea același cod):

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/.env
curl -I localhost/.nu-exista
```

**Întrebare:** cereți `/.nu-exista`. Primiți `403` sau `404`? De ce?

La final: `sudo rm /var/www/html/.env`

<details>
<summary>Soluție</summary>

```nginx
	location ~ /\. {
		deny all;
	}
```

`~` înseamnă că după el urmează o expresie regulată. `/\.` potrivește orice cale care conține `/` urmat de punct. Și `/.nu-exista` primește `403`: regula se aplică înainte ca Nginx să caute fișierul.

</details>

## 5. Colecția de coduri

Demonstrați, fiecare cu o singură comandă `curl`, câte un răspuns `401`, `403`, `404` și `429`. Pentru fiecare, explicați într-o propoziție cine l-a generat și de ce.

Pentru al cincilea, `502 Bad Gateway`, adăugați în site-ul implicit un bloc care trimite cererile mai departe, la un server care nu există:

```nginx
	location /indisponibil/ {
		proxy_pass http://127.0.0.1:9999;
	}
```

`proxy_pass` îi spune lui Nginx să nu servească el fișierul, ci să ceară răspunsul de la alt server, aici de la portul 9999, unde nu ascultă nimeni. Cereți `/indisponibil/` și citiți jurnalul de erori. Cine a generat `502`?

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/indisponibil/
sudo tail -n 3 /var/log/nginx/error.log
```

<details>
<summary>Soluție</summary>

```bash
curl -kI https://localhost/admin/              # 401, Nginx: lipsește parola
curl -I localhost/documente/                   # 403, Nginx: folder fără index
curl -I localhost/nu-exista                    # 404, Nginx: fișierul nu există
for i in $(seq 1 5); do curl -s -o /dev/null -w "%{http_code} " localhost/cautare/; done   # 429, Nginx: limita
curl -I localhost/indisponibil/                # 502, Nginx: serverul din spate nu răspunde
```

Toate sunt generate de Nginx. La `502`, jurnalul de erori arată `connect() failed (111: Connection refused) while connecting to upstream`: Nginx funcționează, dar serverul căruia trebuia să-i trimită cererea nu există.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 4: Pregătire](Lab4.0-Pregatire)
