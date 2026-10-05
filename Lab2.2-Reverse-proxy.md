# 2. Reverse proxy

**Obiectiv:** configurați Nginx să primească cererile din browser și să le transmită lui Apache, apoi urmăriți drumul cererii în jurnalele ambelor servere.

Un **reverse proxy** este un server care stă în fața altor servere. Clientul vorbește doar cu el, iar el decide cui transmite cererea.

```mermaid
flowchart LR
    A[Browser] -->|/apache/| B[Nginx :80]
    B -->|cerere nouă| C[Apache :8080]
    C -->|răspuns| B
    B -->|răspuns| A
```

Așa funcționează majoritatea site-urilor mari: în față este un server care primește tot traficul, iar în spate sunt aplicațiile care răspund efectiv.

> [!NOTE]
> Aveți nevoie de Apache pornit pe portul 8080, din pasul anterior. Verificați cu `curl localhost:8080`.

## 1. Adăugați regula de proxy

Deschideți configurația site-ului implicit Nginx:

```bash
sudo nano /etc/nginx/sites-available/default
```

Găsiți blocul `location /`. Imediat **după acolada lui de închidere**, adăugați un bloc nou:

```nginx
	location / {
		# First attempt to serve request as file, then
		# as directory, then fall back to displaying a 404.
		try_files $uri $uri/ =404;
	}

	location /apache/ {
		proxy_pass http://127.0.0.1:8080/;
	}
```

Blocul `location /` există deja. Adăugați doar ultimele trei linii.

`proxy_pass` îi spune lui Nginx: „cererile care încep cu `/apache/` nu le servi tu, trimite-le la adresa aceasta”.

## 2. Testați și aplicați

```bash
sudo nginx -t
sudo service nginx reload
```

## 3. Verificați

Din container:

```bash
curl localhost/apache/
```

Din browser:

```text
http://IP:PORT_SITE/apache/
```

Ar trebui să vedeți **Răspuns de la Apache**, deși ați accesat portul lui Nginx.

> [!WARNING]
> Scrieți adresa cu `/` la final: `/apache/`, nu `/apache`. Diferența este explicată în [Probleme frecvente](Probleme-frecvente#lab-2).

## 4. Cine răspunde, de fapt?

```bash
curl -I localhost/apache/
```

Ce scrie pe linia `Server:`?

> **Întrebare:** Pagina vine de la Apache, dar antetul spune `nginx`. De ce?

<details>
<summary>Indiciu</summary>

Browserul nu vorbește niciodată direct cu Apache. Nginx primește răspunsul de la Apache și îl trimite mai departe ca pe propriul răspuns.

</details>

## 5. Urmăriți cererea în ambele jurnale

Aveți nevoie de **două terminale** conectate la container. În VS Code, al doilea terminal se deschide cu butonul `+` din panoul terminalului.

În primul terminal:

```bash
sudo tail -f /var/log/nginx/access.log
```

În al doilea terminal:

```bash
sudo tail -f /var/log/apache2/access.log
```

Din browser, accesați de câteva ori `http://IP:PORT_SITE/apache/`.

Fiecare cerere apare în **ambele** jurnale. Comparați prima coloană, adresa clientului:

| Jurnal | Ce adresă vedeți? |
| ------ | ----------------- |
| Nginx  |                   |
| Apache |                   |

> **Întrebare:** De ce cele două adrese sunt diferite? Pentru Apache, cine este clientul?

<details>
<summary>Verificați-vă răspunsul</summary>

Apache vede `127.0.0.1`. Pentru el, clientul nu este browserul, ci Nginx, care îi trimite o cerere nouă din interiorul containerului.

</details>

> **Întrebare:** Dacă Apache ar găzdui un magazin online care blochează adresele suspecte, ce problemă ar apărea?

Opriți ambele urmăriri cu **Ctrl + C**.

## 6. Transmiteți adresa reală a clientului

Nginx poate adăuga la cerere un antet cu adresa clientului real. Deschideți din nou configurația:

```bash
sudo nano /etc/nginx/sites-available/default
```

Modificați blocul adăugat la pasul 1:

```nginx
	location /apache/ {
		proxy_pass http://127.0.0.1:8080/;
		proxy_set_header X-Forwarded-For $remote_addr;
	}
```

`X-Forwarded-For` este un antet HTTP standard, folosit exact în acest scop: „cererea vine, de fapt, de la adresa aceasta”.

```bash
sudo nginx -t
sudo service nginx reload
```

## 7. Afișați antetul în jurnalul Apache

Apache nu scrie implicit acest antet în jurnal. Deschideți configurația lui:

```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

Găsiți linia:

```apache
CustomLog ${APACHE_LOG_DIR}/access.log combined
```

și înlocuiți-o cu:

```apache
LogFormat "%h -> client real: %{X-Forwarded-For}i \"%r\" %>s" proxy
CustomLog ${APACHE_LOG_DIR}/access.log proxy
```

Prima linie definește un format nou de jurnal, numit `proxy`:

| Parte                    | Ce înseamnă                              |
| ------------------------ | ---------------------------------------- |
| `%h`                     | Adresa de la care a venit conexiunea     |
| `%{X-Forwarded-For}i`    | Valoarea antetului `X-Forwarded-For`     |
| `%r`                     | Prima linie a cererii, de ex. `GET / ...`|
| `%>s`                    | Codul de răspuns                         |

```bash
sudo apache2ctl configtest
sudo service apache2 reload
```

## 8. Verificați

```bash
sudo tail -f /var/log/apache2/access.log
```

Accesați din nou `http://IP:PORT_SITE/apache/` din browser. Acum ar trebui să vedeți o linie de tipul:

```text
127.0.0.1 -> client real: 172.17.0.1 "GET / HTTP/1.0" 200
```

Apache știe acum și cine i-a trimis cererea (Nginx), și de la cine vine ea de fapt.

> [!NOTE]
> Adresa „reală” este tot o adresă Docker (`172.x.x.x`), din motivul discutat în Laboratorul 1. Pe un server obișnuit, aici ar apărea adresa calculatorului vostru.

## Întrebări

1. Observați că Apache a primit cererea pentru `/`, nu pentru `/apache/`. Cine a „tăiat” partea `/apache` din adresă?
2. Antetul `X-Forwarded-For` poate fi trimis de oricine, inclusiv de un client rău intenționat. Încercați:

   ```bash
   curl -H "X-Forwarded-For: 1.2.3.4" localhost:8080
   ```

   Ce apare în jurnalul Apache? Ce concluzie trageți despre încrederea în acest antet?

<details>
<summary>Indiciu pentru întrebarea 2</summary>

Un server ar trebui să creadă antetul `X-Forwarded-For` doar atunci când cererea vine de la un proxy cunoscut. De aceea, Apache trebuie să rămână accesibil doar prin Nginx.

</details>

**Pasul următor:** [3. Virtual hosts](Lab2.3-Virtual-hosts)
