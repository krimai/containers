# Instructions Podman

Podman est utilisé principalement dans WSL Fedora.

Préférer :
- rootless ;
- Quadlet ;
- systemd lorsque disponible ;
- images versionnées ;
- volumes et réseaux déclaratifs.

Ne pas utiliser `podman system reset` comme dépannage par défaut.
Ne pas mélanger rootless et rootful sans raison.
