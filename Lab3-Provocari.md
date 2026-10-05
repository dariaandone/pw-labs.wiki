# Laborator 3: Provocări opționale

> [!TIP]
> Aceste exerciții sunt opționale. Dacă ați terminat laboratorul principal, alegeți una sau mai multe provocări.
>
> Verificați întotdeauna rezultatul în terminal sau în browser. Puteți folosi un AI pentru explicații și indicii, dar verificați comenzile înainte de a le executa.

## 1. Parola doar prin HTTPS

Zona `/admin/` este încă accesibilă și prin HTTP, unde parola circulă în clar. Trimiteți automat vizitatorii spre varianta HTTPS.

În `/etc/nginx/sites-available/default`, înlocuiți conținutul blocului `location /admin/` cu:

```nginx
	location /admin/ {
		return 301 https://$host:PORT_HTTPS$request_uri;
	}
```

Înlocuiți `PORT_HTTPS` cu **numărul** portului vostru.

Testați configurația, aplicați și accesați `http://IP:PORT_SITE/admin/` din browser.

**Întrebări:**

* Pe un server obișnuit, regula ar fi `return 301 https://$host$request_uri;`, fără port. De ce în laborator trebuie scris portul? (Revedeți [Probleme frecvente](Probleme-frecvente#lab-2), problema cu `/apache`.)
* Browserul a trimis parola înainte să fie redirecționat?

---

## 2. Zona de administrare doar din interior

Pe lângă parolă, puteți restricționa zona `/admin/` și după adresa clientului.

În `/etc/nginx/sites-available/https`, în blocul `location /admin/`, adăugați la început:

```nginx
        allow 127.0.0.1;
        deny all;
```

Testați configurația și aplicați.

Comparați:

```bash
curl -k -u admin:PAROLA https://localhost/admin/
```

cu accesarea `https://IP:PORT_HTTPS/admin/` din browser.

**Întrebări:**

* Ce cod primiți din browser? Vi se mai cere parola?
* În ce ordine verifică Nginx adresa și parola?

<details>
<summary>Verificați-vă răspunsul</summary>

Nginx verifică întâi adresa. Dacă adresa nu este permisă, răspunde imediat cu `403`, fără să mai ceară parola. Un atacator din afară nu ajunge nici măcar să încerce parole.

</details>

---

## 3. Fișierele ascunse

Multe aplicații păstrează parole și chei în fișiere ale căror nume încep cu punct, de exemplu `.env`. Dacă un astfel de fișier ajunge în folderul site-ului, poate fi descărcat.

Creați unul:

```bash
echo 'PAROLA_BAZA_DE_DATE=secret' | sudo tee /var/www/html/.env
curl localhost/.env
```

Blocați accesul la toate fișierele care încep cu punct, adăugând în site-ul implicit:

```nginx
	location ~ /\. {
		deny all;
	}
```

Testați configurația, aplicați și cereți din nou fișierul.

**Întrebări:**

* Ce cod primiți acum?
* Ce înseamnă `~` după `location`? Căutați „nginx location regex”.

La final, ștergeți fișierul:

```bash
sudo rm /var/www/html/.env
```

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 4: Cache și compresie](Lab4.1-Cache-si-compresie)
