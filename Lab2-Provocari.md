# Laborator 2: Provocări opționale

> [!TIP]
> Aceste exerciții sunt opționale. Dacă ați terminat laboratorul principal, alegeți una sau mai multe provocări.
>
> Verificați întotdeauna rezultatul în terminal sau în browser. Puteți folosi un AI pentru explicații și indicii, dar verificați comenzile înainte de a le executa.

## 1. Un server mai puternic decât celălalt

Să presupunem că Server B rulează pe un calculator de trei ori mai puternic decât Apache. Ar fi logic să primească și de trei ori mai multe cereri.

În blocul `upstream echipa`, Nginx acceptă opțiunea `weight`:

```nginx
server 127.0.0.1:8081 weight=3;
```

Modificați configurația, testați, aplicați și trimiteți opt cereri.

**Întrebare:** câte răspunsuri vin de la fiecare server?

---

## 2. Site-ul și-a schimbat numele

Blogul vostru s-a mutat de la `vechi.local` la `blog.local`. Vizitatorii care mai folosesc numele vechi trebuie trimiși automat la cel nou.

În fișierul `vhosts`, adăugați un al treilea bloc:

```nginx
server {
    listen 80;
    server_name vechi.local;
    return 301 http://blog.local$request_uri;
}
```

Testați:

```bash
curl -I -H "Host: vechi.local" localhost/articol
```

**Întrebări:**

* Ce cod de răspuns primiți? Ce conține antetul `Location`?
* Ce rol are `$request_uri`? Ce s-ar fi întâmplat fără el?
* De ce motoarele de căutare preferă un `301` și nu un simplu link către site-ul nou?

---

## 3. Apache ascuns complet

Apache trebuie să fie accesibil doar prin Nginx, nu direct. În container acest lucru e deja adevărat, datorită Docker. Pe un server real însă, portul 8080 ar putea fi accesibil din internet.

În `/etc/apache2/ports.conf`, înlocuiți `Listen 8080` cu:

```apache
Listen 127.0.0.1:8080
```

Testați configurația, reporniți Apache și verificați cu:

```bash
sudo ss -tlnp
```

**Întrebare:** ce s-a schimbat în coloana cu adresa la care ascultă Apache? Legați răspunsul de a doua întrebare din pagina [Reverse proxy](Lab2.2-Reverse-proxy).

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 3: Permisiuni și 403](Lab3.1-Permisiuni)
