# Instructions Virtualisation

Technologies :
- Proxmox VE ;
- KVM/QEMU ;
- libvirt ;
- virt-manager ;
- LXC.

Toujours distinguer :
- VM ;
- LXC ;
- conteneur OCI ;
- hôte de virtualisation.

Pour Proxmox, utiliser ses API/outils natifs lorsque possible.
Pour libvirt, privilégier `virsh`, XML/libvirt et les outils Ansible adaptés.
Ne jamais supposer que libvirt/KVM est disponible dans WSL : vérifier l'intégration matérielle et WSL.
