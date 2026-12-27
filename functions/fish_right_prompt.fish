function fish_right_prompt
  if not string match -q -- 'eterm*' "$TERM" && test "$XTERM_LOCALE" != "C"
    __nan_do_prompt -r \
      __nan_prompt_rust \
      __nan_prompt_duration \
      __nan_prompt_hostname
  end
end
