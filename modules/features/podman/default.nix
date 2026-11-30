{
  flake.nixosModules.podman = {
    virtualisation.podman = {
      enable = true;
      # Keep Podman and Docker separate: neither command nor socket aliases the other.
      dockerCompat = false;
      dockerSocket.enable = false;
    };
  };
}
