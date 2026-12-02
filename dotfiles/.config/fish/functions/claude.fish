# The default `claude` runs profile one, so a bare `claude` never touches the
# stub ~/.claude login. `command claude` still reaches the raw binary.
function claude --description 'Claude Code under profile one'
    claude-one $argv
end
