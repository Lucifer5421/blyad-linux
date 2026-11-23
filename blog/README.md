# Blog dual (Hugo)

## Local
Servido en `http://localhost/blog` mediante Nginx dentro de la ISO.
Para desarrollar fuera de la ISO:

```sh
hugo server --baseURL http://localhost/blog/ --bind 0.0.0.0
```

En Arch: `sudo pacman -S hugo`.

## Público
1. Crea un repo en GitHub y activa GitHub Pages (o Netlify/Vercel).
2. Genera el sitio: `hugo --minify -d public`.
3. Publica `public/` y configura el dominio `.io` (o el subdominio del proveedor
   como contingencia, permitido por la rúbrica).

El tema configurado es `hugo-theme-terminal`; cámbialo en `hugo.toml` si quieres.
