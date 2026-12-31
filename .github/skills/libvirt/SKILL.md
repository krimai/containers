# libvirt Skill

Vérifier avant utilisation :
- KVM ;
- libvirtd/virtqemud selon distribution ;
- socket libvirt ;
- permissions ;
- réseau ;
- storage pools.

Outils :
`virsh`
`virt-install`
`virt-manager`

Ne jamais supposer que `/dev/kvm` est disponible sous WSL.

Dans ce dépôt, toute modification d'une stack Podman doit aussi maintenir à
jour l'inventaire des ports dans `podman/README.md`.
