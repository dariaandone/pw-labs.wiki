# 2. Reverse proxy

**Obiectiv:** faceți ca browserul să ajungă la Apache prin Nginx și urmăriți drumul unei cereri prin ambele servere.

## Problema

Apache rulează, dar browserul nu îl poate accesa: Docker expune doar portul 80. Vreți ca vizitatorii să folosească în continuare **un singur port**, dar anumite pagini să vină de la Apache.

Desenați pe hârtie drumul pe care ar trebui să-l facă o cerere pentru `http://IP:PORT_SITE/apache/`.

<details>
<summary>Comparați cu schema</summary>

```mermaid
flowchart LR
    A[Browser] -->|/apache/| B[Nginx :80]
    B -->|cerere nouă| C[Apache :8080]
    C -->|răspuns| B
    B -->|răspuns| A
```

</details>

Un server care primește cererile și le trimite altui server se numește **reverse proxy**. Majoritatea site-urilor mari funcționează așa: un server în față, aplicațiile în spate.

## Găsiți directiva

Până acum, un bloc `location` a servit fișiere dintr-un folder. Acum Nginx trebuie să primească cererea și să o trimită către backend-ul Apache. Găsiți directiva Nginx necesară pentru această operație. Căutați în documentația Nginx, la modulul `ngx_http_proxy_module`.

## Rezolvare

În configurația site-ului implicit (`/etc/nginx/sites-available/default`), adăugați un bloc `location` care trimite toate cererile care încep cu `/apache/` către Apache.

Scrieți adresa lui Apache **fără `/` la final** (`http://127.0.0.1:8080`). Testați, aplicați și verificați:

```bash
sudo nginx -t
sudo service nginx reload
curl -v localhost/apache/
```

## Investigație: cine a răspuns?

Primiți o eroare `404`. Dar cine a generat-o?

* Citiți antetul `Server` din răspuns.
* Citiți ultimele rânduri din conținutul paginii de eroare.
* Priviți ultima linie din jurnalul Apache: `sudo tail -n 1 /var/log/apache2/access.log`. Ce adresă a cerut Nginx de la Apache?

> **Întrebare:** Ce fișier a căutat Apache și de ce nu l-a găsit?

## Experiment: o singură bară

Comparați cele două variante:

```nginx
proxy_pass http://127.0.0.1:8080;
proxy_pass http://127.0.0.1:8080/;
```

**Predicție:** ce se schimbă dacă scrieți a doua variantă, cu `/` la final?

Modificați, aplicați și repetați `curl` și citirea jurnalului Apache.

> **Întrebare:** Ce adresă primește acum Apache? Formulați regula: ce face `/` de la finalul lui `proxy_pass`?

Verificați apoi din browser: `http://IP:PORT_SITE/apache/` (cu `/` la final).

## Investigație: cine e clientul?

Deschideți **două terminale**. În primul urmăriți jurnalul Nginx, în al doilea pe cel al lui Apache:

```bash
sudo tail -f /var/log/nginx/access.log
```

```bash
sudo tail -f /var/log/apache2/access.log
```

Accesați `/apache/` din browser de câteva ori. Comparați prima coloană din cele două jurnale.

> **Întrebare:** De ce Apache vede altă adresă decât Nginx? Dacă Apache ar trebui să blocheze vizitatorii suspecți, ce problemă ar avea?

## Rezolvare: transmiteți adresa reală

Faceți ca Nginx să adauge la cererea trimisă lui Apache antetul `X-Forwarded-For`, cu adresa clientului real. Aveți nevoie de:

* directiva din modulul proxy care setează un antet al cererii trimise mai departe;
* variabila Nginx care conține adresa clientului.

Ca să vedeți rezultatul, schimbați formatul jurnalului Apache. În `/etc/apache2/sites-available/000-default.conf`, înlocuiți linia `CustomLog` cu:

```apache
LogFormat "%h -> client real: %{X-Forwarded-For}i \"%r\" %>s" proxy
CustomLog ${APACHE_LOG_DIR}/access.log proxy
```

`%h` este adresa conexiunii, iar `%{X-Forwarded-For}i` este valoarea antetului. Testați ambele configurații, aplicați-le și urmăriți din nou jurnalul Apache.

Blocați? Vedeți [indiciile pentru 2.2](Indicii-Lab2#lab-22).

## Verificare

În jurnalul Apache trebuie să apară linii de tipul:

```text
127.0.0.1 -> client real: 172.17.0.1 "GET / HTTP/1.0" 200
```

> [!NOTE]
> Adresa „reală” este tot o adresă Docker (`172.x.x.x`), din motivul discutat în Lab 1.4. Pe un server obișnuit, aici ar apărea adresa calculatorului vostru.

## Experiment: un antet mincinos

**Predicție:** antetul `X-Forwarded-For` poate fi trimis de oricine. Ce va scrie Apache în jurnal dacă îl trimiteți voi, direct?

```bash
curl -H "X-Forwarded-For: 1.2.3.4" localhost:8080
sudo tail -n 1 /var/log/apache2/access.log
```

> [!WARNING]
> Aceste antete trebuie tratate ca informații de încredere doar atunci când provin de la un proxy de încredere. Un client direct le poate falsifica.

## Experiment: ce altceva pierde backend-ul?

Pe lângă adresa clientului, Apache nu știe nici ce nume a scris clientul în bara de adrese, nici dacă a folosit HTTP sau HTTPS. Pentru acestea există antetele `X-Forwarded-Host` și `X-Forwarded-Proto`.

1. Adăugați-le în blocul `location /apache/`, folosind variabilele Nginx potrivite.
2. Adăugați-le în `LogFormat`-ul lui Apache, la fel ca `X-Forwarded-For`.
3. **Predicție:** ce valori vor apărea când accesați `/apache/` din browser? Verificați în jurnal.

> **Întrebare:** în Lab 3.3 veți configura HTTPS pe Nginx. Ce valoare ar primi atunci Apache în `X-Forwarded-Proto` și de ce ar putea avea nevoie de ea?

## Checkpoint

* Antetul `Server` spune `nginx`, dar pagina vine de la Apache. De ce?
* Când puteți avea încredere în `X-Forwarded-For`? De ce e important ca Apache să nu fie accesibil direct din exterior?
* Un utilizator raportează un `404` pe `/apache/ceva`. Cum aflați dacă eroarea vine de la Nginx sau de la Apache?

**Pasul următor:** [3. Virtual hosts](Lab2.3-Virtual-hosts)
