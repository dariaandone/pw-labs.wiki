# Cum depanezi un server web

Când „site-ul nu merge”, nu modificați nimic la întâmplare. Mergeți de la exterior spre interior și opriți-vă la primul pas care eșuează: acolo e problema.

## Drumul

```mermaid
flowchart TD
    A[Nu merge] --> B{curl -v primește un răspuns HTTP?}
    B -->|Connection refused| C[Serverul nu ascultă pe acel port]
    B -->|Nu, alt mesaj| D[Adresă, port sau certificat greșit]
    B -->|Da| E{Ce cod?}
    E -->|4xx| F[Cererea: cale, permisiuni, parolă, reguli]
    E -->|5xx| G[Serverul sau ce e în spatele lui]
    E -->|200, dar conținut greșit| H[Răspunde alt site sau alt folder]
```

## Pașii

**1. Ce vede clientul?**

```bash
curl -v http://localhost/CALE
```

Citiți: adresa și portul la care s-a conectat, codul de răspuns, antetul `Server`. Pentru HTTPS adăugați `-k`.

**2. Ascultă cineva pe port?**

```bash
sudo ss -tlnp
```

Dacă portul lipsește din listă, serverul nu rulează sau ascultă pe alt port.

**3. Rulează serviciul?**

```bash
service nginx status
service apache2 status
```

**4. Configurația e validă? Ce configurație e folosită de fapt?**

```bash
sudo nginx -t
sudo nginx -T | less
```

`nginx -T` afișează configurația completă, din toate fișierele. Căutați blocul `server` care ar trebui să răspundă.

**5. Ce spune jurnalul?**

```bash
sudo tail -n 20 /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

Jurnalul de erori oferă adesea informația care lipsește din răspunsul HTTP și poate indica serverul, fișierul, permisiunea sau backend-ul implicat.

**6. Serverul din spate răspunde?**

Dacă Nginx trimite cererea mai departe, testați direct serverul din spate:

```bash
curl -v http://localhost:8080
```

**7. Permisiunile**

```bash
ls -l CALE
namei -l CALE
```

## După reparație

1. Rulați din nou exact comanda care a arătat problema.
2. Verificați că ce mergea înainte merge în continuare.
3. Explicați, într-o propoziție, de ce soluția funcționează.

Simptomele frecvente și cauzele lor sunt în [Probleme frecvente](Probleme-frecvente).
