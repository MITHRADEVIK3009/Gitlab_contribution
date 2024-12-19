# Troubleshooting Vite

The following are possible solutions to problems you might encounter with
[Vite](https://vitejs.dev/) and GDK.

## Error: `ViteRuby::MissingEntrypointError`

If your Node dependencies are missing or outdated, Vite might fail to find the required style files:

```shell
ViteRuby::MissingEntrypointError:
Vite Ruby can't find stylesheets/styles.emoji_sprites.scss in the manifests.

Possible causes:
  - The file path is incorrect.
  - The file is not in the entrypoints directory.
  - Some files are outside the sourceCodeDir, and have not been added to watchAdditionalPaths.
  - You have not run `bin/vite dev` to start Vite, or the dev server is not reachable.
  - "autoBuild" is set to `false` in your config/vite.json for this environment.

Visit the Troubleshooting guide for more information:
  https://vite-ruby.netlify.app/guide/troubleshooting.html#troubleshooting
```

To fix this run the following command from your GDK's root directory:

```shell
cd gitlab && yarn
```
