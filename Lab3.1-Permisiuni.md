# 1. Permisiuni și 403

**Obiectiv:** înțelegeți de ce un server web poate refuza accesul la un fișier care există și de ce listarea conținutului unui folder poate fi periculoasă.

Până acum, codul `403 Forbidden` a apărut doar în tabelul din Laboratorul 1. În această secțiune îl veți provoca voi.

## 1. Cine rulează Nginx?

```bash
ps -eo user,cmd | grep [n]ginx
```

Veți vedea un rezultat de tipul:

```text
root      nginx: master process /usr/sbin/nginx
www-data  nginx: worker process
```

Nginx are două tipuri de procese:

* **procesul principal** (`master`) rulează ca `root`, pentru că doar `root` poate ocupa porturi sub 1024, cum este 80;
* **procesele de lucru** (`worker`) rulează ca `www-data`, un utilizator fără drepturi speciale. Ele citesc fișierele și răspund la cereri.

> **Întrebare:** De ce credeți că procesele care răspund la cereri nu rulează ca `root`?

<details>
<summary>Indiciu</summary>

Dacă cineva găsește o vulnerabilitate în Nginx și preia controlul unui proces de lucru, ce ar putea face cu drepturile lui `root`? Dar cu ale lui `www-data`?

</details>

## 2. Creați un fișier pe care serverul nu îl poate citi

```bash
echo '<h1>Pagina secretă</h1>' | sudo tee /var/www/html/secret.html
sudo chmod 600 /var/www/html/secret.html
ls -l /var/www/html/secret.html
```

Rezultatul arată cam așa:

```text
-rw------- 1 root root 26 Oct 10 10:15 /var/www/html/secret.html
```

## 3. Cum se citesc permisiunile

Primele 10 caractere descriu cine ce are voie să facă:

```text
-  rw-  ---  ---
│   │    │    └── ceilalți utilizatori
│   │    └─────── grupul fișierului (root)
│   └──────────── proprietarul fișierului (root)
└──────────────── tipul: - fișier, d folder
```

| Literă | Permisiune              |
| ------ | ----------------------- |
| `r`    | citire (read)           |
| `w`    | scriere (write)         |
| `x`    | execuție (execute)      |
| `-`    | permisiunea lipsește    |

Fișierul aparține lui `root`. Utilizatorul `www-data` intră la „ceilalți”, care nu au nicio permisiune.

## 4. Cereți fișierul

```bash
curl -I localhost/secret.html
```

Răspunsul este `403 Forbidden`. Fișierul există, dar Nginx nu are voie să-l citească.

Confirmați în jurnalul de erori:

```bash
sudo tail -n 1 /var/log/nginx/error.log
```

```text
open() "/var/www/html/secret.html" failed (13: Permission denied)
```

## 5. Reparați

`chmod 644` înseamnă: proprietarul citește și scrie, toți ceilalți doar citesc.

```bash
sudo chmod 644 /var/www/html/secret.html
ls -l /var/www/html/secret.html
curl localhost/secret.html
```

Acum primiți pagina.

> [!TIP]
> Când vedeți `403` și nu înțelegeți de ce, uitați-vă întâi în jurnalul de erori. Mesajul `Permission denied` înseamnă aproape mereu permisiuni greșite.

## 6. Un folder fără pagină de index

Creați un folder cu câteva fișiere:

```bash
sudo mkdir -p /var/www/html/documente
echo 'Raport trimestrial' | sudo tee /var/www/html/documente/raport.txt
echo 'admin: parola123' | sudo tee /var/www/html/documente/parole-vechi.txt
```

Cereți folderul:

```bash
curl -I localhost/documente/
```

Din nou `403`. De data aceasta motivul este altul:

```bash
sudo tail -n 1 /var/log/nginx/error.log
```

```text
directory index of "/var/www/html/documente/" is forbidden
```

În folder nu există `index.html`, iar Nginx nu afișează implicit lista fișierelor.

## 7. Activați listarea

Deschideți configurația site-ului implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Sub celelalte blocuri `location`, adăugați:

```nginx
	location /documente/ {
		autoindex on;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
```

Accesați din browser `http://IP:PORT_SITE/documente/`.

Vedeți lista tuturor fișierelor din folder. Faceți clic pe `parole-vechi.txt`.

> **Întrebare:** Cine a uitat acel fișier acolo nu a pus niciun link către el. L-ar fi găsit cineva fără listare?

Pe internet există motoare de căutare care indexează exact astfel de pagini. Căutarea `intitle:"Index of"` găsește mii de foldere expuse din greșeală.

## 8. Dezactivați listarea

În blocul adăugat la pasul 7, schimbați `on` în `off`:

```nginx
	location /documente/ {
		autoindex off;
	}
```

```bash
sudo nginx -t
sudo service nginx reload
```

Verificați că `/documente/` răspunde din nou cu `403`.

## Întrebări

1. Ce diferență este între cele două situații în care ați primit `403`?
2. `parole-vechi.txt` rămâne accesibil cu listarea dezactivată, dacă cineva îi știe numele? Verificați cu `curl`.
3. Care ar fi soluția corectă pentru un fișier ca `parole-vechi.txt`?

<details>
<summary>Indiciu pentru întrebarea 3</summary>

Un fișier aflat în `/var/www/html` poate fi cerut de oricine îi ghicește numele. Fișierele care nu sunt pentru public nu au ce căuta în folderul site-ului.

</details>

**Pasul următor:** [2. Autentificare](Lab3.2-Autentificare)
