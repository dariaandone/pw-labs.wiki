# Laborator 2: Provocări opționale

> [!TIP]
> Aceste exerciții sunt opționale. Pentru fiecare, formulați o predicție înainte de test și demonstrați rezultatul cu o comandă. Puteți folosi un AI pentru explicații, dar verificați comenzile înainte de a le executa.

## 1. Un server mai puternic

Server B rulează pe un calculator de trei ori mai puternic decât Apache. Faceți ca el să primească de trei ori mai multe cereri. Căutați opțiunea `weight` din `upstream`.

**Predicție:** din 8 cereri, câte ajung la fiecare server? Verificați.

## 2. Cine a generat 404?

Cereți `localhost/echipa/nu-exista` de mai multe ori. Primiți `404` de fiecare dată, dar de la cine? Demonstrați, folosind jurnalele, ce server a generat fiecare răspuns.

## 3. Site-ul și-a schimbat numele

Blogul s-a mutat de la `vechi.local` la `blog.local`. Faceți ca orice cerere către `vechi.local` să fie redirecționată permanent (`301`) spre aceeași pagină de pe `blog.local`.

Demonstrați cu:

```bash
curl -I -H "Host: vechi.local" localhost/articol
```

Antetul `Location` trebuie să fie `http://blog.local/articol`.

## 4. Apache ascuns complet

În container, Apache nu e accesibil din exterior datorită Docker. Pe un server real însă, portul 8080 ar putea fi deschis spre internet. Faceți ca Apache să accepte conexiuni **doar** de la `127.0.0.1`.

Demonstrați diferența cu `sudo ss -tlnp`, înainte și după. Legați rezultatul de experimentul cu antetul mincinos din pagina 2.

Soluțiile sunt în [Indicii pentru Lab 2](Indicii-Lab2), la finalul paginii.

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 3: Permisiuni](Lab3.1-Permisiuni)
