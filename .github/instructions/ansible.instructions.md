# Instructions Ansible

- Utiliser YAML avec indentation de 2 espaces.
- Utiliser systématiquement les FQCN.
- Préférer les modules natifs à shell/command.
- Utiliser `become: true` uniquement lorsque nécessaire.
- Variables modifiables : `defaults/main.yml`.
- Secrets : Ansible Vault ou variables d'environnement.
- Toute tâche doit avoir un `name`.
- Utiliser handlers pour les redémarrages.
- Utiliser `register`, `changed_when` et `failed_when` correctement.
- Ne pas utiliser `changed_when: true` sans justification.
- Tester avec syntax-check, ansible-lint et check-mode.
- Ne pas coder des valeurs propres à un hôte dans les tâches.
