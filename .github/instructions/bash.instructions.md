# Instructions Bash

Scripts Bash :
- `#!/usr/bin/env bash`
- `set -euo pipefail`
- fonctions pour structurer le code ;
- variables toujours quotées lorsque nécessaire ;
- messages d'erreur sur stderr ;
- codes de retour explicites ;
- ShellCheck obligatoire.

Éviter :
- `for x in $(ls ...)`
- `eval`
- `rm -rf` sans validation ;
- `|| true` pour masquer une erreur.

Préférer `find`, `printf`, `mapfile`, tableaux Bash et tests explicites.
