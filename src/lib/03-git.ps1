#!/usr/bin/env pwsh



# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute( 'PSUseApprovedVerbs', '' )]
param()


# Unstage specific file, or unstage everything if no file is given
function u-unstage( $file ) {
    if ( $file ) { git restore --staged $file }
    else { git restore --staged . }
}

# Undo the last commit while keeping changes in your working directory
function u-undo-commit { git reset --soft HEAD~1 }
function u-gatus { git status -sb }


# --- Inspection ---
function u-gatus { git status -sb @args }
function u-tags { git --no-pager tag -l -n1 @args }
function u-reftags { git show-ref --tags -d }
function u-gone { git --no-pager branch -l -v @args | Select-String '\[gone\]' }
function u-hanging { git --no-pager branch -l -v @args | Select-String '\+' }
function u-branches { git --no-pager branch -l -v @args }
function u-latest { git --no-pager branch -l -v --ignore-case --sort=committerdate @args }
function u-worktrees { git --no-pager worktree list @args }
function u-gdiff { git diff @args }
function u-glog { param( $count = 10 ) git log -n $count --oneline --decorate }

# --- Navigation & Worktrees ---
function u-swap { git switch @args }
function u-switchback { git switch - }
function u-checkout { git checkout @args }
function u-sidetree { git worktree add "../$( $args -join ' ' )" }
function u-fork { param( [Parameter( Mandatory )]$base, [Parameter( Mandatory )]$branch ) git branch $branch $base }

# --- Staging & Committing ---
function u-gadd { if ( $args.Count -gt 0 ) { git add @args } else { git add . }; u-gatus }
function u-commit { git commit @args }
function u-amend { git commit --amend @args }
function u-blend { git commit --amend --no-edit @args; u-gatus }

# --- Reset & Unstage ---
function u-unstage { if ( $args.Count -gt 0 ) { git restore --staged @args } else { git restore --staged . } }
function u-wash { git reset @args }
function u-wipe { git reset --hard @args }

# --- Sync & Branching ---
function u-fetch { git fetch @args }
function u-pull { git pull @args }
function u-push { git push @args }
function u-merge { git merge @args }
function u-rebase { git rebase @args }
function u-branch { git branch @args }
function u-crop { git branch -d @args }
function u-crap { git branch -D @args }
function u-branchout { git switch -c @args }
function u-branchin { param( [Parameter( Mandatory )]$id, [Parameter( Mandatory )]$branch ) git fetch origin "pull/${id}/head:${branch}" }

# --- Stashing ---
function u-stashed { git --no-pager stash list @args }
function u-save { git stash push --message "$( $args -join ' ' )" }
function u-partsave { git stash push --staged --message "$( $args -join ' ' )" }
function u-apply { param( [Parameter( Mandatory )]$index ) git stash apply "stash@{$index}" }
function u-drop { param( [Parameter( Mandatory )]$index ) git stash drop "stash@{$index}"; u-stashed }

# --- Release Tags ---
function u-new-nightly {
    param( [Parameter( Mandatory )]$date, $hash )
    if ( $hash ) { git tag "nightly-$date" $hash }
    else { git tag "nightly-$date" }
    git --no-pager tag -l -n1
}

function u-new-weekly {
    param( [Parameter( Mandatory )]$date, $hash )
    if ( $hash ) { git tag "weekly-$date" $hash }
    else { git tag "weekly-$date" }
    git --no-pager tag -l -n1
}
