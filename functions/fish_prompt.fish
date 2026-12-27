

function fish_prompt -d 'Write out the prompt'
  __nan_do_prompt -l \
    __nan_prompt_status \
    __nan_prompt_cwd \
    __nan_prompt_git \
    __nan_prompt_jj \
    __nan_prompt_fossil

  # set_color -b aaa
  # printf "%s%s%s%s" (set_color -b aaa) '\e[K\n' (set_color FF7676) "❯ "
end
