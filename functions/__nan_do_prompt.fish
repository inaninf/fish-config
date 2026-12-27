# Note: Heavily modified version of https://github.com/radek-sprta/powerfish

# Characters
if not set -q __nan_characters_initialized
    set -U __nan_characters_initialized
    set -U AHEAD \uf062
    set -U BEHIND \uf063
    set -U BRANCH \ue725
    set -U CONFLICTED \uf00d
    set -U DETACHED \ue729
    set -U FAILED '✘'
    set -U JOBS \uf423
    set -U MODIFIED \uf459
    set -U STAGED \uf457
    set -U UNTRACKED \uf474
    set -U SEPARATORS '' '' '' ''
    #set -U SEPARATORS ' ' ' '  ' ' ' '
end

function __nan_colors_default -d 'Set default color theme'
    # set -l cur_color_version 2
    # if test "$nan_color_version" != "$cur_color_version"
    set -q nan_color_bg_normal; or set -g nan_color_bg_normal 444
    set -q nan_text_light; or set -g nan_text_light white
    set -q nan_text_dark; or set -g nan_text_dark black
    set -q nan_color_cwd; or set -g nan_color_cwd 89c294 # 7963e6
    set -q nan_color_failed; or set -g nan_color_failed red
    set -q nan_color_jobs; or set -g nan_color_jobs $nan_text_light
    set -q nan_color_root; or set -g nan_color_root red
    set -q nan_color_remote; or set -g nan_color_remote yellow
    set -q nan_color_user; or set -g nan_color_user $nan_color_bg_normal
    set -q nan_color_hostname; or set -g nan_color_hostname ae86fd
    set -q nan_color_venv; or set -g nan_color_venv magenta
    set -q nan_color_git_clean; or set -g nan_color_git_clean b090c5
    set -q nan_color_git_conflict; or set -g nan_color_git_conflict red
    set -q nan_color_git_dirty; or set -g nan_color_git_dirty yellow
    set -q nan_color_time; or set -g nan_color_time brblack
    set -q nan_color_time_slow; or set -g nan_color_time_slow b84a3e
    set -q nan_color_rust_version; or set -g nan_color_rust_version d8a1e5
    # end
end

function __nan_init_icons
    if test "$NOICONFONT" != ""
        set -g nan_icon_ahead "↑"
        set -g nan_icon_behind "↓"
        set -g nan_icon_branch ""
        set -g nan_icon_conflicted "✘"
        set -g nan_icon_detached "[D]"
        set -g nan_icon_failed "[E]"
        set -g nan_icon_jobs "[J]"
        set -g nan_icon_modified "⊡"
        set -g nan_icon_staged "⊞"
        set -g nan_icon_untracked "⧄"
        # set -g nan_icon_bug "[Bug]"
        # set -g nan_icon_rust "🦀"
        set -g nan_icon_rust '[R]'
    else
        set -g nan_icon_ahead "$AHEAD$nan_prompt_icon_pad__"
        set -g nan_icon_behind "$BEHIND$nan_prompt_icon_pad__"
        set -g nan_icon_branch "$BRANCH$nan_prompt_icon_pad__"
        set -g nan_icon_conflicted "$CONFLICTED$nan_prompt_icon_pad__"
        set -g nan_icon_detached "$DETACHED$nan_prompt_icon_pad__"
        set -g nan_icon_failed "$FAILED$nan_prompt_icon_pad__"
        set -g nan_icon_jobs "$JOBS$nan_prompt_icon_pad__"
        set -g nan_icon_modified "$MODIFIED$nan_prompt_icon_pad__"
        set -g nan_icon_staged "$STAGED$nan_prompt_icon_pad__"
        set -g nan_icon_untracked "$UNTRACKED$nan_prompt_icon_pad__"
        # set -g nan_icon_firefox \uf269
        # set -g nan_icon_bug \uf188
        # set -g nan_icon_rust "🦀"
        set -l rust_special \ue7a8
        set -g nan_icon_rust "$rust_special$nan_prompt_icon_pad__"
    end
end

