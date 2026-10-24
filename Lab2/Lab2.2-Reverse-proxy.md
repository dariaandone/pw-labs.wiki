# 2. Reverse proxy

**Obiectiv:** faceți ca browserul să ajungă la Apache prin Nginx și urmăriți drumul unei cereri prin ambele servere.

## Problema

Apache rulează, dar browserul nu îl poate accesa: Docker nu expune portul lui Apache. Vreți ca vizitatorii să folosească în continuare **un singur port**, dar anumite pagini să vină de la Apache.

Un server care primește cererile și le trimite altui server se numește **reverse proxy**. Majoritatea site-urilor mari funcționează așa: un server în față, aplicațiile în spate.

```mermaid
flowchart LR
    A[Browser] --> B[Nginx :80]
    B -- /apache/ --> C[Apache :8080]
```

Până acum, un bloc `location` a servit fișiere dintr-un folder. Acum Nginx trebuie să primească cererea și să o trimită mai departe, către Apache. Directiva care face asta este `proxy_pass`, din modulul `ngx_http_proxy_module`.

## Pasul 1: blocul `location /apache/`

Deschideți configurația site-ului implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Găsiți blocul `location / { ... }`. Imediat **după** acolada lui de închidere, tot în interiorul blocului `server`, adăugați:

```nginx
	location /apache/ {
		proxy_pass http://127.0.0.1:8080;
	}
```

Atenție: adresa este scrisă **fără `/` la final**. O corectăm la pasul 3.

Salvați (`Ctrl+O`, `Enter`) și ieșiți (`Ctrl+X`).

## Pasul 2: testați și observați eroarea

Testați configurația, aplicați-o și faceți o cerere:

```bash
sudo nginx -t
sudo service nginx reload
curl -v localhost/apache/
```

Primiți o eroare `404`. Dar cine a generat-o, Nginx sau Apache?

* Citiți antetul `Server` din răspuns.
* Citiți ultimele rânduri din conținutul paginii de eroare.
* Priviți ultima linie din jurnalul Apache:

  ```bash
  sudo tail -n 1 /var/log/apache2/access.log
  ```

  Ce adresă a cerut Nginx de la Apache?

> **Întrebare:** Ce fișier a căutat Apache și de ce nu l-a găsit?

## Pasul 3: corectați adresa

Apache a primit adresa întreagă, `/apache/`, și a căutat folderul `/var/www/apache/apache/`, care nu există.

Deschideți din nou fișierul:

```bash
sudo nano /etc/nginx/sites-available/default
```

Adăugați `/` la finalul adresei din `proxy_pass`. Blocul trebuie să arate așa:

```nginx
	location /apache/ {
		proxy_pass http://127.0.0.1:8080/;
	}
```

Cu `/` la final, Nginx înlocuiește partea potrivită de `location` (`/apache/`) cu `/`, deci Apache primește `/` și servește `/var/www/apache/index.html`.

Salvați, ieșiți, apoi testați și aplicați:

```bash
sudo nginx -t
sudo service nginx reload
curl localhost/apache/
```

## Verificare

* `curl localhost/apache/` afișează `<h1>Raspuns de la Apache</h1>`.
* În browser, `http://IP:PORT_SITE/apache/` (cu `/` la final) afișează aceeași pagină.
* `sudo tail -n 1 /var/log/apache2/access.log` arată o cerere `GET /`, nu `GET /apache/`.

Dacă `nginx -t` dă eroare, verificați că blocul nou este **în interiorul** blocului `server` și că linia `proxy_pass` se termină cu `;`.

## Checkpoint

* Antetul `Server` spune `nginx`, dar pagina vine de la Apache. De ce?
* Un utilizator raportează un `404` pe `/apache/ceva`. Cum aflați dacă eroarea vine de la Nginx sau de la Apache?

**Pasul următor:** [3. Virtual hosts](Lab2/Lab2.3-Virtual-hosts)
