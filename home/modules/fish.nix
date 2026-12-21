{ ... }:

{
  program.fish = {
    enable = true;
    programs.fish.functions."fish_prompt" ={
      body = "echo -n (set_color cyan)(prompt_pwd) (set_color red)'❯'(set_color yellow)'❯'(set_color green)'❯ '";
    };    
  };
}
