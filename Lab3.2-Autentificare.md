# 2. Autentificare Basic

**Obiectiv:** protejați o zonă a site-ului cu utilizator și parolă și descoperiți cât de protejată este, de fapt, parola pe drum.

## Problema

Site-ul are nevoie de o zonă de administrare, `/admin/`, accesibilă doar cu utilizator și parolă. Creați-o:

```bash
sudo mkdir -p /var/www/html/admin
echo '<h1>Panou de administrare</h1>' | sudo tee /var/www/html/admin/index.html
```

Deocamdată, oricine o poate accesa.

## Instrumentele

**Autentificarea Basic** este cea mai simplă metodă de protejare a unei pagini prin HTTP.

Utilizatorii și parolele se păstrează într-un fișier creat cu `htpasswd` (instalat odată cu Apache):

```bash
sudo htpasswd -c -B /etc/nginx/.htpasswd admin
```

| Opțiune | Rol                                                                |
| ------- | ------------------------------------------------------------------ |
| `-c`    | Creează fișierul. Atenție: îl suprascrie dacă există deja          |
| `-B`    | Folosește algoritmul **bcrypt**, recomandat astăzi pentru parole   |

Priviți fișierul:

```bash
sudo cat /etc/nginx/.htpasswd
```

Parola nu este păstrată în clar, ci ca **hash**: un rezultat calculat din parolă. Un hash criptografic bun nu este conceput pentru a fi inversat direct, dar parolele slabe pot fi ghicite și verificate prin hash: un atacator calculează hash-ul pentru milioane de parole probabile și le compară cu cel din fișier. Bcrypt e făcut intenționat lent, ca acest lucru să dureze mult.

În Nginx, zona protejată se configurează cu două directive:

| Directivă              | Rol                                                     |
| ---------------------- | ------------------------------------------------------- |
| `auth_basic "Text";`   | Activează autentificarea, cu un text de prezentare      |
| `auth_basic_user_file` | Calea către fișierul cu utilizatori și parole           |

## Rezolvare

Protejați `/admin/` în site-ul implicit. Testați configurația și aplicați.

Blocați? Vedeți [indiciile pentru 3.2](Indicii-Lab3#lab-32).

## Verificare

**Predicție:** ce cod va primi o cerere fără parolă? Va fi `403`?

```bash
curl -v localhost/admin/
```

Căutați codul și antetul `WWW-Authenticate`. Apoi încercați din browser: `http://IP:PORT_SITE/admin/`. De ce afișează browserul o fereastră de autentificare?

Cu parolă:

```bash
curl -u admin:PAROLA localhost/admin/
sudo tail -n 1 /var/log/nginx/access.log
```

Ce a apărut în jurnal pe a treia coloană, unde până acum era `-`?

## Investigație: cum ajunge parola la server?

```bash
curl -v -u admin:PAROLA localhost/admin/
```

Liniile care încep cu `>` sunt trimise de `curl`. Găsiți antetul prin care ajung la server utilizatorul și parola. Ce cuvânt apare la începutul valorii lui? Textul de după acest cuvânt pare criptat.

> **Întrebare:** Este Base64 criptare? Formulați un răspuns înainte de experiment.

Copiați textul și decodificați-l:

```bash
echo TEXTUL_COPIAT | base64 -d
```

Ce apare? Ați avut nevoie de vreo cheie sau parolă ca să-l decodificați?

<details>
<summary>Verificați răspunsul</summary>

**Nu. Base64 este encoding, nu encryption.** Este doar altă scriere a acelorași caractere, pe care oricine o poate inversa, fără nicio cheie. Antetul este `Authorization: Basic ...`, iar textul codificat este `utilizator:parola`.

</details>

## Checkpoint

* Care este diferența dintre `401` și `403`?
* În fișierul `.htpasswd`, parola e protejată de un hash. În cerere, nu. Unde e, de fapt, punctul slab?
* Browserul nu vă mai cere parola la reîncărcarea paginii. De unde o știe?
* Cererea trece prin Wi-Fi, prin routerul facultății, prin furnizorul de internet. Cine o poate citi pe drum?

**Pasul următor:** [3. HTTPS](Lab3.3-HTTPS)
