# Laborator 1: Provocări opționale

> [!TIP]
> Aceste exerciții sunt opționale. Dacă ați terminat laboratorul principal, încercați provocarea de mai jos.
>
> Verificați întotdeauna rezultatul în terminal sau în browser. Puteți folosi un AI pentru explicații și indicii, dar verificați comenzile înainte de a le executa.

## Creați propria pagină 404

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

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 2: Apache lângă Nginx](Lab2.1-Apache)
