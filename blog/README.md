# Blog dual (Hugo)

El sitio usa un **tema propio** en `layouts/`, sin dependencias externas ni
submódulos. Por eso compila igual en la ISO, en la máquina del docente y en CI.

## Local

Servido en `http://localhost/blog` mediante Nginx dentro de la ISO.
Para desarrollar fuera de la ISO:

```sh
../tools/install-dev-tools.sh          # instala Hugo si falta
export PATH="$HOME/.local/bin:$PATH"
hugo server --baseURL http://localhost/blog/ --bind 0.0.0.0
```

Para generar el sitio tal como se servirá en la ISO:

```sh
hugo --minify --baseURL http://localhost/blog/ --destination public
```

## Público

1. Crea un repo en GitHub y activa GitHub Pages (o Netlify/Vercel).
2. Genera el sitio: `hugo --minify -d public`.
3. Publica `public/` y configura el dominio `.io` (o el subdominio del proveedor
   como contingencia, permitido por la rúbrica).

`hugo.toml` trae `baseURL = "https://otradistromas.io/"` (dominio confirmado por
el estudiante). Si el DNS falla, se permite publicar en el subdominio del
proveedor y ajustar temporalmente `baseURL`, tal como admite la rúbrica.
