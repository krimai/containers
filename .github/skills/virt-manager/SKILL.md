# virt-manager Skill

Utiliser virt-manager pour administrer graphiquement libvirt/KVM.

Avant création VM :
- CPU ;
- RAM ;
- disque ;
- réseau ;
- BIOS/UEFI ;
- TPM si nécessaire ;
- cloud-init si nécessaire ;
- QEMU guest agent si nécessaire.

Pour les opérations reproductibles, préférer libvirt XML, virt-install ou Ansible plutôt qu'une configuration manuelle uniquement graphique.

Dans ce dépôt, toute modification d'une stack Podman doit aussi maintenir à
jour l'inventaire des ports dans `podman/README.md`.
