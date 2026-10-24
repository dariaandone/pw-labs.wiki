# 3. Instalarea și pornirea Nginx

**Obiectiv:** instalați Nginx, porniți serverul web și accesați prima pagină din browser.

**Nginx** este serverul web pe care îl vom folosi în acest laborator. El primește cereri HTTP și trimite răspunsuri, cum ar fi pagini HTML.

## Pașii

### 1. Actualizați lista de pachete

Executați:

```bash
sudo apt update
```

Comanda actualizează lista cu informații despre pachetele disponibile.

La prima utilizare a `sudo`, vi se poate solicita parola.

> `apt update` **nu instalează** programe. Doar actualizează informațiile despre pachetele disponibile.

### 2. Instalați Nginx

Executați:

```bash
sudo apt install -y nginx
```

Vor apărea mai multe mesaje în terminal. Acest lucru este normal.

Opțiunea `-y` confirmă automat întrebările de tip „Do you want to continue?”.

### 3. Verificați instalarea

Executați:

```bash
nginx -v
```

Ar trebui să fie afișată versiunea instalată a Nginx.

### 4. Porniți serverul

Executați:

```bash
sudo service nginx start
```

Pe un server Ubuntu obișnuit, `systemd` pornește Nginx automat, imediat după instalare și la fiecare repornire a serverului. Containerul nostru nu rulează `systemd`, deci nimic nu pornește serviciile în locul vostru: Nginx trebuie pornit manual după instalare și **din nou după fiecare repornire a containerului**.

### 5. Verificați dacă Nginx rulează

Executați:

```bash
service nginx status
```

Ar trebui să apară un mesaj care indică faptul că Nginx rulează, de exemplu:

```text
nginx is running
```

### 6. Cine ascultă pe portul 80?

Înainte să rulați comanda următoare, gândiți-vă: ce program ar trebui să apară lângă portul 80?

```bash
sudo ss -tlnp
```

Căutați linia care conține `:80`. Era ce ați prezis?

### 7. Testați serverul din interiorul containerului

Executați:

```bash
curl localhost
```

Comanda trimite o cerere către serverul web care rulează pe calculatorul curent.

Ar trebui să vedeți în terminal codul HTML al paginii implicite Nginx, care conține mesajul:

```text
Welcome to nginx!
```

> `localhost` se referă la calculatorul pe care este executată comanda. În cazul nostru, acesta este containerul vostru.

### 8. Accesați serverul din browser

Acum deschideți browserul de pe calculatorul vostru și accesați:

```text
http://IP:PORT_SITE
```

Înlocuiți `IP` și `PORT_SITE` cu valorile primite la laborator.

Ar trebui să vedeți pagina implicită:

**Welcome to nginx!**

În acest moment avem:

```text
Browser → Laptop → Docker → Container → Nginx
```

Browserul este clientul, iar Nginx este serverul web care răspunde cererii.

## Experiment: serverul oprit

**Predicție:** ce credeți că va afișa `curl` dacă Nginx nu rulează? O pagină de eroare? Un cod HTTP? Nimic?

Opriți Nginx și încercați:

```bash
sudo service nginx stop
curl -v localhost
```

Veți vedea un mesaj de tipul:

```text
connect to 127.0.0.1 port 80 failed: Connection refused
```

Nu există niciun cod HTTP: nimeni nu a răspuns. `Connection refused` înseamnă că pe acel port **nu ascultă niciun program**.

Porniți Nginx la loc și repetați:

```bash
sudo service nginx start
curl -v localhost
```

## Checkpoint

* Care este diferența dintre `Connection refused` și un răspuns cu cod de eroare, de exemplu `404`?
* Dacă un coleg vă spune „site-ul nu merge”, ce comandă rulați prima ca să aflați dacă serverul web rulează?

**Pasul următor:** [4. Cerere și răspuns](Lab1/Lab1.4-Cerere-si-raspuns)
