# 4. Load balancing

**Obiectiv:** împărțiți cererile între două servere și observați ce se întâmplă când unul dintre ele cade.

## Problema

Un site cu mulți vizitatori nu poate rula pe un singur server. Se folosesc mai multe servere identice, iar în fața lor un **load balancer** împarte cererile.

```mermaid
flowchart LR
    A[Client] --> B[Nginx :80]
    B --> C[Apache :8080]
    B --> D[Server B :8081]
```

> [!NOTE]
> În laborator, cele două servere din spate rulează în același container, pe porturi diferite. Este o **simulare pedagogică** a arhitecturii, nu o configurație de producție: dacă acest container se oprește, cad toate serverele deodată. Pe un sistem real, serverele din spate ar fi calculatoare separate.

## Pregătire

Al doilea server din spate va fi un site Nginx pe portul 8081, cu pagina **Răspuns de la Server B** în `/var/www/serverb`. Configurați-l singuri, ca pe al doilea site din Lab 1.6, într-un fișier nou: `/etc/nginx/sites-available/balansare`.

Verificați: `curl localhost:8081`.

## Găsiți mecanismul

În Lab 2.2, `proxy_pass` a primit adresa unui singur server. Acum Nginx trebuie să trimită cererile către două backend-uri. Găsiți mecanismul Nginx care reprezintă un grup de servere backend și cum se folosește grupul în `proxy_pass`.

## Rezolvare

Definiți grupul, cu numele `echipa`, în fișierul `balansare`. Faceți ca cererile care încep cu `/echipa/` din site-ul implicit să fie trimise către acest grup, la fel cum `/apache/` e trimis către Apache. Testați și aplicați.

Blocați? Vedeți [indiciile pentru 2.4](Indicii-Lab2#lab-24).

## Verificare

**Predicție:** din 6 cereri, câte vor ajunge la fiecare server și în ce ordine?

```bash
for i in $(seq 1 6); do curl -s localhost/echipa/; done
```

`for` repetă comanda de 6 ori, iar `-s` ascunde mesajele de progres ale lui `curl`. Metoda folosită se numește **round robin**: pe rând.

## Experiment: un server cade

Opriți unul dintre backend-uri și preziceți ce va primi clientul înainte să testați.

```bash
sudo service apache2 stop
```

**Predicție:** notați ce vor primi clienții care accesează `/echipa/` și ce vor primi cei care accesează `/apache/`. Abia apoi testați:

```bash
for i in $(seq 1 6); do curl -s localhost/echipa/; done
curl -I localhost/apache/
```

Comparați rezultatele cu predicția.

**Investigație:** ce cod a primit `/apache/`? Găsiți în jurnalele Nginx dovada care explică acest cod:

* ce scrie în `/var/log/nginx/error.log` despre conexiunea către backend?
* ce cod apare pentru aceste cereri în `/var/log/nginx/access.log`?
* a ajuns vreuna dintre cereri în jurnalul lui Apache?

Formulați cauza într-o propoziție: cine a generat răspunsul `502 Bad Gateway` și de ce.

Porniți Apache la loc:

```bash
sudo service apache2 start
```

## Checkpoint

* De ce `/echipa/` a funcționat cu Apache oprit, iar `/apache/` nu?
* Ce înseamnă `502 Bad Gateway`? Cine îl generează: Nginx sau serverul din spate?
* Ce cod ar primi clienții dacă ambele servere din spate ar fi oprite? Verificați.
* De ce serverele din spatele unui load balancer trebuie să aibă exact același conținut?

## Ce ați construit în acest laborator

```text
Browser → Nginx :80 ─┬─ /            → /var/www/html
                     ├─ Host: blog.local, magazin.local → site-uri separate
                     ├─ /apache/     → Apache :8080
                     └─ /echipa/     → Apache :8080 + Server B :8081
```

Un singur port expus, mai multe site-uri și mai multe servere în spate: la scară mică, arhitectura multor site-uri reale.

**Pasul următor:** [Provocări opționale](Lab2-Provocari)

**Laboratorul următor:** [Laborator 3: Permisiuni](Lab3.1-Permisiuni)
