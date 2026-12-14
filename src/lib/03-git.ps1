# Suppress for the entire file:
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseApprovedVerbs', '')]
param()


# Unstage specific file, or unstage everything if no file is given
function u-unstage ($file) {
    if ($file) { git restore --staged $file } else { git restore --staged . }
}

# Undo the last commit while keeping changes in your working directory
function u-undo-commit {
    git reset --soft HEAD~1
}

# Compact Git status
function u-gatus {
    git status -sb
}

function u-gadd {
    git add
}

# Clean one-line commit history
function u-glog ($count = 10) {
    git log -n $count --oneline --decorate
}
