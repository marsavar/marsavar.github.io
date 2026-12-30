# mariosavarese.com

A [Zola](https://www.getzola.org) site (Zola 0.23 or later). The blog is the `content/blog/` section.

| Command                   | Action                                                    |
| :------------------------ | :-------------------------------------------------------- |
| `zola serve`              | Serve the whole site, blog included, at `localhost:1111`  |
| `./deploy.sh --no-upload` | Build and split into `out/home` and `out/blog`             |
| `./deploy.sh`             | Build, split and copy to www and blog on the server       |

`deploy.sh` moves `/blog/` and `/tags/` into `out/blog` and rewrites their URLs to
`blog.mariosavarese.com`. That works only because templates emit absolute URLs, so
link to blog pages with `get_url` or `@/blog/...` links, never a hard-coded `/blog/...` path.