# Prompt builders
function __nan_prompt_segment -d 'Draw prompt segment' -a head fg bg
    set -l nan_set_fg_bg
    if test -n "$fg"
        set nan_set_fg_bg "$(set_color $fg -b $bg)"
    else
        set nan_set_fg_bg "$(set_color -b $bg)"
    end
    if test "$nan_prompt_dir" = l
        if not set -q nan_prompt_head
            set -g nan_prompt_head $head
            printf "%s" "$nan_set_fg_bg"
        else
            if test "$nan_current_background" != "$bg"
                printf "%s%s%s" "$(set_color $nan_current_background -b $bg)" "$nan_separator_full" "$nan_set_fg_bg"
            else
                printf "%s%s" "$nan_set_fg_bg" "$nan_separator_thin"
            end
        end
    else
        if not set -q nan_prompt_head
            set -g nan_prompt_head $head
            printf "%s%s%s" "$(set_color $bg)" "$nan_separator_full" "$nan_set_fg_bg"
        else
            if test "$nan_current_background" != "$bg"
                printf "%s%s%s" "$(set_color $bg)" "$nan_separator_full" "$nan_set_fg_bg"
            else
                printf "%s%s" "$nan_set_fg_bg" "$nan_separator_thin"
            end
        end
    end
    set -g nan_current_background $bg
end

function __nan_prompt_end -d 'End the prompt'
    if test "$nan_prompt_dir" = l
        printf "%s " (__nan_prompt_segment "" normal normal)
        if test "$ITERM_INTEGRATION" = 1
            printf "\033]133;B\007"
        end
    else
        set_color normal -b normal
    end
    set -e nan_prompt_head
    set -e nan_prompt_dir
end

function __nan_remove_count -d 'Remove count'
    printf "%s" (string replace -ar ' [0-9]' '' $argv[1])
end

function __nan_prompt_status
    __nan_prompt_last_status
    __nan_prompt_jobs
end
function __nan_prompt_last_status
    if test "$nan_last_status" -ne 0
        __nan_prompt_segment status $nan_text_dark $nan_color_failed
        printf " [%s] " "$nan_last_status"
    end
end

function __nan_prompt_jobs
    set -l bg_jobs (jobs | wc -l | string trim)
    if test "$bg_jobs" -gt 0
        __nan_prompt_segment jobs $nan_text_dark $nan_color_jobs
        if test "$bg_jobs" -gt 1
            printf "%s ×%s " $nan_icon_jobs $bg_jobs
        else
            printf "%s " $nan_icon_jobs
        end
    end
end

function __nan_prompt_venv -d "Write out virtual environment prompt"
    # Do nothing if not in virtual environment
    if test -n "$VIRTUAL_ENV"
        __nan_prompt_segment venv $nan_text_light $nan_color_venv
        printf " %s " (basename $VIRTUAL_ENV)
    end
end

function __nan_prompt_rust -d "Write out rust version prompt"
    if command -q cargo && cargo locate-project &>/dev/null
        if set -l match (string match -r -- '^cargo (.*?) \(.*?\)' (cargo --version 2> /dev/null))
            __nan_prompt_segment rust $nan_text_dark $nan_color_rust_version
            printf "%s %s " "$nan_icon_rust" "$match[2]"
        end
    end
end

function __nan_prompt_user -d "Write out the user prompt"
    # If we are under default user, do nothing
    if test "$USER" != "$DEFAULT_USER"
        # Use different colors for normal user and root
        set -g nan_user_status_bg
        set -g nan_user_status_text $nan_text_light
        set -l uid (id -u "$USER")
        if test "$uid" -eq 0
            set nan_user_status_bg $nan_color_root
        else
            set nan_user_status_bg $nan_color_user
        end
        __nan_prompt_segment user $nan_user_status_text $nan_user_status_bg
        printf " %s " $USER
    end
end

function __nan_prompt_hostname -d "Write out the hostname prompt"
    # Hostname, calculate just once
    # if not set -q __nan_prompt_hostname
    #     set -g __nan_prompt_hostname (hostname | string split .)[1]
    # end

    __nan_prompt_segment host $nan_text_dark $nan_color_hostname
    printf "%s" (prompt_hostname)

    # Only show remote hosts
    # if set -l ppid (ps --format ppid= --pid $fish_pid | string trim)
    #     switch (ps --format comm= --pid $ppid)
    #         case sshd mosh-server
    #             __nan_prompt_segment host $nan_text_dark $nan_color_hostname
    #             printf " at %s " $__nan_prompt_hostname
    #     end
    # end
end

function __nan_prompt_cwd -d "Write out current working directory"
    # __nan_prompt_segment "cwd" $nan_text_dark $nan_color_cwd
    __nan_prompt_segment cwd $nan_text_dark $nan_color_cwd
    printf " %s " (prompt_pwd)
end

