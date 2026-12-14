{ config, lib, pkgs, ... }:

{
  boot.kernelModules =
    lib.optional config.machine.cpu.intel "kvm-intel" ++
    lib.optional config.machine.cpu.amd "kvm-amd";
  hardware.enableAllFirmware = false;

  # Microcode updates
  hardware.cpu.intel.updateMicrocode = config.machine.cpu.intel;
  hardware.cpu.amd.updateMicrocode = config.machine.cpu.amd;

  # Enable all magic sysrq keys (by default, only sync is enabled).
  boot.kernel.sysctl."kernel.sysrq" = 1;

  boot.enableContainers = false;
}
