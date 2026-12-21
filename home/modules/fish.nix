{ ... }:

{
  programs.fish = {

    enable = true;
    
    shellAliases = {
      llama-start  = "sudo systemctl start llama-cpp";
      llama-stop   = "sudo systemctl stop llama-cpp";
      llama-status = "systemctl status llama-cpp --no-pager";
    };
    
    functions = {
      "fish_prompt".body = ''echo
    test $SSH_TTY
    and printf (set_color red)$USER(set_color brwhite)'@'(set_color yellow)(prompt_hostname)' '
    test "$USER" = 'root'
    and echo (set_color red)"#"

    echo -n (set_color cyan)(prompt_pwd) (set_color red)'❯'(set_color yellow)'❯'(set_color green)'❯ '
'';
    };    
  };
}
