# Verificación del espejo bidireccional

Este archivo se creó y empujó **solo en GitLab** para comprobar la dirección GitLab → GitHub.

- GitHub → GitLab: verificado con la GitHub Action `mirror-to-gitlab.yml` (estado: success).
- GitLab → GitHub: verificado con el pipeline `mirror_to_github` de `.gitlab-ci.yml`.
- Seguridad: `scripts/mirror.sh` compara SHA antes de empujar y nunca usa `--force`.

La sincronización se considera correcta cuando ambos repositorios muestran el mismo SHA en `main`.
