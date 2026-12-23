{ pkgs ? import <nixpkgs> {} }:

let
  onemonitor = pkgs.writeShellApplication {
    name = "onemonitor";
    runtimeInputs = with pkgs; [ i3 ];
    text = builtins.readFile ./onemonitor.sh;
  };

  twomonitors = pkgs.writeShellApplication {
    name = "twomonitors";
    runtimeInputs = with pkgs; [ i3 ];
    text = builtins.readFile ./twomonitors.sh;
  };

in
pkgs.symlinkJoin {
  name = "monitor-scripts";
  paths = [ onemonitor twomonitors ];
}
