# Virtualization (libvirtd + QEMU/KVM + OVMF UEFI).
# Integrates automatically with Cockpit Machines AND prepares the host for
# spinning up/managing VMs from the future MercInfra Flutter control plane.
{ pkgs, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true; # Virtual TPM2 for guest VMs
    };
  };

  # Allow `mercury` to manage VMs without sudo prompts
  users.users.mercury.extraGroups = [
    "libvirtd"
    "kvm"
  ];

  # Enable virtual networking tools
  programs.virt-manager.enable = true;
}
