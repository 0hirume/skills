const REPOSITORY = path self .

def execute [directory: path, ...arguments: string]: nothing -> string {
    let result = git -C $directory ...$arguments | complete

    if $result.exit_code != 0 {
        error make {
            msg: $"Git failed in ($directory): ($result.stderr | str trim)"
            labels: [
                {
                    text: "Git command failed"
                    span: (metadata $directory).span
                }
            ]
        }
    }

    $result.stdout | str trim
}

def link [target: path, destination: path]: nothing -> nothing {
    let kind = $destination | path type | default missing

    if $kind != missing and $kind != symlink {
        error make {
            msg: $"Refusing to replace a non-link: ($destination)"
            labels: [
                {
                    text: "Destination is not a symbolic link"
                    span: (metadata $destination).span
                }
            ]
        }
    }

    mkdir ($destination | path dirname)

    if $kind == symlink {
        rm $destination
    }

    let result = if $nu.os-info.name == windows {
        if ($target | path type) == dir {
            cmd /c mklink /D $destination $target | complete
        } else {
            cmd /c mklink $destination $target | complete
        }
    } else {
        ln -s $target $destination | complete
    }

    if $result.exit_code != 0 {
        error make {
            msg: $"Could not link ($destination): ($result.stderr | str trim)"
            labels: [
                {
                    text: "Link creation failed"
                    span: (metadata $destination).span
                }
            ]
        }
    }
}

def main [
    --agent: path # Agent directory to receive links.
    --update # Move upstream checkouts to their latest revisions before linking.
]: nothing -> nothing {
    let destination = if $agent != null {
        $agent | path expand
    } else {
        $env.PI_CODING_AGENT_DIR?
        | default '~/.omp/agent'
        | path expand
    }

    for source in (ls ($REPOSITORY | path join upstream) | get name) {
        if not ($source | path join .git | path exists) {
            execute $REPOSITORY submodule update '--init' '--' $source
        }

        if $update {
            if (execute $source status '--porcelain') != '' {
                error make {
                    msg: $"Upstream checkout has local changes: ($source)"
                    labels: [
                        {
                            text: "Upstream checkout must be pristine"
                            span: (metadata $source).span
                        }
                    ]
                }
            }

            execute $source fetch '--no-tags' origin HEAD
            execute $source checkout '--detach' FETCH_HEAD
        }
    }

    for entry in (ls ($REPOSITORY | path join agent) | get name) {
        link ($entry | path expand --no-symlink) ($destination | path join ($entry | path basename))
    }
}
