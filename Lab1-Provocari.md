# Provocări opționale

> [!TIP]
> Aceste exerciții sunt opționale. Dacă ați terminat laboratorul principal, alegeți una sau mai multe provocări.
>
> Verificați întotdeauna rezultatul în terminal sau în browser. Puteți folosi un AI pentru explicații și indicii, dar verificați comenzile înainte de a le executa.

## 1. Creați propria pagină 404

Până acum ați văzut că Nginx returnează codul `404` atunci când o resursă nu există.

Încercați să înlocuiți pagina implicită de eroare cu una creată de voi.

Creați:

```bash
sudo nano /var/www/html/404.html
```

Adăugați un mesaj simplu, de exemplu:

```html
<h1>Pagina nu a fost găsită</h1>
<p>Această resursă nu există pe server.</p>
```

În configurația site-ului implicit, în blocul `server`, adăugați:

```nginx
error_page 404 /404.html;
```

Testați configurația:

```bash
sudo nginx -t
```

Dacă testul este reușit:

```bash
sudo service nginx reload
```

Accesați o adresă care nu există și observați pagina afișată.

**Întrebare:** ce cod HTTP primește browserul?

---

## 2. Descoperiți ce apare cel mai des în jurnal

Folosiți jurnalul Nginx:

```bash
/var/log/nginx/access.log
```

Încercați:

```bash
sudo sed -nE 's/^[^"]*"[^"]*" ([0-9]{3}) .*/\1/p' /var/log/nginx/access.log | sort | uniq -c
```

Comanda numără codurile de răspuns întâlnite în jurnal.

Apoi încercați:

```bash
sudo sed -nE 's/^[^"]*"[A-Z]+ ([^ ]+) .*/\1/p' /var/log/nginx/access.log | sort | uniq -c
```

Aceasta numără resursele solicitate.

**Provocare:** folosiți un AI pentru a vă explica pe rând ce fac `sed`, `sort`, `uniq` și caracterul `|`. Apoi verificați explicația folosind rezultatul obținut în terminal.

---

## 3. Nginx în fața unui alt server

În pagina bonus ați rulat două servere web pe porturi diferite.

Acum încercați să faceți Nginx să trimită cererile către un alt server.

Folosiți serverul Apache din pagina bonus, care ascultă pe portul 8080. Verificați că răspunde:

```bash
curl -I localhost:8080
```

În configurația site-ului implicit, adăugați:

```nginx
location /app/ {
    proxy_pass http://127.0.0.1:8080/;
}
```

Testați configurația:

```bash
sudo nginx -t
```

Dacă testul este reușit:

```bash
sudo service nginx reload
```

Accesați:

```text
http://IP:PORT_SITE/app/
```

Observați că browserul comunică cu **Nginx**, iar Nginx transmite cererea către serverul Apache care rulează pe portul `8080`.

**Întrebare:** cine primește direct cererea browserului și cine răspunde efectiv cu pagina?

> [!NOTE]
> Conceptul de reverse proxy va fi explicat în detaliu în laboratoarele următoare. Aici este suficient să observați cum funcționează.

**Înapoi la:** [Bonus: Apache](Lab1-Bonus-Apache)
