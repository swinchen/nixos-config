let
  root = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFhJS6ieeVmLTB86Oh5afEC8GfSKkDjKOuV1zlwzKVO1";
  age = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKjcJC4HYEjpJ6oxFo8ErmCWwS2nhPl6bYSGwyA0hoOW";
in {
  "sabnzbd.age".publicKeys = [ root age ];
}
