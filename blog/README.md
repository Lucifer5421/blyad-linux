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

El sitio está preparado para dos rutas de despliegue:

### GitHub Pages (alternativa manual)

1. Compila con `hugo --minify --source blog --destination blog/public`.
2. Publica `blog/public` en la rama `gh-pages` (por ejemplo con
   `ghp-import -n -p -f blog/public`) y activa en GitHub:
   **Settings → Pages → Deploy from a branch**, rama `gh-pages` / `/ (root)`.
3. `blog/static/CNAME` deja el dominio `otradistromas.io` listo; apunta el DNS a
   GitHub Pages (`185.199.108.153`, `.109.153`, `.110.153`, `.111.153`) o usa el
   registro `CNAME` que indique el proveedor.

### Netlify (alternativa)

El `netlify.toml` de la raíz del repo ya trae:

```toml
[build]
  base = "blog"
  publish = "public"
  command = "hugo --minify"
```

Conecta el repo en Netlify y añade el dominio personalizado
`otradistromas.io`. Si el DNS falla, se permite el subdominio del proveedor y
ajustar temporalmente `baseURL`, tal como admite la rúbrica.

`hugo.toml` trae `baseURL = "https://otradistromas.io/"` (dominio confirmado por
el estudiante). La página de descargas es `/posts/descargas/`.
