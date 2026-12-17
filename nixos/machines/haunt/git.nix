{ config, lib, pkgs, ... }:

{
  users.groups.git = {};
  users.users.git = {
    createHome = false;
    description = "git";
    group = "git";
    home = "/var/lib/git-server";
    isNormalUser = true;
    name = "git";
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCr5oNVuZMYi1SwOUpIt13uhfSMzpP1e4g7WLjQJPa+vq8zOD2+ryHJgLbN+lw73ZQOVlSc1DZ4aA5DFF9SdPXdIct8hWw5DBqktO2vO7w7i7V68RrsGwcxHfMtbA7kfm1plO8tCcoP3IuWFONysowOhU0CKzwfsvnHex6s+t5GE6Y4KK+aFpzrqRkP2VnkK0nMP+2jeH4AMNEIZg1scO7BCFZZYeBPNLdT3tbnH+z6BPHr1CpT2iEaZEKsjGUPLdoqrXC2fqSFn8PJRCYfRAt3dxV1lQbZ/dt2sUZgzBz9XRhp5WPzWhRv6CVx2DFD3TnLkjQoC/7sHA6NRYJVI5b3 kier@coloris"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIILb8QuL0O0ilQhXI7o0K2eJPE0mtCOa5ZYKUvqvz/zQ root@coloris"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOwUC9OqLttu9B4qk+V83vwCBKKgqjwF41BG5fj5wgQ+ kier@saelli"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIM5ghhYJX+BXYvAypdqPIRqQOdud7/f1SHHUn43iID9 root@saelli"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKMgB48WpEjQzbbqsMePmQAwf0nbNlj7f5UhGOnrlld5 kier@haunt"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPNqKki/RYhsaLTAurDFmJeUSuIH26PiLZsn5INAvg09 root@haunt"
    ];
    useDefaultShell = true;
  };
}