function __nan_prompt_jj_impl
    command jj log --ignore-working-copy --no-graph -r @ -T "
        separate(
            \" \",
            bookmarks.join(\", \"),
            coalesce(
                if(
                    description.len() == 0 && empty,
                    surround(
                        label(\"empty\",
                            concat(
                                \"new on \",
                                if(parents.len() > 1, parents.len() ++ \": \"),
                            )
                        ),
                        \"\",
                        concat(
                            coalesce(
                                label(\"bookmark\",
                                    truncate_end(
                                        20,
                                        parents.filter(|c| c.bookmarks().len() > 0).map(|c| c.bookmarks()).join(\", \"),
                                        \"…\"
                                    )
                                ),
                                parents.map(|c| format_short_change_id_with_hidden_and_divergent_info(c)).join(\", \"),
                            )
                        )
                    )
                ),
                separate(
                    \" \",
                    coalesce(
                        surround(
                            \"\\\"\",
                            \"\\\"\",
                            if(
                                description.first_line().substr(0, 24).starts_with(description.first_line()),
                                description.first_line().substr(0, 24),
                                description.first_line().substr(0, 23) ++ \"…\"
                            )
                        ),
                        label(if(empty, \"empty\"), description_placeholder)
                    ),
                    change_id.shortest(),
                    if(conflict, label(\"conflict\", \"$nan_icon_conflicted\")),
                    if(empty && description.len() > 0, label(\"empty\", \"∅\")),
                    if(divergent, \"⇕\"),
                    if(hidden, \"\"),
                )
            ),
        )
    "
end

function __nan_prompt_jj -d "Write out jj prompt"
    # this is awful. needs rewriting if I ever start using jj
    command -q jj; or return 1;
    if not command jj root &>/dev/null
        return 1
    end
    if set -g nan_jj_status "$(__nan_prompt_jj_impl 2> /dev/null)"
        __nan_prompt_segment jj "" "$nan_color_git_clean"
        # if set -q nan_no_counters
        #     printf " %s%s%s" (__nan_git_branch_name)\
        #     (__nan_remove_count (__nan_git_divergence))\
        #     (__nan_remove_count (__nan_git_flags))
        # else
        printf " %s" "$nan_jj_status"
        # end
    end
end

function __nan_prompt_fossil -d "Write out the Fossil prompt"
    command -q fossil || return
    set -l branch (command fossil branch current 2>/dev/null) || return
    set -l unknown
    set -l changes (command fossil changes --differ --merge --classify 2>/dev/null) || set unknown 1
    set -l checkout (command fossil info 2>/dev/null | string match -rg '^checkout:\s+([0-9a-f]+)\s')
    set -l state (command fossil sql --readonly -init /dev/null -list -noheader "
        WITH current(rid) AS (SELECT symbolic_name_to_rid('$checkout')),
        branch_tags AS (
            SELECT rid, value FROM tagxref WHERE tagid = (SELECT tagid FROM tag WHERE tagname = 'branch')
        ), tips AS (
            SELECT leaf.rid FROM leaf JOIN branch_tags USING (rid)
            WHERE value = (SELECT value FROM branch_tags JOIN current USING (rid))
              AND NOT EXISTS (SELECT 1 FROM tagxref WHERE rid = leaf.rid AND tagtype > 0
                              AND tagid = (SELECT tagid FROM tag WHERE tagname = 'closed'))
        ), path(rid, steps) AS (
            SELECT rid, 0 FROM tips WHERE (SELECT count(*) FROM tips) = 1
            UNION ALL
            SELECT pid, steps + 1 FROM path JOIN plink ON cid = path.rid AND isprim
            JOIN branch_tags AS parent ON parent.rid = pid
            WHERE path.rid != (SELECT rid FROM current)
              AND parent.value = (SELECT value FROM branch_tags JOIN current USING (rid))
        )
        SELECT '???' WHERE (SELECT rid FROM current) IS NULL
        UNION ALL SELECT 'fork' WHERE (SELECT count(*) FROM tips) > 1
        UNION ALL SELECT steps FROM path JOIN current USING (rid) WHERE steps > 0;
    " 2>/dev/null) || set unknown 1

    set -l icon \U000F00B9
    if set -q NOICONFONT
        set icon '[F]'
    end
    set -l flags
    if test "$state" = '???' || ! set -q checkout[1]
        set unknown 1
    else if test "$state" = fork
        set -a flags fork
    else if test -n "$state"
        set -a flags "$nan_icon_behind$state"
    end
    if test -n "$unknown"
        set -a flags '???'
    end
    set -l bg $nan_color_git_clean
    set -l fg $nan_text_dark
    if set -q changes[1]
        set bg $nan_color_git_dirty
        set -l kinds (string replace -r '\s.*' '' -- $changes)
        if contains MERGED_WITH $kinds || contains INTEGRATE $kinds
            set -a flags merge
        end
        if contains CHERRYPICK $kinds
            set -a flags pick
        end
        if contains BACKOUT $kinds
            set -a flags backout
        end
        if contains EXTRA $kinds
            set -a flags $nan_icon_untracked
        end
        if string match -qrv '^(EXTRA|MERGED_WITH|INTEGRATE|CHERRYPICK|BACKOUT|CONFLICT)$' -- $kinds
            set -a flags $nan_icon_modified
        end
        if contains CONFLICT $kinds
            set -a flags $nan_icon_conflicted
            set bg $nan_color_git_conflict
            set fg $nan_text_light
        end
    end
    __nan_prompt_segment fossil $fg $bg
    printf ' %s' "$icon" "$branch" $flags
    printf ' '
end

function __nan_prompt_git -d "Write out the git prompt"
    # Skip if git is not installed
    command -q git; or return 1
    if command -q jj
        # Basically every jj repo is also a git repo, but the git repo status is just
        # nonsense internal impl detail stuff (or it seems like it, IDK). Our jj
        # prompt kinda sucks, but it's worse if we also include confusing git info,
        # so just bail if it's a jj repo. Arguably we should call __nan_prompt_jj
        # here, then I wouldn't have to include both in the actual prompt
        # invocation. But in theory some jj repos could use different storage
        # backends (I think? Maybe?) and that would be broken. Not that it really
        # matters.
        if command jj root &>/dev/null
            return 1;
        end
        # if jj isn't installed, should I look for `.jj`? ... eh, doesn't matter...
    end
    function __nan_git_branch_name -d 'Get branch name'
        if string match --regex 'no branch' "$nan_git_status" >/dev/null
            # Not on a branch
            printf "%s %s " $nan_icon_detached (__nan_git_tag_or_hash)
        else if set branch_name (string match --regex 'commit(s yet)? on (.*)' "$nan_git_status[1]")
            # Initial commit
            printf "%s %s " $nan_icon_branch $branch_name[3]
        else
            # Otherwise get a branch name normally
            printf "%s %s " $nan_icon_branch (string match --regex '## (\S+?)(?:\\.\\.\\.|\s|$)' "$nan_git_status")[2]
        end
    end

    function __nan_git_tag_or_hash -d 'Get tag or hash'
        if set -l tag (command git describe --tags --exact-match 2> /dev/null)
            printf "%s" $tag
        else if set -l shorthash (command git rev-parse --short HEAD 2> /dev/null)
            # Tag does not match, print a hash
            printf "%s" $shorthash
        else
            printf "(first commit?)"
        end
    end

    function __nan_git_set_color -d 'Set color depending on the tree status'
        # If there are more lines than just the branch line, repo is dirty
        if test (count $nan_git_status) -gt 1
            if string match --regex 'U\? |\?U |DD |AA ' "$nan_git_status" >/dev/null
                set -g nan_git_status_bg $nan_color_git_conflict
                set -g nan_git_status_text $nan_text_light
            else
                set -g nan_git_status_bg $nan_color_git_dirty
                set -g nan_git_status_text $nan_text_dark
            end
        else
            set -g nan_git_status_bg $nan_color_git_clean
            set -g nan_git_status_text $nan_text_dark
        end
    end

    function __nan_git_divergence -d 'Get divergence between local and remote'
        set -l branch_info "$nan_git_status[1]"
        set -l branch_ahead (string match --regex '\[ahead (\d*)' "$branch_info")
        set -l branch_behind (string match --regex 'behind (\d*)\]' "$branch_info")
        # Check how much we are ahead
        if test (count $branch_ahead) -eq 2; and test "$branch_ahead[2]" -gt 0
            set ahead "$nan_icon_ahead $branch_ahead[2]"
        end
        # Check how much we are behind
        if test (count $branch_behind) -eq 2; and test "$branch_behind[2]" -gt 0
            set behind "$nan_icon_behind $branch_behind[2]"
        end
        if test -n "$ahead" -a -n "$behind"
            printf "%s%s " "$ahead" "$behind"
        else if test -n "$ahead"
            printf "%s " "$ahead"
        else if test -n "$behind"
            printf "%s " "$behind"
        end
    end

    function __nan_git_flags -d 'Get the working tree flags'
        # Initialize counters
        set -l untracked 0
        set -l modified 0
        set -l staged 0
        set -l conflicted 0
        # Get all info about branch
        for i in $nan_git_status
            # First two characters show the status
            set -l val (echo "$i" | string sub --length 2)
            switch "$val"
                case DD AA UA AU UD DU UU
                    set conflicted (math $conflicted+1)
                case " M" " D" MM MD TM TD AM AD RM RD CM CD
                    set modified (math $modified+1)
                case "##"
                    # Branch name; do nothing
                case "\?\?"
                    set untracked (math $untracked+1)
                case "*"
                    if test "??" = "$val"
                        set untracked (math $untracked+1)
                    else
                        set staged (math $staged+1)
                    end
            end
        end
        # Get number of stashed files
        # set stashed (git stash list | wc -l)

        if test "$untracked" -gt 0
            set git_flags "$nan_icon_untracked $untracked "
        end
        if test "$modified" -gt 0
            set git_flags "$git_flags$nan_icon_modified $modified "
        end
        if test "$staged" -gt 0
            set git_flags "$git_flags$nan_icon_staged $staged "
        end
        if test "$conflicted" -gt 0
            set git_flags "$git_flags$nan_icon_conflicted $conflicted "
        end
        if set -q git_flags
            printf "%s" $git_flags
        end
    end

    # Get git repo status
    if set -g nan_git_status (command git status --porcelain --branch --ignore-submodules=dirty 2> /dev/null)
        __nan_git_set_color
        __nan_prompt_segment git $nan_git_status_text $nan_git_status_bg
        if set -q nan_no_counters
            printf " %s%s%s" (__nan_git_branch_name)\
            (__nan_remove_count (__nan_git_divergence))\
            (__nan_remove_count (__nan_git_flags))
        else
            printf " %s%s%s" (__nan_git_branch_name) (__nan_git_divergence) (__nan_git_flags)
        end
    end
end

function __nan_do_math
    math -s 3 $argv \
        | string replace -r '(\.\d*?[1-9]+)0+$' '$1' \
        | string replace -r '\.0*$' ''
end

function __nan_humanize_duration -a ms
    if test "$ms" -lt 10000
        echo $ms"ms"
    else if test "$ms" -lt 60000
        echo (__nan_do_math "$ms / 1000")"s"
    else if test "$ms" -lt 3600000
        echo (__nan_do_math "$ms / 60000")"min"
    else
        # if test "$ms" -lt 86400000
        echo (__nan_do_math "$ms / 3600000")"hrs ("$ms"ms!!!)"
    end
end

function __nan_prompt_duration
    if test -n "$nan_duration_copy"
        __nan_prompt_segment duration_hu $nan_text_dark $nan_color_time_slow
        printf "%s " (__nan_humanize_duration $nan_duration_copy)
    end
end

function __nan_prompt_time
    __nan_prompt_segment time $nan_text_dark $nan_color_time
    printf " %s " (date "+%H:%M")
end

function __nan_do_prompt
    # Save the last status
    set -g nan_last_status $status
    set -g nan_duration_copy $CMD_DURATION

    set -g nan_prompt_icon_pad__ ""
    if test "$TERM_PROGRAM" = vscode
        set -g SEPARATORS '' '' '' ''
        # set nan_prompt_icon_pad__ " "
    end

    switch $argv[1]
        case -l
            set -g nan_separator_thin $SEPARATORS[3]"$nan_prompt_icon_pad__"
            set -g nan_separator_full $SEPARATORS[1]"$nan_prompt_icon_pad__"
            set -g nan_prompt_dir l
        case -r
            set -g nan_separator_thin $SEPARATORS[4]
            set -g nan_separator_full $SEPARATORS[2]
            set -g nan_prompt_dir r
    end

    if test "$ITERM_INTEGRATION" = 1 && test "$nan_prompt_dir" = l
        printf "\033]133;D;%s\007" $nan_last_status
        iterm2_write_remotehost_currentdir_uservars
        # prompt mark
        printf "\033]133;A\007"
    end

    if test "$NOICONFONT" = "1"
        set -g nan_prompt_icon_pad__ ''
        set -g nan_separator_thin $nan_prompt_icon_pad__
        set -g nan_separator_full $nan_prompt_icon_pad__
    end

    __nan_colors_default
    __nan_init_icons
    # Disable virtual environment prompt; we have our own override
    set -U VIRTUAL_ENV_DISABLE_PROMPT 1
    for prompt_item in $argv[2..-1]
        if functions -q "$prompt_item"
            eval "$prompt_item"
        end
    end
    __nan_prompt_end
end
